import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme/ergon_theme.dart';
import '../widgets/ergon_brand_art.dart';
import 'login_screen.dart';
import 'coop_screen.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  String? _currentUid;

  void _afterBuild(void Function(TaskProvider tasks) action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) action(context.read<TaskProvider>());
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          final colors = ErgonColors.of(context);
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ErgonBrandMark(size: 76),
                  const SizedBox(height: 16),
                  Text(
                    'Ergon',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: colors.brand,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final user = snapshot.data;

        if (user != null) {
          if (_currentUid != user.uid) {
            _currentUid = user.uid;
            _afterBuild((tasks) => tasks.listenToTasks(user.uid));
          }
          return const CoopScreen();
        }

        if (_currentUid != null) {
          _currentUid = null;
          _afterBuild((tasks) => tasks.stopListening());
        }
        return const LoginScreen();
      },
    );
  }
}
