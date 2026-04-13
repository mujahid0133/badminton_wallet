import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import 'log_shuttle_screen.dart';
import 'add_funds_screen.dart';
import 'history_screen.dart';
import 'manage_players_screen.dart';
import 'inventory_screen.dart';

class CommandCenterScreen extends ConsumerWidget {
  const CommandCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playersAsyncValue = ref.watch(playersStreamProvider);
    final statsAsyncValue = ref.watch(systemStatsStreamProvider);
    final totalLiability = ref.watch(totalLiabilityProvider);
    final totalDeficit = ref.watch(totalDeficitProvider);
    final inventoryAsync = ref.watch(inventoryStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Command Center', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.dangerous, color: Colors.redAccent),
            tooltip: 'FLUSH DATABASE',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: const Color(0xFF1E293B),
                  title: const Text('WIPE EVERYTHING?', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                  content: const Text('This will permanently delete ALL players, ALL inventory, ALL history, and reset Pool Cash to zero. Are you 100% sure?', style: TextStyle(color: Colors.white)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                      onPressed: () => Navigator.pop(context, true), 
                      child: const Text('NUKE IT', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref.read(firestoreServiceProvider).flushDatabase();
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Database Completely Flushed!')));
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InventoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ManagePlayersScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(top: 24.0, bottom: 32.0, left: 16.0, right: 16.0),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
              ),
              borderRadius: BorderRadius.only(
                 bottomLeft: Radius.circular(32),
                 bottomRight: Radius.circular(32),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                statsAsyncValue.when(
                  data: (stats) => _buildSummaryCard(
                    'Pool Cash', 
                    stats.cashInHand, 
                    stats.cashInHand < 0 ? const Color(0xFFF87171) : const Color(0xFF38BDF8), 
                    context
                  ),
                  loading: () => _buildSummaryCard('Pool Cash', 0, const Color(0xFF38BDF8), context),
                  error: (_, __) => _buildSummaryCard('Pool Cash', 0, const Color(0xFF38BDF8), context),
                ),
                _buildSummaryCard('Liability', totalLiability, const Color(0xFF34D399), context),
                _buildSummaryCard('Deficit', totalDeficit.abs(), const Color(0xFFF87171), context),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Shuttle Inventory Section
          inventoryAsync.when(
            data: (inventory) {
              if (inventory.isEmpty) return const SizedBox();
              final totalShuttles = inventory.fold<int>(0, (sum, item) => sum + item.count);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.sports_tennis, color: Color(0xFF38BDF8), size: 18),
                          const SizedBox(width: 8),
                          const Text('Shuttles in Hand', style: TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w600, fontSize: 13)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: totalShuttles > 0 ? const Color(0xFF34D399).withValues(alpha: 0.15) : const Color(0xFFF87171).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: totalShuttles > 0 ? const Color(0xFF34D399) : const Color(0xFFF87171)),
                            ),
                            child: Text(
                              '$totalShuttles Total',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: totalShuttles > 0 ? const Color(0xFF34D399) : const Color(0xFFF87171),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: inventory.map((item) {
                          final isEmpty = item.count == 0;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isEmpty ? const Color(0xFF0F172A) : const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isEmpty ? const Color(0xFF475569) : const Color(0xFF38BDF8).withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.sports_tennis,
                                  size: 14,
                                  color: isEmpty ? const Color(0xFF475569) : const Color(0xFF38BDF8),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  item.name,
                                  style: TextStyle(
                                    color: isEmpty ? const Color(0xFF475569) : Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isEmpty ? const Color(0xFF334155) : const Color(0xFF38BDF8).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${item.count}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: isEmpty ? const Color(0xFF64748B) : const Color(0xFF38BDF8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            },
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: playersAsyncValue.when(
              data: (players) {
                if (players.isEmpty) {
                  return const Center(child: Text('No players yet.', style: TextStyle(color: Colors.white70)));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: players.length,
                  itemBuilder: (context, index) {
                    final player = players[index];
                    final isNegative = player.balance < 0;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF334155),
                          child: Text(
                            player.name[0].toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                        title: Text(
                          player.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                        trailing: Text(
                          'PKR ${player.balance.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isNegative ? const Color(0xFFF87171) : const Color(0xFF34D399),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.red))),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'btn1',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddFundsScreen()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add Funds', style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFF34D399),
          ),
          const SizedBox(height: 16),
          FloatingActionButton.extended(
            heroTag: 'btn2',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LogShuttleScreen()),
            ),
            icon: const Icon(Icons.sports_tennis),
            label: const Text('Log Game', style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFF38BDF8),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color valueColor, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF94A3B8), // Slate 400
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            amount.toStringAsFixed(0),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
