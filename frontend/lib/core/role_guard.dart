import 'package:flutter/material.dart';
import 'auth_service.dart';

class RoleGuard {
  static Future<Widget> protect({
    required Widget page,
    bool adminOnly = false,
  }) async {
    final loggedIn = await AuthService.isLoggedIn();
    if (!loggedIn) {
      return const _RedirectLogin();
    }

    if (adminOnly && !await AuthService.isAdmin()) {
      return const _ForbiddenPage();
    }

    return page;
  }
}

class _RedirectLogin extends StatelessWidget {
  const _RedirectLogin();

  @override
  Widget build(BuildContext context) {
    Future.microtask(() {
      Navigator.pushReplacementNamed(context, "/");
    });
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ForbiddenPage extends StatelessWidget {
  const _ForbiddenPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Akses Ditolak")),
      body: const Center(child: Text("Anda tidak memiliki izin")),
    );
  }
}
