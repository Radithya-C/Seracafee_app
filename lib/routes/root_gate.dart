import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seracafee_app/core/theme/app_theme.dart';
import 'package:seracafee_app/providers/auth_provider.dart';
import 'package:seracafee_app/screens/auth/login_screen.dart';
import 'package:seracafee_app/screens/customer/customer_shell.dart';
import 'package:seracafee_app/screens/staff/staff_shell.dart';
import 'package:seracafee_app/widgets/common.dart';

/// Menentukan layar utama berdasarkan status login dan role dari server.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.status) {
      case AuthStatus.initializing:
        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppLogo(width: 200),
                SizedBox(height: 20),
                CircularProgressIndicator(color: AppColors.primary),
              ],
            ),
          ),
        );
      case AuthStatus.failed:
        return Scaffold(
          body: SafeArea(
            child: ErrorView(
              message: auth.startupError ?? 'Gagal memulihkan sesi.',
              onRetry: () => context.read<AuthProvider>().init(),
              secondaryLabel: 'Keluar',
              onSecondary: () => context.read<AuthProvider>().logout(),
            ),
          ),
        );
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        final user = auth.user!;
        if (user.isStaff) return StaffShell(user: user);
        return const CustomerShell();
    }
  }
}
