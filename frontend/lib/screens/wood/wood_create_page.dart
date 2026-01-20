import 'package:flutter/material.dart';
import '../../core/api_service.dart';

class WoodCreatePage extends StatefulWidget {
  const WoodCreatePage({super.key});

  @override
  State<WoodCreatePage> createState() => _WoodCreatePageState();
}

class _WoodCreatePageState extends State<WoodCreatePage> {
  final _formKey = GlobalKey<FormState>();
  
  // ✅ UPDATE: Controller hanya untuk Kode dan Nama
  final codeCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  
  // ✅ UPDATE: Variabel untuk Dropdown (Pengganti controller text manual)
  String? selectedType;
  String? selectedUnit;
  
  bool loading = false;
  bool generatingCode = false; // Loading saat mencari nomor urut

  // ✅ UPDATE: Pilihan Data Dropdown (Sesuai Permintaan)
  final List<String> typeOptions = [
    "Kayu Solid",
    "Kayu Olahan"
  ];

  final List<String> unitOptions = [
    "Batang",
    "Meter",
    "Kilogram",
    "Lembar",
    "Kubik",
    "Ikat",
    "Pcs"
  ];

  // Warna tema hijau (Tetap sesuai kode asli)
  final Color _primaryColor = const Color(0xFF2E7D32);
  final Color _accentColor = const Color(0xFF4CAF50);
  final Color _lightGreen = const Color(0xFFE8F5E9);
  final Color _darkGreen = const Color(0xFF1B5E20);
  final Color _backgroundGreen = const Color(0xFFF1F8E9);

  @override
  void initState() {
    super.initState();
    _generateSequentialCode(); // ✅ Panggil fungsi urut otomatis saat buka
  }

  // ✅ FITUR BARU: GENERATE KODE BERURUTAN (K-299 -> K-300)
  Future<void> _generateSequentialCode() async {
    setState(() => generatingCode = true);
    
    try {
      // 1. Minta data kayu yang sudah ada
      // Pastikan ApiService.getWoodSummary() mengembalikan List<Wood>
      final woods = await ApiService.getWoodSummary();
      
      int maxNumber = 0;

      // 2. Cari angka terbesar yang sudah ada
      if (woods.isNotEmpty) {
        for (var wood in woods) {
          // Asumsi format kode "K-001" atau "K001". Ambil hanya angkanya.
          String cleanCode = wood.code.replaceAll(RegExp(r'[^0-9]'), '');
          int? number = int.tryParse(cleanCode);
          if (number != null && number > maxNumber) {
            maxNumber = number;
          }
        }
      }

      // 3. Tambahkan 1
      int nextNumber = maxNumber + 1;

      // 4. Format jadi 3 digit (contoh: 5 jadi "005")
      String formattedNumber = nextNumber.toString().padLeft(3, '0');

      if (mounted) {
        // Set ke controller
        codeCtrl.text = "K-$formattedNumber"; 
      }
    } catch (e) {
      // Fallback jika gagal/offline/data kosong
      if (mounted) codeCtrl.text = "K-001";
    } finally {
      if (mounted) setState(() => generatingCode = false);
    }
  }

  // Helper Dekorasi Input (Tetap sama seperti kode asli)
  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: Colors.grey.shade700,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Container(
        width: 56,
        alignment: Alignment.center,
        child: Icon(icon, color: _primaryColor),
      ),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      floatingLabelBehavior: FloatingLabelBehavior.auto, // Agar label naik otomatis
    );
  }

  Future<void> submit() async {
    if (loading || generatingCode) return;
    
    FocusScope.of(context).unfocus(); // Hide keyboard
    
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    setState(() => loading = true);

    final code = codeCtrl.text.trim().toUpperCase();
    final name = nameCtrl.text.trim();
    // ✅ UPDATE: Ambil nilai dari variabel dropdown
    final type = selectedType ?? "";
    final unit = selectedUnit ?? "";

    try {
      final success = await ApiService.createWood(
        code: code,
        name: name,
        type: type,
        unit: unit,
      );

      if (!mounted) return;

      setState(() => loading = false);

      if (success) {
        _showSuccessDialog();
      } else {
        _showErrorSnackbar("Gagal menambah kayu");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _showErrorSnackbar("Terjadi kesalahan: $e");
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _lightGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 50,
                  color: _primaryColor,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Berhasil!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: _darkGreen,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Data kayu berhasil ditambahkan",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context, true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Kembali ke Daftar",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red.shade600,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    codeCtrl.dispose();
    nameCtrl.dispose();
    // typeCtrl & unitCtrl sudah dihapus karena pakai dropdown
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundGreen,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            children: [
              // Header dengan gradient (Tetap sama)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_primaryColor, _accentColor],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.forest_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Tambah Kayu Baru",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Isi formulir untuk menambah data kayu",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.9),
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

              // Formulir
              Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _lightGreen,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.info_outline_rounded,
                                    color: _primaryColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  "Detail Kayu",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: _darkGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // ✅ Field Kode (Otomatis & ReadOnly)
                            Text(
                              "Kode Kayu (Otomatis)",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: _darkGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: codeCtrl,
                              readOnly: true, // Tidak bisa diedit manual
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              decoration: _buildInputDecoration(
                                generatingCode ? "Sedang generate..." : "Kode",
                                Icons.qr_code_scanner_rounded,
                              ).copyWith(
                                suffixIcon: generatingCode 
                                ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2)) 
                                : null
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Field Nama (Tetap Sama)
                            Text(
                              "Nama Kayu",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: _darkGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: nameCtrl,
                              textInputAction: TextInputAction.next,
                              style: const TextStyle(fontSize: 16),
                              decoration: _buildInputDecoration(
                                "Contoh: Kayu Jati",
                                Icons.inventory_2_rounded,
                              ),
                              validator: (v) =>
                                  (v ?? "").trim().isEmpty ? "Nama wajib diisi" : null,
                            ),
                            const SizedBox(height: 20),

                            // ✅ Field Jenis (Diubah jadi Dropdown)
                            Text(
                              "Jenis Kayu",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: _darkGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: selectedType,
                              style: const TextStyle(fontSize: 16, color: Colors.black),
                              decoration: _buildInputDecoration(
                                "Pilih Jenis",
                                Icons.category_rounded,
                              ),
                              items: typeOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (val) => setState(() => selectedType = val),
                              validator: (val) => val == null ? "Wajib dipilih" : null,
                            ),
                            const SizedBox(height: 20),

                            // ✅ Field Unit (Diubah jadi Dropdown)
                            Text(
                              "Satuan",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: _darkGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: selectedUnit,
                              style: const TextStyle(fontSize: 16, color: Colors.black),
                              decoration: _buildInputDecoration(
                                "Pilih Satuan",
                                Icons.straighten_rounded,
                              ),
                              items: unitOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (val) => setState(() => selectedUnit = val),
                              validator: (val) => val == null ? "Wajib dipilih" : null,
                            ),

                            const SizedBox(height: 40),

                            // Tombol Simpan (Tetap Sama)
                            loading
                                ? Container(
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: _primaryColor,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    ),
                                  )
                                : Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: submit,
                                      borderRadius: BorderRadius.circular(16),
                                      child: Container(
                                        height: 56,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [_primaryColor, _accentColor],
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                          ),
                                          borderRadius: BorderRadius.circular(16),
                                          boxShadow: [
                                            BoxShadow(
                                              color: _primaryColor.withOpacity(0.3),
                                              blurRadius: 15,
                                              offset: const Offset(0, 5),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.save_rounded,
                                              color: Colors.white,
                                              size: 22,
                                            ),
                                            const SizedBox(width: 12),
                                            const Text(
                                              "SIMPAN DATA",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                            const SizedBox(height: 16),

                            // Tombol Batal (Tetap Sama)
                            OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.grey.shade700,
                                side: BorderSide(color: Colors.grey.shade300),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                minimumSize: const Size(double.infinity, 56),
                              ),
                              child: const Text(
                                "BATAL",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Tips Section (Tetap Sama)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _lightGreen,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _primaryColor.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lightbulb_rounded,
                        color: _primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Tips",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _darkGreen,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Pastikan data yang dimasukkan akurat dan sesuai dengan spesifikasi kayu",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}