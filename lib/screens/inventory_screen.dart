import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../models/shuttle_inventory.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _countController = TextEditingController(text: '12');
  final TextEditingController _costController = TextEditingController();

  void _purchase() {
    final name = _nameController.text.trim();
    final count = int.tryParse(_countController.text);
    final cost = double.tryParse(_costController.text);

    if (name.isEmpty || count == null || count <= 0 || cost == null || cost <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all valid details.')),
      );
      return;
    }

    ref.read(firestoreServiceProvider).purchaseShuttles(
      name: name,
      count: count,
      totalCost: cost,
    ).catchError((e) {
      debugPrint("Sync Error: $e");
    });

    _nameController.clear();
    _countController.text = '12';
    _costController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Purchased $count $name!')),
    );
  }

  void _showEditDialog(ShuttleInventory item) {
    final nameController = TextEditingController(text: item.name);
    final countController = TextEditingController(text: item.count.toString());
    final costController = TextEditingController(text: item.costPerItem.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: const Text('Edit Inventory', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Note: Adjusting quantity or cost will automatically update Pool Cash by the calculated difference!',
                style: TextStyle(color: Color(0xFFF87171), fontSize: 13, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Name', labelStyle: TextStyle(color: Colors.white70)),
              ),
              TextField(
                controller: countController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Quantity', labelStyle: TextStyle(color: Colors.white70)),
              ),
              TextField(
                controller: costController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Cost Per Item', labelStyle: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () {
                final newName = nameController.text.trim();
                final newCount = int.tryParse(countController.text) ?? item.count;
                final newCost = double.tryParse(costController.text) ?? item.costPerItem;

                ref.read(firestoreServiceProvider).updateInventory(
                  oldItem: item,
                  newName: newName,
                  newCount: newCount,
                  newCost: newCost,
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _deleteInventory(ShuttleInventory item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: const Text('Delete Inventory?', style: TextStyle(color: Colors.white)),
          content: Text('Delete ${item.name} from stock? The ${item.count} remaining shuttles will refund PKR ${(item.count * item.costPerItem).toStringAsFixed(0)} back to the pool cash!', style: const TextStyle(color: Colors.white70)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                ref.read(firestoreServiceProvider).deleteInventory(item);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF87171)),
              child: const Text('Delete & Refund', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final inventoryAsyncValue = ref.watch(inventoryStreamProvider);
    final statsAsyncValue = ref.watch(systemStatsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inventory & Purchases')),
      body: Column(
        children: [
          // Purchase Form
          Container(
            padding: const EdgeInsets.all(16.0),
            color: const Color(0xFF1E293B),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Purchase Shuttles (Admin)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                Row(
                  children: [
                     Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _nameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Shuttle Name', border: OutlineInputBorder(), labelStyle: TextStyle(color: Colors.white54)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: _countController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Qty', border: OutlineInputBorder(), labelStyle: TextStyle(color: Colors.white54)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _costController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Total Cost (PKR)', border: OutlineInputBorder(), labelStyle: TextStyle(color: Colors.white54)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _purchase,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), foregroundColor: Colors.white),
                        child: const Text('Buy', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                statsAsyncValue.when(
                  data: (stats) => Text('Current Pool Cash: PKR ${stats.cashInHand.toStringAsFixed(0)}', style: const TextStyle(color: Color(0xFF34D399), fontWeight: FontWeight.bold)),
                  loading: () => const SizedBox(),
                  error: (e, st) => const SizedBox(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.black45),
          // Current Inventory
          Expanded(
            child: inventoryAsyncValue.when(
              data: (inventory) {
                if (inventory.isEmpty) {
                  return const Center(child: Text('No shuttles in inventory.', style: TextStyle(color: Colors.white54)));
                }
                return ListView.builder(
                  itemCount: inventory.length,
                  itemBuilder: (context, index) {
                    final item = inventory[index];
                    return ListTile(
                      leading: const CircleAvatar(backgroundColor: Color(0xFF334155), child: Icon(Icons.sports_tennis, color: Colors.white)),
                      title: Text('${item.name} (PKR ${item.costPerItem.toStringAsFixed(1)} / ea)', style: const TextStyle(color: Colors.white)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: item.count > 0 ? const Color(0xFF34D399).withValues(alpha: 0.2) : const Color(0xFFF87171).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: item.count > 0 ? const Color(0xFF34D399) : const Color(0xFFF87171)),
                            ),
                            child: Text('${item.count} Left', style: TextStyle(fontWeight: FontWeight.bold, color: item.count > 0 ? const Color(0xFF34D399) : const Color(0xFFF87171))),
                          ),
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert, color: Colors.white54),
                            color: const Color(0xFF1E293B),
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showEditDialog(item);
                              } else if (value == 'delete') {
                                _deleteInventory(item);
                              }
                            },
                            itemBuilder: (BuildContext context) => [
                              const PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: Colors.white))),
                              const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.red))),
            ),
          )
        ],
      ),
    );
  }
}
