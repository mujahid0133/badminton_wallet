import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/player.dart';
import '../models/ledger_entry.dart';
import '../models/system_stats.dart';
import '../models/shuttle_inventory.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- SYSTEM STATS & INVENTORY ---

  Future<void> flushDatabase() async {
    final batch = _db.batch();
    
    // 1. Wipe Players
    final players = await _db.collection('players').get();
    for (var doc in players.docs) batch.delete(doc.reference);
    
    // 2. Wipe Transactions
    final tx = await _db.collection('transactions').get();
    for (var doc in tx.docs) batch.delete(doc.reference);
    
    // 3. Wipe Inventory
    final inv = await _db.collection('inventory').get();
    for (var doc in inv.docs) batch.delete(doc.reference);
    
    // 4. Reset System Stats
    batch.set(_db.collection('system').doc('stats'), {'cashInHand': 0.0});

    await batch.commit();
  }

  Stream<SystemStats> streamSystemStats() {
    return _db.collection('system').doc('stats').snapshots().map((doc) {
      if (doc.exists) {
        return SystemStats.fromJson(doc.data()!);
      }
      return SystemStats();
    });
  }

  Stream<List<ShuttleInventory>> streamInventory() {
    return _db.collection('inventory').orderBy('name').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => ShuttleInventory.fromJson({'id': doc.id, ...doc.data()}))
              .toList(),
        );
  }

  Future<void> updateInventory({
    required ShuttleInventory oldItem,
    required String newName,
    required int newCount,
    required double newCost,
  }) async {
    final batch = _db.batch();

    // Calculate total value delta
    final oldValue = oldItem.count * oldItem.costPerItem;
    final newValue = newCount * newCost;
    final delta = newValue - oldValue;

    // If delta is non-zero, perform cash adjustment
    if (delta != 0) {
      final isRefund = delta < 0; // Value decreased, system gets cash back
      final absDelta = delta.abs();

      // 1. Ledger Entry
      final entryRef = _db.collection('transactions').doc();
      final entry = LedgerEntry(
        id: entryRef.id,
        // If refunding, it acts like a payment INTO the system. Otherwise it's a purchase OUT.
        type: isRefund ? EntryType.payment : EntryType.purchase, 
        amount: absDelta,
        date: DateTime.now(),
        description: 'Inventory Adjusted: ${oldItem.name}',
        affectedPlayerIds: [],
        affectedInventoryId: oldItem.id,
      );
      batch.set(entryRef, entry.toJson());

      // 2. Adjust System Cash (Increase if refunded, decrease if value added)
      final statsRef = _db.collection('system').doc('stats');
      batch.set(statsRef, {
        'cashInHand': FieldValue.increment(-delta), // Negate delta: + value = - cash
      }, SetOptions(merge: true));
    }

    // 3. Update the physical inventory stats
    batch.update(_db.collection('inventory').doc(oldItem.id), {
      'name': newName,
      'count': newCount,
      'costPerItem': newCost,
    });

    await batch.commit();
  }

  Future<void> deleteInventory(ShuttleInventory item) async {
    final batch = _db.batch();

    // 1. Calculate remaining value to refund based on current stock
    final refundAmount = item.count * item.costPerItem;

    if (refundAmount > 0) {
      // 2. Create a ledger entry documenting the returned/deleted assets
      final entryRef = _db.collection('transactions').doc();
      final entry = LedgerEntry(
        id: entryRef.id,
        type: EntryType.payment, // Acts as money coming IN
        amount: refundAmount,
        date: DateTime.now(),
        description: 'Deleted Inventory: Refunded ${item.count}x ${item.name}',
        affectedPlayerIds: [], // Does not affect player balances
      );
      batch.set(entryRef, entry.toJson());

      // 3. Increment system cash
      final statsRef = _db.collection('system').doc('stats');
      batch.set(statsRef, {
        'cashInHand': FieldValue.increment(refundAmount),
      }, SetOptions(merge: true));
    }

    // 4. Delete the physical inventory stack completely
    batch.delete(_db.collection('inventory').doc(item.id));

    await batch.commit();
  }

  // --- PLAYERS ---

  Stream<List<Player>> streamPlayers() {
    return _db.collection('players').orderBy('name').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Player.fromJson({'id': doc.id, ...doc.data()}))
              .toList(),
        );
  }

  Future<void> addPlayer(String name) async {
    final docRef = _db.collection('players').doc();
    final player = Player(id: docRef.id, name: name, balance: 0.0);
    await docRef.set(player.toJson());
  }

  // --- LEDGER ENTRIES ---

  Stream<List<LedgerEntry>> streamTransactions() {
    return _db.collection('transactions').orderBy('date', descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => LedgerEntry.fromJson({'id': doc.id, ...doc.data()}))
              .toList(),
        );
  }

  // Log Shuttle (Expense)
  Future<void> logShuttleDeduction({
    required double totalCost,
    required List<Player> selectedPlayers,
    required DateTime date,
    ShuttleInventory? usedShuttle,
  }) async {
    if (selectedPlayers.isEmpty) return;

    final costPerHead = totalCost / selectedPlayers.length;
    final batch = _db.batch();

    // 1. Transaction record
    final entryRef = _db.collection('transactions').doc();
    final description = usedShuttle != null 
        ? 'Used ${usedShuttle.name} (${selectedPlayers.length} players)'
        : 'General Cost (${selectedPlayers.length} players)';

    final entry = LedgerEntry(
      id: entryRef.id,
      type: EntryType.deduction,
      amount: totalCost,
      date: date,
      description: description,
      affectedPlayerIds: selectedPlayers.map((p) => p.id).toList(),
      affectedInventoryId: usedShuttle?.id,
    );
    batch.set(entryRef, entry.toJson());

    // 2. Deduct from players
    for (var player in selectedPlayers) {
      final playerRef = _db.collection('players').doc(player.id);
      batch.update(playerRef, {
        'balance': FieldValue.increment(-costPerHead),
      });
    }

    // 3. Deduct inventory if a shuttle was selected
    if (usedShuttle != null) {
      final invRef = _db.collection('inventory').doc(usedShuttle.id);
      batch.update(invRef, {
        'count': FieldValue.increment(-1),
      });
    }

    await batch.commit();
  }

  // Add/Refund Funds
  Future<void> addFunds({
    required Player player,
    required double amount,
    required bool isRefund,
  }) async {
    final batch = _db.batch();

    // 1. Ledger Entry
    final entryRef = _db.collection('transactions').doc();
    final description = isRefund ? 'Cash Refunded to ${player.name}' : '${player.name} deposited Cash';
    final sign = isRefund ? -1.0 : 1.0;
    
    final entry = LedgerEntry(
      id: entryRef.id,
      type: isRefund ? EntryType.deduction : EntryType.payment,
      amount: amount,
      date: DateTime.now(),
      description: description,
      affectedPlayerIds: [player.id],
    );
    batch.set(entryRef, entry.toJson());

    // 2. Player Balance
    final playerRef = _db.collection('players').doc(player.id);
    batch.update(playerRef, {
      'balance': FieldValue.increment(amount * sign),
    });

    // 3. System Cash
    final statsRef = _db.collection('system').doc('stats');
    batch.set(statsRef, {
      'cashInHand': FieldValue.increment(amount * sign),
    }, SetOptions(merge: true));

    await batch.commit();
  }

  // Purchase Inventory
  Future<void> purchaseShuttles({
    required String name,
    required int count,
    required double totalCost,
  }) async {
    final batch = _db.batch();

    // 1. Create Inventory Reference first
    final invRef = _db.collection('inventory').doc();

    // 2. Ledger Entry
    final entryRef = _db.collection('transactions').doc();
    final entry = LedgerEntry(
      id: entryRef.id,
      type: EntryType.purchase,
      amount: totalCost,
      date: DateTime.now(),
      description: 'Purchased $count x $name',
      affectedPlayerIds: [], // Does not affect player balances
      affectedInventoryId: invRef.id, // Tie the receipt to the physical goods
    );
    batch.set(entryRef, entry.toJson());

    // 3. Add to Inventory
    final costPerItem = totalCost / count;
    final shuttle = ShuttleInventory(
      id: invRef.id,
      name: name,
      count: count,
      costPerItem: costPerItem,
    );
    batch.set(invRef, shuttle.toJson());

    // 3. Reduce System Cash
    final statsRef = _db.collection('system').doc('stats');
    batch.set(statsRef, {
      'cashInHand': FieldValue.increment(-totalCost),
    }, SetOptions(merge: true));

    await batch.commit();
  }

  // Handle Undo (Simplified for MVP)
  Future<void> deleteTransaction(LedgerEntry entry) async {
    final batch = _db.batch();

    // 1. Delete from transactions
    batch.delete(_db.collection('transactions').doc(entry.id));

    // 2. Reverse player balances if applicable
    if (entry.type == EntryType.payment) {
      if (entry.affectedPlayerIds.isNotEmpty) {
        batch.update(_db.collection('players').doc(entry.affectedPlayerIds.first), {
          'balance': FieldValue.increment(-entry.amount),
        });
        batch.set(_db.collection('system').doc('stats'), {
           'cashInHand': FieldValue.increment(-entry.amount),
        }, SetOptions(merge: true));
      }
    } else if (entry.type == EntryType.deduction && entry.affectedPlayerIds.isNotEmpty) {
      // It was a game log or refund
      if (entry.description.contains('Refund')) {
         // was a refund, so it reduced cash
         batch.update(_db.collection('players').doc(entry.affectedPlayerIds.first), {
            'balance': FieldValue.increment(entry.amount),
         });
         batch.set(_db.collection('system').doc('stats'), {
             'cashInHand': FieldValue.increment(entry.amount),
         }, SetOptions(merge: true));
      } else {
         // was a shuttle game
         final refundPerHead = entry.amount / entry.affectedPlayerIds.length;
         for (var playerId in entry.affectedPlayerIds) {
           batch.update(_db.collection('players').doc(playerId), {
             'balance': FieldValue.increment(refundPerHead),
           });
         }
         // Refund inventory count if a specific shuttle was used!
         if (entry.affectedInventoryId != null) {
           batch.update(_db.collection('inventory').doc(entry.affectedInventoryId), {
             'count': FieldValue.increment(1),
           });
         }
      }
    } else if (entry.type == EntryType.purchase) {
       // Reverse a purchase
       batch.set(_db.collection('system').doc('stats'), {
           'cashInHand': FieldValue.increment(entry.amount),
       }, SetOptions(merge: true));

       // Physically delete the inventory stack if tied
       if (entry.affectedInventoryId != null) {
          batch.delete(_db.collection('inventory').doc(entry.affectedInventoryId));
       }
    }

    await batch.commit();
  }
}
