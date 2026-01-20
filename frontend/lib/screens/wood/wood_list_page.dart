import 'package:flutter/material.dart';
import 'package:frontend/screens/wood/wood_detail_page.dart';
import '../../core/api_service.dart';
import '../../core/auth_service.dart';
import '../../models/wood_model.dart';
import '../../transaction/wood_transaction_page.dart';
import 'wood_form_page.dart';
import 'wood_create_page.dart';

class WoodListPage extends StatefulWidget {
  const WoodListPage({super.key});

  @override
  State<WoodListPage> createState() => _WoodListPageState();
}

class _WoodListPageState extends State<WoodListPage> {
  late Future<List<Wood>> woodsFuture;
  String role = "petugas";
  
  // Variabel Search & Filter
  List<Wood> _woods = [];         // Data Asli
  List<Wood> _filteredWoods = []; // Data Hasil Filter
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedFilter = "Semua"; // Pilihan Filter

  // Warna Tema
  final Color _primaryColor = const Color(0xFF2E7D32);
  final Color _accentColor = const Color(0xFF4CAF50);
  final Color _lightGreen = const Color(0xFFE8F5E9);
  final Color _darkGreen = const Color(0xFF1B5E20);
  final Color _successGreen = const Color(0xFF4CAF50);
  final Color _warningOrange = const Color(0xFFFF9800);
  final Color _infoBlue = const Color(0xFF2196F3);
  final Color _dangerRed = const Color(0xFFF44336);

  @override
  void initState() {
    super.initState();
    refresh();
    loadRole();
    _searchCtrl.addListener(_runFilter); 
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void refresh() {
    setState(() {
      woodsFuture = ApiService.getWoodSummary().then((woods) {
        _woods = woods;
        _runFilter(); 
        return woods;
      });
    });
  }

  void loadRole() async {
    role = await AuthService.getRole();
    if (mounted) setState(() {});
  }

  // LOGIKA FILTER
  void _runFilter() {
    final query = _searchCtrl.text.toLowerCase();
    setState(() {
      _filteredWoods = _woods.where((wood) {
        final matchSearch = wood.name.toLowerCase().contains(query) || 
                            wood.code.toLowerCase().contains(query);
        bool matchType = true;
        if (_selectedFilter != "Semua") {
          matchType = wood.type.toLowerCase().contains(_selectedFilter.toLowerCase());
        }
        return matchSearch && matchType;
      }).toList();
    });
  }

  // Widget Filter Chip
  Widget _filterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
          _runFilter();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? _primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? _primaryColor : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : Colors.grey.shade700, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _openTransaction(Wood wood, TransactionType type) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WoodTransactionPage(type: type, wood: wood),
        fullscreenDialog: true,
      ),
    );
    if (result == true) refresh();
  }

  Future<void> _openTransactionFromSheet(BuildContext sheetContext, Wood wood, TransactionType type) async {
    Navigator.pop(sheetContext);
    await _openTransaction(wood, type);
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [_lightGreen, _primaryColor.withOpacity(0.1)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.search_off_rounded, size: 60, color: _primaryColor),
          ),
          const SizedBox(height: 24),
          Text("Data Tidak Ditemukan", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _darkGreen)),
          const SizedBox(height: 12),
          Text("Coba ubah kata kunci pencarian atau filter Anda", style: TextStyle(fontSize: 14, color: Colors.grey.shade600), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Manajemen Kayu", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.grey.withOpacity(0.1),
        foregroundColor: _darkGreen,
        actions: [
          IconButton(
            icon: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: _lightGreen, borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.refresh_rounded, color: _primaryColor, size: 22),
            ),
            onPressed: refresh,
            tooltip: "Refresh",
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // BAGIAN SEARCH & FILTER
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: "Cari nama atau kode kayu...",
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty 
                      ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchCtrl.clear(); _runFilter(); })
                      : null,
                    filled: true,
                    fillColor: _lightGreen.withOpacity(0.5),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip("Semua"),
                      _filterChip("Solid"),
                      _filterChip("Olahan"),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // LIST DATA
          Expanded(
            child: FutureBuilder<List<Wood>>(
              future: woodsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (_filteredWoods.isEmpty) {
                  return _emptyState();
                }
                return RefreshIndicator(
                  color: _primaryColor,
                  backgroundColor: Colors.white,
                  onRefresh: () async => refresh(),
                  child: ListView.builder(
                    itemCount: _filteredWoods.length,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      return _woodItemCard(_filteredWoods[index], index);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: role == "admin"
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WoodCreatePage(), fullscreenDialog: true),
                );
                if (result == true) refresh();
              },
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 4,
              icon: const Icon(Icons.add_rounded, size: 24),
              label: const Text("Tambah Kayu", style: TextStyle(fontWeight: FontWeight.w600)),
            )
          : null,
    );
  }

  // ✅ WIDGET ITEM CARD YANG DIPERBARUI
  Widget _woodItemCard(Wood wood, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showWoodActions(wood),
          borderRadius: BorderRadius.circular(20),
          splashColor: _accentColor.withOpacity(0.1),
          highlightColor: _lightGreen.withOpacity(0.3),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _lightGreen,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _primaryColor.withOpacity(0.2)),
                      ),
                      child: Text(
                        wood.code,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _darkGreen,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    // kanan: stok rendah + menu admin
                    Row(
                      children: [
                        if (wood.stock <= 10)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.warning_rounded, size: 14, color: Colors.orange),
                                SizedBox(width: 4),
                                Text(
                                  "Stok Rendah",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        if (role == "admin") ...[
                          const SizedBox(width: 8),
                          _adminMenuButton(wood), // ✅ tombol hapus/edit
                        ],
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                
                // ✅ UPDATE TAMPILAN DISINI
                Text(wood.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkGreen)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.category_outlined, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 6),
                    Text(
                      "${wood.type}, ${wood.unit}", // Format: Jenis, Satuan
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _statInfo("Stok", "${wood.stock}", Icons.inventory_2, _primaryColor)),
                    Expanded(child: _statInfo("Masuk", "${wood.totalIn}", Icons.login, Colors.green)),
                    Expanded(child: _statInfo("Keluar", "${wood.totalOut}", Icons.logout, Colors.blue)),
                    Expanded(child: _statInfo("Rusak", "${wood.damagedStock}", Icons.warning_amber_rounded, _warningOrange)),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statInfo(String label, String val, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 4),
        Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _adminMenuButton(Wood wood) {
  return PopupMenuButton<String>(
    onSelected: (value) async {
      if (value == 'edit') {
        final res = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WoodFormPage(wood: wood)),
        );
        if (res == true) refresh();
      }
      if (value == 'delete') {
        _showDeleteConfirmation(wood);
      }
    },
    itemBuilder: (context) => const [
      PopupMenuItem(value: 'edit', child: Text("Edit")),
      PopupMenuItem(value: 'delete', child: Text("Hapus")),
    ],
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    icon: const Icon(Icons.more_vert),
  );
}

void _showDeleteConfirmation(Wood wood) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Hapus Data Kayu"),
      content: Text(
        "Yakin ingin menghapus '${wood.name}'?\nTindakan ini tidak bisa dibatalkan.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: _dangerRed),
          onPressed: () async {
            Navigator.pop(ctx);
            final ok = await ApiService.deleteWood(wood.id);

            if (!mounted) return;
            if (ok) {
              refresh();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("✅ Data kayu berhasil dihapus")),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("❌ Gagal menghapus data kayu")),
              );
            }
          },
          child: const Text("Hapus"),
        ),
      ],
    ),
  );
}


  // ... (Bagian Bottom Sheet dan lain-lain tetap sama) ...
  void _showWoodActions(Wood wood) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, color: Colors.grey.shade300),
            const SizedBox(height: 20),
            Text(wood.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _menuBtn("Masuk", Icons.add_circle, _successGreen, () => _openTransactionFromSheet(sheetContext, wood, TransactionType.inWood)),
                _menuBtn("Keluar", Icons.remove_circle, _infoBlue, () => _openTransactionFromSheet(sheetContext, wood, TransactionType.outWood)),
                _menuBtn("Rusak", Icons.warning, _warningOrange, () => _openTransactionFromSheet(sheetContext, wood, TransactionType.damage)),
                // _menuBtn("Opname", Icons.fact_check, Colors.purple, () => _openTransactionFromSheet(sheetContext, wood, TransactionType.adjustment)),
                _menuBtn("Detail", Icons.info, _primaryColor, () {
                  Navigator.pop(sheetContext);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => WoodDetailPage(wood: wood)));
                }),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _menuBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.1), radius: 24, child: Icon(icon, color: color)),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}