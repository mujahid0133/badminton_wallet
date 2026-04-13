import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../models/player.dart';
import '../models/shuttle_inventory.dart';

class LogShuttleScreen extends ConsumerStatefulWidget {
  const LogShuttleScreen({super.key});

  @override
  ConsumerState<LogShuttleScreen> createState() => _LogShuttleScreenState();
}

class _LogShuttleScreenState extends ConsumerState<LogShuttleScreen> {
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _costController = TextEditingController(text: '300');
  final Set<String> _selectedPlayerIds = {};
  ShuttleInventory? _selectedShuttle;

  void _togglePlayer(String playerId) {
    setState(() {
      if (_selectedPlayerIds.contains(playerId)) {
        _selectedPlayerIds.remove(playerId);
      } else {
        _selectedPlayerIds.add(playerId);
      }
    });
  }

  void _selectShuttle(ShuttleInventory? shuttle) {
    setState(() {
      _selectedShuttle = shuttle;
      if (shuttle != null) {
        _costController.text = shuttle.costPerItem.toStringAsFixed(0);
      } else {
        _costController.text = '300'; // Default general cost
      }
    });
  }

  void _submitDeduction(List<Player> allPlayers) {
    if (_selectedPlayerIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one player!')),
      );
      return;
    }

    final cost = double.tryParse(_costController.text);
    if (cost == null || cost <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid shuttle cost.')),
      );
      return;
    }

    final firestoreService = ref.read(firestoreServiceProvider);
    final selectedPlayers = allPlayers.where((p) => _selectedPlayerIds.contains(p.id)).toList();

    // Fire and forget (Offline-first speed)
    firestoreService.logShuttleDeduction(
      totalCost: cost,
      selectedPlayers: selectedPlayers,
      date: _selectedDate,
      usedShuttle: _selectedShuttle,
    ).catchError((e) {
      debugPrint("Sync Error: $e");
    });

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shuttle deduction logged!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playersAsyncValue = ref.watch(playersStreamProvider);
    final inventoryAsyncValue = ref.watch(inventoryStreamProvider);

    final cost = double.tryParse(_costController.text) ?? 0;
    final costPerHead = _selectedPlayerIds.isNotEmpty ? cost / _selectedPlayerIds.length : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Shuttle'),
      ),
      body: playersAsyncValue.when(
        data: (players) {
          if (players.isEmpty) {
            return const Center(child: Text('Add players in settings first.'));
          }

          return Column(
            children: [
              // Inventory Chips Header
              inventoryAsyncValue.when(
                data: (inventory) {
                  final availableShuttles = inventory.where((s) => s.count > 0).toList();
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('General Cost'),
                          selected: _selectedShuttle == null,
                          onSelected: (_) => _selectShuttle(null),
                          selectedColor: Colors.grey.shade300,
                        ),
                        const SizedBox(width: 8),
                        ...availableShuttles.map((shuttle) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text('${shuttle.name} (PKR ${shuttle.costPerItem.toStringAsFixed(0)}) [${shuttle.count}]'),
                              selected: _selectedShuttle?.id == shuttle.id,
                              onSelected: (_) => _selectShuttle(shuttle),
                              selectedColor: Colors.blue.shade100,
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (e, st) => Text('Inventory Error: $e'),
              ),
              const Divider(),
              // Inputs Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() => _selectedDate = date);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: _costController,
                        keyboardType: TextInputType.number,
                        readOnly: _selectedShuttle != null, // Lock if specific shuttle selected
                        decoration: InputDecoration(
                          labelText: 'Cost (PKR)',
                          border: const OutlineInputBorder(),
                          fillColor: _selectedShuttle != null ? Colors.grey.shade200 : null,
                          filled: _selectedShuttle != null,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              // Grid of Players
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16.0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: players.length,
                  itemBuilder: (context, index) {
                    final player = players[index];
                    final isSelected = _selectedPlayerIds.contains(player.id);
                    return GestureDetector(
                      onTap: () => _togglePlayer(player.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF38BDF8).withValues(alpha: 0.2) : const Color(0xFF1E293B),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF38BDF8) : Colors.transparent,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isSelected ? [
                             BoxShadow(color: const Color(0xFF38BDF8).withValues(alpha: 0.3), blurRadius: 8)
                          ] : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          player.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Dynamic Footer Text
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  '${_selectedPlayerIds.length} Players | PKR ${costPerHead.toStringAsFixed(0)} / head',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            height: 60,
            child: ElevatedButton(
              onPressed: () {
                playersAsyncValue.whenData((players) {
                  _submitDeduction(players);
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              child: const Text('Confirm & Deduct'),
            ),
          ),
        ),
      ),
    );
  }
}
