import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // 1. Tambahkan import ini
import 'core/role_guard.dart';
import 'screens/auth/login_page.dart';
import 'screens/dashboard/dashboard_page.dart';
import 'screens/wood/wood_list_page.dart';
import 'screens/user/user_list_page.dart';
import 'screens/user/user_register_page.dart';

// 2. Ubah void main() menjadi async
void main() async {
  // 3. Pastikan binding flutter terinisialisasi
  WidgetsFlutterBinding.ensureInitialized();
  
  // 4. Inisialisasi format tanggal bahasa Indonesia
  await initializeDateFormatting('id_ID', null); 

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Opsional: Hilangkan banner debug
      initialRoute: '/',
      routes: {
        '/': (_) => LoginPage(),
        '/dashboard': (_) => const DashboardPage(),
        '/wood': (_) => WoodListPage(),
        '/users': (_) => FutureBuilder<Widget>(
              future: RoleGuard.protect(
                page: UserListPage(),
                adminOnly: true,
              ),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                return snapshot.data!;
              },
            ),
        '/register-user': (_) => RegisterUserPage(),
      },
    );
  }
}