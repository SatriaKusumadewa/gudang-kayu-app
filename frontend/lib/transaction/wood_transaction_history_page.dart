import 'package:flutter/material.dart';
import '../core/api_service.dart';
import '../core/auth_service.dart'; // ✅ Import untuk cek role
import '../models/wood_transaction_model.dart';
import 'wood_receipt_page.dart';
import 'transaction_report_service.dart'; // ✅ Import service laporan PDF

class WoodTransactionHistoryPage extends StatefulWidget {
  const WoodTransactionHistoryPage({super.key});

  @override
  State<WoodTransactionHistoryPage> createState() =>
      _WoodTransactionHistoryPageState();
}

class _WoodTransactionHistoryPageState
    extends State<WoodTransactionHistoryPage> {
  late Future<List<WoodTransaction>> future;
  String filter = "ALL"; // ALL / IN / OUT / DAMAGE
  bool isAdmin = false; // ✅ State untuk menyimpan status admin

  // Warna tema hijau (Konsisten dengan file lain)
  final Color _primaryColor = const Color(0xFF2E7D32);
  final Color _accentColor = const Color(0xFF4CAF50);
  final Color _lightGreen = const Color(0xFFE8F5E9);
  final Color _darkGreen = const Color(0xFF1B5E20);
  final Color _backgroundGreen = const Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    future = ApiService.getWoodTransactions();
    _checkRole(); // ✅ Cek role saat halaman dimuat
  }

  // ✅ Fungsi cek role admin
  void _checkRole() async {
    final role = await AuthService.getRole();
    if (mounted) {
      setState(() {
        isAdmin = role == 'admin';
      });
    }
  }

  void refresh() {
    setState(() {
      future = ApiService.getWoodTransactions();
    });
  }

  // Helper Warna Tipe Transaksi
  Color _typeColor(String type) {
    switch (type) {
      case "IN":
        return _accentColor;
      case "OUT":
        return const Color(0xFF2196F3);
      case "DAMAGE":
        return const Color(0xFFFF9800);
      default:
        return Colors.grey;
    }
  }

  // Helper Icon Tipe Transaksi
  IconData _typeIcon(String type) {
    switch (type) {
      case "IN":
        return Icons.add_circle_rounded;
      case "OUT":
        return Icons.remove_circle_rounded;
      case "DAMAGE":
        return Icons.warning_amber_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  // Helper Label Tipe Transaksi
  String _typeLabel(String type) {
    switch (type) {
      case "IN":
        return "Masuk";
      case "OUT":
        return "Keluar";
      case "DAMAGE":
        return "Rusak";
      default:
        return "Semua";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundGreen,
      appBar: AppBar(
        title: const Text(
          "Riwayat Transaksi",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: _darkGreen,
        actions: [
          // ✅ TOMBOL DOWNLOAD PDF (HANYA MUNCUL JIKA ADMIN)
          if (isAdmin)
            IconButton(
              icon: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _primaryColor.withOpacity(0.2)),
                ),
                child:
                    Icon(Icons.download_rounded, color: _primaryColor, size: 22),
              ),
              tooltip: "Download Laporan PDF",
              onPressed: () async {
                // 1. Ambil data transaksi
                final data = await future;

                // 2. Filter sesuai tab yang aktif
                final filteredData = filter == "ALL"
                    ? data
                    : data.where((e) => e.type == filter).toList();

                if (filteredData.isEmpty) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Tidak ada data untuk dicetak")),
                    );
                  }
                  return;
                }

                // 3. Tampilkan Loading
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Sedang membuat PDF...")),
                  );
                }

                try {
                  // 4. Generate & Buka PDF Otomatis
                  final path = await TransactionReportService.generateReport(
                    filteredData,
                    filterType: _typeLabel(filter),
                    printedBy: "Administrator",
                  );

                  // 5. Sukses
                  if (mounted) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text("Laporan berhasil dibuka!\nDisimpan di: $path"),
                        backgroundColor: _primaryColor,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text("Gagal: $e"),
                          backgroundColor: Colors.red),
                    );
                  }
                }
              },
            ),

          const SizedBox(width: 8),

          // Tombol Refresh
          IconButton(
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _lightGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.refresh_rounded,
                color: _primaryColor,
                size: 22,
              ),
            ),
            onPressed: refresh,
            tooltip: "Refresh",
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // === FILTER CHIPS ===
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip("ALL", "Semua", Icons.all_inclusive_rounded),
                      const SizedBox(width: 8),
                      _filterChip("IN", "Masuk", Icons.add_circle_rounded),
                      const SizedBox(width: 8),
                      _filterChip("OUT", "Keluar", Icons.remove_circle_rounded),
                      const SizedBox(width: 8),
                      _filterChip("DAMAGE", "Rusak", Icons.warning_rounded),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // === LIST TRANSAKSI ===
          Expanded(
            child: FutureBuilder<List<WoodTransaction>>(
              future: future,
              builder: (context, snap) {
                // Loading State
                if (snap.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(_primaryColor),
                            backgroundColor: _lightGreen,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Memuat riwayat...",
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Error State
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.error_outline_rounded,
                              size: 50,
                              color: Colors.red.shade400,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            "Gagal Memuat Data",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: _darkGreen,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(
                              "Terjadi kesalahan saat memuat riwayat transaksi.",
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade600,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: refresh,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            label: const Text(
                              "Coba Lagi",
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final data = snap.data ?? [];
                // Terapkan Filter
                final filtered = filter == "ALL"
                    ? data
                    : data.where((e) => e.type == filter).toList();

                // Empty State
                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _lightGreen,
                                  _primaryColor.withOpacity(0.1)
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              size: 60,
                              color: _primaryColor,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            filter == "ALL"
                                ? "Belum Ada Transaksi"
                                : "Tidak Ada Transaksi ${_typeLabel(filter)}",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: _darkGreen,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(
                              filter == "ALL"
                                  ? "Mulai dengan membuat transaksi pertama Anda"
                                  : "Tidak ada transaksi ${_typeLabel(filter).toLowerCase()} yang tercatat",
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade600,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (filter != "ALL")
                            OutlinedButton(
                              onPressed: () => setState(() => filter = "ALL"),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _primaryColor,
                                side: BorderSide(color: _primaryColor),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text("Lihat Semua Transaksi"),
                            ),
                        ],
                      ),
                    ),
                  );
                }

                // List Data
                return RefreshIndicator(
                  color: _primaryColor,
                  backgroundColor: Colors.white,
                  onRefresh: () async => refresh(),
                  child: ListView.builder(
                    itemCount: filtered.length,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemBuilder: (context, i) {
                      final t = filtered[i];
                      return _transactionCard(t, context);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget Chip Filter
  Widget _filterChip(String value, String label, IconData icon) {
    final selected = filter == value;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => filter = value),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? _typeColor(value) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? _typeColor(value) : Colors.grey.shade300,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : _typeColor(value),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : _typeColor(value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget Kartu Transaksi
  Widget _transactionCard(WoodTransaction t, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Navigasi ke Halaman Receipt/Detail
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WoodReceiptPage(code: t.transactionCode),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          splashColor: _lightGreen,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header dengan tipe
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _typeColor(t.type).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: _typeColor(t.type).withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _typeIcon(t.type),
                            size: 14,
                            color: _typeColor(t.type),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _typeLabel(t.type),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _typeColor(t.type),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 16),

                // Detail kayu (Nama & Ikon)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _lightGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.forest_rounded,
                        color: _primaryColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.woodName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _darkGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Kode: ${t.woodCode} • ${t.woodUnit}",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Informasi Angka (Jumlah & Kode TRX)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _typeColor(t.type).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: _typeColor(t.type).withOpacity(0.1)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Jumlah",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${t.qty} ${t.woodUnit}",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: _typeColor(t.type),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Kode Transaksi",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              t.transactionCode,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _darkGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Footer "Lihat Detail"
                Row(
                  children: [
                    const SizedBox(width: 6),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _lightGreen,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 12,
                            color: _primaryColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Lihat Detail",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}