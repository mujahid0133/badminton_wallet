import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';

class ManagePlayersScreen extends ConsumerStatefulWidget {
  const ManagePlayersScreen({super.key});

  @override
  ConsumerState<ManagePlayersScreen> createState() => _ManagePlayersScreenState();
}

class _ManagePlayersScreenState extends ConsumerState<ManagePlayersScreen> {
  final TextEditingController _nameController = TextEditingController();

  void _addPlayer() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    ref.read(firestoreServiceProvider).addPlayer(name).catchError((e) {
      debugPrint("Sync Error: $e");
    });
    
    _nameController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name added!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playersAsyncValue = ref.watch(playersStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Players'),
      ),
      body: Column(
        children: [
          // Add Player Form
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'New Player Name',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addPlayer(),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _addPlayer,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          const Divider(),
          // Existing Players List
          Expanded(
            child: playersAsyncValue.when(
              data: (players) {
                if (players.isEmpty) return const Center(child: Text('No players yet.'));
                return ListView.builder(
                  itemCount: players.length,
                  itemBuilder: (context, index) {
                    final player = players[index];
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(player.name),
                      subtitle: Text('Balance: PKR ${player.balance.toStringAsFixed(0)}'),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          )
        ],
      ),
    );
  }
}
