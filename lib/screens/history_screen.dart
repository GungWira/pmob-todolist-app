import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _sending = false;

  Future<void> _sendTestNotification() async {
    setState(() => _sending = true);

    final granted = await NotificationService.instance.requestPermission();
    if (!mounted) return;

    if (!granted) {
      setState(() => _sending = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Izin notifikasi ditolak')));
      return;
    }

    await NotificationService.instance.showTestNotification();
    if (!mounted) return;

    setState(() => _sending = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Notifikasi tes dikirim')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: Center(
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
              onPressed: _sending ? null : _sendTestNotification,
              icon: _sending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.notifications_active_outlined),
              label: const Text('Tes notifikasi'),
            ),
          ],
        ),
      ),
    );
  }
}
