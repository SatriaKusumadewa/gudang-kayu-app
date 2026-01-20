import 'package:flutter/material.dart';
import '../core/auth_service.dart';

class AppDrawer extends StatefulWidget {
  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String? role;

  @override
  void initState() {
    super.initState();
    loadRole();
  }

  void loadRole() async {
    role = await AuthService.getRole();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Gudang Kayu",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("Role: ${role ?? "-"}"),
              ],
            ),
          ),

          ListTile(
            leading: Icon(Icons.inventory),
            title: Text("Stok Kayu"),
            onTap: () => Navigator.pushNamed(context, "/woods"),
          ),

          if (role == "admin")
            ListTile(
              leading: Icon(Icons.people),
              title: Text("Manajemen User"),
              onTap: () => Navigator.pushNamed(context, "/users"),
            ),

          Divider(),

          ListTile(
            leading: Icon(Icons.logout),
            title: Text("Logout"),
            onTap: () async {
              await AuthService.logout();
              Navigator.pushReplacementNamed(context, "/");
            },
          ),
        ],
      ),
    );
  }
}
