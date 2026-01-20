import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; // ✅ Pastikan library ini sudah diinstall
import 'package:frontend/screens/profile/profile_page.dart';
import '../../core/auth_service.dart';
import '../../core/api_service.dart';
import '../../models/wood_model.dart';
import '../wood/wood_list_page.dart';
import '../../transaction/wood_transaction_history_page.dart';
import '../user/user_list_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String role = "petugas";
  late Future<List<Wood>> summaryFuture;

  // Warna Grafik
  final List<Color> _chartColors = [
    const Color(0xFF4CAF50), // Hijau
    const Color(0xFF2196F3), // Biru
    const Color(0xFFFF9800), // Orange
    const Color(0xFF9C27B0), // Ungu
    const Color(0xFFF44336), // Merah
    const Color(0xFF795548), // Coklat
  ];

  @override
  void initState() {
    super.initState();
    _loadRole();
    summaryFuture = ApiService.getWoodSummary();
  }

  Future<void> _loadRole() async {
    role = await AuthService.getRole();
    if (mounted) setState(() {});
  }

  Future<void> _refresh() async {
    setState(() {
      summaryFuture = ApiService.getWoodSummary();
    });
  }

  int _sum(List<Wood> list, int Function(Wood w) pick) {
    return list.fold(0, (prev, element) => prev + pick(element));
  }

  // ===== WIDGET HELPER: KARTU SUMMARY KECIL =====
  Widget _statTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ===== LOGIC PIE CHART =====
  List<PieChartSectionData> _buildPieSections(List<Wood> woods) {
    // Urutkan berdasarkan stok terbanyak
    var sorted = List<Wood>.from(woods)..sort((a, b) => b.stock.compareTo(a.stock));
    if (sorted.length > 5) sorted = sorted.sublist(0, 5); // Ambil Top 5

    double total = sorted.fold(0, (sum, item) => sum + item.stock);
    if (total == 0) return [];

    return List.generate(sorted.length, (i) {
      final wood = sorted[i];
      final isLarge = i == 0;
      final radius = isLarge ? 55.0 : 45.0;
      
      return PieChartSectionData(
        color: _chartColors[i % _chartColors.length],
        value: wood.stock.toDouble(),
        title: '${((wood.stock / total) * 100).toStringAsFixed(0)}%',
        radius: radius,
        titleStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    });
  }

  // ===== LOGIC BAR CHART =====
  List<BarChartGroupData> _buildBarGroups(List<Wood> woods) {
    var top5 = woods.take(5).toList();
    return List.generate(top5.length, (i) {
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: top5[i].totalIn.toDouble(),
            color: Colors.green,
            width: 10,
            borderRadius: BorderRadius.circular(2),
          ),
          BarChartRodData(
            toY: top5[i].totalOut.toDouble(),
            color: Colors.orange,
            width: 10,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      );
    });
  }

  // ===== Drawer Item =====
  Widget _drawerItem({
    required IconData icon,
    required String title,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF4CAF50).withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? const Color(0xFF2E7D32) : Colors.grey.shade600),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isSelected ? const Color(0xFF2E7D32) : Colors.grey.shade800,
          ),
        ),
        onTap: onTap,
        dense: true,
      ),
    );
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, "/", (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == "admin";

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text("Dashboard", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.green),
            onPressed: _refresh,
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Color(0xFF2E7D32)),
                accountName: const Text("Gudang Kayu Hijau", style: TextStyle(fontWeight: FontWeight.bold)),
                accountEmail: Text("Role: ${role.toUpperCase()}"),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Color(0xFF2E7D32)),
                ),
              ),
              _drawerItem(
                icon: Icons.dashboard, 
                title: "Dashboard", 
                isSelected: true, 
                onTap: () => Navigator.pop(context)
              ),
              _drawerItem(
                icon: Icons.forest, 
                title: "Manajemen Kayu", 
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => WoodListPage()));
                }
              ),
              _drawerItem(
                icon: Icons.history, 
                title: "Riwayat Transaksi", 
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const WoodTransactionHistoryPage()));
                }
              ),
              if (isAdmin)
                _drawerItem(
                  icon: Icons.people, 
                  title: "Kelola Pengguna", 
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => UserListPage()));
                  }
                ),
              const Divider(),
              _drawerItem(
                icon: Icons.logout, 
                title: "Keluar", 
                onTap: _logout
              ),
            ],
          ),
        ),
      ),
      body: FutureBuilder<List<Wood>>(
        future: summaryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.green));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final list = snapshot.data ?? [];
          final totalStock = _sum(list, (w) => w.stock);
          final totalIn = _sum(list, (w) => w.totalIn);
          final totalOut = _sum(list, (w) => w.totalOut);
          final totalDamage = _sum(list, (w) => w.damagedStock);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. KARTU SUMMARY (Grid 2x2)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.5,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    _statTile(title: "Total Stok", value: "$totalStock", icon: Icons.inventory_2, color: Colors.blue),
                    _statTile(title: "Stok Rusak", value: "$totalDamage", icon: Icons.warning, color: Colors.red),
                    _statTile(title: "Total Masuk", value: "$totalIn", icon: Icons.login, color: Colors.green),
                    _statTile(title: "Total Keluar", value: "$totalOut", icon: Icons.logout, color: Colors.orange),
                  ],
                ),

                const SizedBox(height: 24),

                // 2. PIE CHART (Komposisi)
                if (list.isNotEmpty) ...[
                  const Text("Komposisi Stok Gudang", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    height: 220,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 30,
                              sections: _buildPieSections(list),
                            ),
                          ),
                        ),
                        // Legend
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(list.take(5).length, (i) {
                            var sorted = List<Wood>.from(list)..sort((a, b) => b.stock.compareTo(a.stock));
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Container(width: 10, height: 10, color: _chartColors[i % _chartColors.length]),
                                  const SizedBox(width: 6),
                                  Text(sorted[i].code, style: const TextStyle(fontSize: 11)),
                                ],
                              ),
                            );
                          }),
                        )
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // 3. BAR CHART (Aktivitas)
                if (list.isNotEmpty) ...[
                  const Text("Aktivitas Pengelolaan Kayu", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    height: 250,
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (val, meta) {
                                int idx = val.toInt();
                                if (idx >= 0 && idx < list.length && idx < 5) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(list[idx].code, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: _buildBarGroups(list),
                        gridData: const FlGridData(show: false),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 12, height: 12, color: Colors.green),
                      const SizedBox(width: 4),
                      const Text("Masuk", style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 16),
                      Container(width: 12, height: 12, color: Colors.orange),
                      const SizedBox(width: 4),
                      const Text("Keluar", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],

                const SizedBox(height: 30),

                // 4. TOMBOL CEPAT (Quick Actions)
                const Text("Menu Cepat", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _quickBtn(context, "Stok Kayu", Icons.forest, Colors.green, WoodListPage()),
                    const SizedBox(width: 12),
                    _quickBtn(context, "Transaksi", Icons.receipt_long, Colors.blue, const WoodTransactionHistoryPage()),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _quickBtn(BuildContext context, String label, IconData icon, Color color, Widget page) {
    return Expanded(
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}