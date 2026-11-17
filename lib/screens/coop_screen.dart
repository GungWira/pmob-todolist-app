import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class CoopScreen extends StatefulWidget {
  const CoopScreen({super.key});

  @override
  State<CoopScreen> createState() => _CoopScreenState();
}

class _CoopScreenState extends State<CoopScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [KandangScreen(), HistoryScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.egg_outlined),
            selectedIcon: Icon(Icons.egg),
            label: 'Kandang',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class KandangScreen extends StatelessWidget {
  const KandangScreen({super.key});

  Future<void> _addSampleTask(BuildContext context) async {
    final provider = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final now = DateTime.now();
    try {
      await provider.addTask(
        Task(
          id: '',
          title: 'Telur contoh ${now.hour}:${now.minute}',
          createdAt: now,
          dueAt: now.add(const Duration(hours: 2)),
          notifId: provider.generateNotifId(),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menambah: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Kandang')),
      body: _buildBody(context, provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addSampleTask(context),
        icon: const Icon(Icons.add),
        label: const Text('Telur contoh'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TaskProvider provider) {
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            provider.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    if (provider.tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🪹', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              'Kandang kosong, tambah telur pertamamu',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: provider.tasks.length,
      itemBuilder: (context, index) {
        final task = provider.tasks[index];
        return ListTile(
          leading: Text(
            task.isHatched ? '🐥' : (task.isRotten ? '🥚' : '🥚'),
            style: const TextStyle(fontSize: 24),
          ),
          title: Text(task.title),
          subtitle: Text(
            '${task.subtasks.where((s) => s.done).length}/'
            '${task.subtasks.length} retakan',
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => provider.deleteTask(task.id),
          ),
        );
      },
    );
  }
}
