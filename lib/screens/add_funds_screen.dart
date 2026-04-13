import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../models/player.dart';

class AddFundsScreen extends ConsumerStatefulWidget {
  const AddFundsScreen({super.key});

  @override
  ConsumerState<AddFundsScreen> createState() => _AddFundsScreenState();
}

class _AddFundsScreenState extends ConsumerState<AddFundsScreen> {
  Player? _selectedPlayer;
  final TextEditingController _amountController = TextEditingController();
  bool _isRefund = false;

  void _addQuickChip(double amount) {
    final current = double.tryParse(_amountController.text) ?? 0.0;
    _amountController.text = (current + amount).toStringAsFixed(0);
  }

  void _submitDeposit() {
    if (_selectedPlayer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a player.')),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount.')),
      );
      return;
    }

    final firestoreService = ref.read(firestoreServiceProvider);
    
    // Fire and forget!
    firestoreService.addFunds(
      player: _selectedPlayer!,
      amount: amount,
      isRefund: _isRefund,
    ).catchError((e) {
      debugPrint("Sync Error: $e");
    });

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isRefund ? 'Refund processed!' : 'Deposit saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playersAsyncValue = ref.watch(playersStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Add / Refund Cash')),
      body: playersAsyncValue.when(
        data: (players) {
          if (players.isEmpty) {
            return const Center(child: Text('Add players in settings first.'));
          }

          // Auto-select first player if none is selected
          if (_selectedPlayer == null && players.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _selectedPlayer = players.first);
            });
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Player Dropdown
                DropdownButtonFormField<Player>(
                  decoration: const InputDecoration(
                    labelText: 'Select Player',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedPlayer,
                  items: players.map((p) {
                    return DropdownMenuItem(value: p, child: Text(p.name));
                  }).toList(),
                  onChanged: (val) {
                    setState(() => _selectedPlayer = val);
                  },
                ),
                const SizedBox(height: 24),

                // Amount Field
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Amount (PKR)',
                    labelStyle: TextStyle(fontSize: 18, color: Colors.white70),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                // Quick Chips
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ActionChip(
                      label: const Text('+500', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      backgroundColor: const Color(0xFF1E293B),
                      side: BorderSide.none,
                      onPressed: () => _addQuickChip(500),
                    ),
                    ActionChip(
                      label: const Text('+1000', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      backgroundColor: const Color(0xFF1E293B),
                      side: BorderSide.none,
                      onPressed: () => _addQuickChip(1000),
                    ),
                    ActionChip(
                      label: const Text('+1500', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      backgroundColor: const Color(0xFF1E293B),
                      side: BorderSide.none,
                      onPressed: () => _addQuickChip(1500),
                    ),
                    ActionChip(
                      label: const Text('+2000', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      backgroundColor: const Color(0xFF1E293B),
                      side: BorderSide.none,
                      onPressed: () => _addQuickChip(2000),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Contribution Toggle
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isRefund = false),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: !_isRefund ? const Color(0xFF34D399).withValues(alpha: 0.2) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: !_isRefund ? const Color(0xFF34D399) : Colors.transparent, width: 2),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '📥 Deposit',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: !_isRefund ? const Color(0xFF34D399) : const Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isRefund = true),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: _isRefund ? const Color(0xFFF87171).withValues(alpha: 0.2) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _isRefund ? const Color(0xFFF87171) : Colors.transparent, width: 2),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '📤 Refund',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _isRefund ? const Color(0xFFF87171) : const Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
              onPressed: _submitDeposit,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isRefund ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              child: Text(_isRefund ? 'Process Refund' : 'Save Deposit'),
            ),
          ),
        ),
      ),
    );
  }
}
