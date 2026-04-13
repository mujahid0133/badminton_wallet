import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/player.dart';
import '../models/ledger_entry.dart';
import '../models/system_stats.dart';
import '../models/shuttle_inventory.dart';
import '../services/firestore_service.dart';

// --- SERVICE PROVIDER ---
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// --- DATA STREAMS ---
final playersStreamProvider = StreamProvider<List<Player>>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return service.streamPlayers();
});

final transactionsStreamProvider = StreamProvider<List<LedgerEntry>>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return service.streamTransactions();
});

final systemStatsStreamProvider = StreamProvider<SystemStats>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return service.streamSystemStats();
});

final inventoryStreamProvider = StreamProvider<List<ShuttleInventory>>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return service.streamInventory();
});

// --- DERIVED STATE ---
final totalLiabilityProvider = Provider<double>((ref) {
  final playersAsync = ref.watch(playersStreamProvider);
  
  return playersAsync.maybeWhen(
    data: (players) {
      double total = 0;
      for (var player in players) {
        if (player.balance > 0) {
          total += player.balance; // Only positive balances are liabilities
        }
      }
      return total;
    },
    orElse: () => 0.0,
  );
});

final totalDeficitProvider = Provider<double>((ref) {
  final playersAsync = ref.watch(playersStreamProvider);
  
  return playersAsync.maybeWhen(
    data: (players) {
      double total = 0;
      for (var player in players) {
        if (player.balance < 0) {
          total += player.balance; // Negative balances are deficits (owed by players)
        }
      }
      return total;
    },
    orElse: () => 0.0,
  );
});
