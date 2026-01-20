import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../../models/wood_model.dart';

class WoodFormPage extends StatefulWidget {
  final Wood? wood; // Jika null = Create (tapi kita pakai khusus edit di sini)

  const WoodFormPage({super.key, this.wood});

  @override
  State<WoodFormPage> createState() => _WoodFormPageState();
}

class _WoodFormPageState extends State<WoodFormPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Controller hanya untuk Kode dan Nama
  late TextEditingController codeCtrl;
  late TextEditingController nameCtrl;
  
  // ✅ Variabel Dropdown untuk Edit
  String? selectedType;
  String? selectedUnit;
  
  bool loading = false;

  // ✅ Data Pilihan Dropdown (Sama dengan Create Page)
  final List<String> typeOptions = ["Kayu Solid", "Kayu Olahan"];
  final List<String> unitOptions = ["Batang", "Meter", "Kilogram", "Lembar", "Kubik", "Ikat", "Pcs"];

  // Warna tema hijau
  final Color _primaryColor = const Color(0xFF2E7D32);
  final Color _accentColor = const Color(0xFF4CAF50);
  final Color _lightGreen = const Color(0xFFE8F5E9);
  final Color _darkGreen = const Color(0xFF1B5E20);
  final Color _backgroundGreen = const Color(0xFFF1F8E9);

  @override
  void initState() {
    super.initState();
    // Inisialisasi data awal
    final w = widget.wood;
    codeCtrl = TextEditingController(text: w?.code ?? "");
    nameCtrl = TextEditingController(text: w?.name ?? "");
    
    if (w != null) {
      // Cek apakah data lama ada di list opsi, jika ada pasang sebagai selected
      if (typeOptions.contains(w.type)) {
        selectedType = w.type;
      }
      if (unitOptions.contains(w.unit)) {
        selectedUnit = w.unit;
      }
    }
  }

  @override
  void dispose() {
    codeCtrl.dispose();
    nameCtrl.dispose();
    super.dispose();
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500),
      prefixIcon: Container(
        width: 56, alignment: Alignment.center,
        child: Icon(icon, color: _primaryColor),
      ),
      filled: true, fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: _primaryColor, width: 2)),
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
    );
  }

  Future<void> submit() async {
    if (loading) return;
    FocusScope.of(context).unfocus();
    
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final code = codeCtrl.text.trim().toUpperCase();
    final name = nameCtrl.text.trim();
    // ✅ Ambil dari dropdown
    final type = selectedType ?? "";
    final unit = selectedUnit ?? "";

    try {
      bool success = false;

      // Logika Update (Karena ini form edit)
      if (widget.wood != null) {
        success = await ApiService.updateWood(
          id: widget.wood!.id,
          code: code,
          name: name,
          type: type,
          unit: unit,
        );
      } else {
        // Fallback jika dipakai create (seharusnya pakai wood_create_page)
        success = await ApiService.createWood(
          code: code, name: name, type: type, unit: unit,
        );
      }

      if (!mounted) return;
      setState(() => loading = false);

      if (success) {
        _showSuccessDialog();
      } else {
        _showErrorSnackbar("Gagal menyimpan data kayu");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _showErrorSnackbar("Terjadi kesalahan: $e");
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context, barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_rounded, size: 80, color: _primaryColor),
              const SizedBox(height: 24),
              Text("Update Berhasil!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: _darkGreen)),
              const SizedBox(height: 12),
              const Text("Data kayu berhasil diperbarui", textAlign: TextAlign.center),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: () { Navigator.pop(context); Navigator.pop(context, true); },
                  style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white),
                  child: const Text("Kembali ke Daftar"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundGreen,
      appBar: AppBar(
        title: const Text("Edit Data Kayu", style: TextStyle(fontWeight: FontWeight.bold)), // Judul diubah
        backgroundColor: Colors.white,
        foregroundColor: _darkGreen,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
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
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 8))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // KODE (ReadOnly di Edit)
                      Text("Kode Kayu", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _darkGreen)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: codeCtrl,
                        readOnly: true, // ✅ Tidak bisa diedit saat update agar konsisten
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                        decoration: _buildInputDecoration("Kode", Icons.qr_code_scanner_rounded),
                      ),
                      const SizedBox(height: 20),

                      // NAMA
                      Text("Nama Kayu", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _darkGreen)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: nameCtrl,
                        decoration: _buildInputDecoration("Nama Kayu", Icons.inventory_2_rounded),
                        validator: (v) => (v ?? "").trim().isEmpty ? "Nama wajib diisi" : null,
                      ),
                      const SizedBox(height: 20),

                      // ✅ JENIS (Dropdown)
                      Text("Jenis Kayu", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _darkGreen)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedType,
                        decoration: _buildInputDecoration("Pilih Jenis", Icons.category_rounded),
                        items: typeOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (val) => setState(() => selectedType = val),
                        validator: (val) => val == null ? "Wajib dipilih" : null,
                      ),
                      const SizedBox(height: 20),

                      // ✅ SATUAN (Dropdown)
                      Text("Satuan", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _darkGreen)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedUnit,
                        decoration: _buildInputDecoration("Pilih Satuan", Icons.straighten_rounded),
                        items: unitOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (val) => setState(() => selectedUnit = val),
                        validator: (val) => val == null ? "Wajib dipilih" : null,
                      ),

                      const SizedBox(height: 40),

                      // TOMBOL SIMPAN
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: loading ? null : submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: loading 
                            ? const CircularProgressIndicator(color: Colors.white) 
                            : const Text("SIMPAN PERUBAHAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}