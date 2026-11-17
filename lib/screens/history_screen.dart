import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/notification_service.dart';

const _testScheduleNotifId = 990001;

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _busy = false;

  Future<bool> _ensurePermission() async {
    final granted = await NotificationService.instance.requestPermission();
    if (!mounted) return false;
    if (!granted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Izin notifikasi ditolak')));
    }
    return granted;
  }

  Future<void> _sendTestNotification() async {
    setState(() => _busy = true);
    try {
      if (!await _ensurePermission()) return;
      await NotificationService.instance.showTestNotification();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Notifikasi tes dikirim')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengirim tes: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scheduleTestNotification() async {
    setState(() => _busy = true);
    try {
      if (!await _ensurePermission()) return;
      final now = DateTime.now();
      await NotificationService.instance.schedule(
        Task(
          id: 'uji-jadwal',
          title: 'Telur uji jadwal',
          createdAt: now,
          dueAt: now.add(const Duration(minutes: 2)),
          reminderMinutes: 1,
          notifId: _testScheduleNotifId,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengingat 1 menit dan deadline 2 menit dijadwalkan'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menjadwalkan: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelTestNotification() async {
    setState(() => _busy = true);
    try {
      final now = DateTime.now();
      await NotificationService.instance.cancel(
        Task(
          id: 'uji-jadwal',
          title: 'Telur uji jadwal',
          createdAt: now,
          notifId: _testScheduleNotifId,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Jadwal uji dibatalkan')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membatalkan: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('📜', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                'Belum dikerjakan',
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 4),
              Text(
                'Bagian C: History, rekor, streak, grafik 7 hari',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: _busy ? null : _sendTestNotification,
                icon: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.notifications_active_outlined),
                label: const Text('Tes notifikasi'),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: _busy ? null : _scheduleTestNotification,
                icon: const Icon(Icons.schedule),
                label: const Text('Jadwalkan uji 1 & 2 menit'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _busy ? null : _cancelTestNotification,
                icon: const Icon(Icons.notifications_off_outlined),
                label: const Text('Batal jadwal uji'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
