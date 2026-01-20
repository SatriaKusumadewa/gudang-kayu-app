import 'package:flutter/material.dart';
import '../models/wood_model.dart';
import '../core/transaction_service.dart';

// ✅ Tambahkan 'adjustment' ke Enum
enum TransactionType { inWood, outWood, damage, adjustment }

class WoodTransactionPage extends StatefulWidget {
  final TransactionType type;
  final Wood wood;

  const WoodTransactionPage({super.key, required this.type, required this.wood});

  @override
  State<WoodTransactionPage> createState() => _WoodTransactionPageState();
}

class _WoodTransactionPageState extends State<WoodTransactionPage> {
  final qtyCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool loading = false;

  // Warna UI (Ungu untuk Opname)
  Color get _color {
    switch (widget.type) {
      case TransactionType.inWood: return const Color(0xFF4CAF50);
      case TransactionType.outWood: return const Color(0xFF2196F3);
      case TransactionType.damage: return const Color(0xFFFF9800);
      case TransactionType.adjustment: return const Color(0xFF9C27B0); 
    }
  }

  String get title {
    switch (widget.type) {
      case TransactionType.inWood: return "Kayu Masuk";
      case TransactionType.outWood: return "Kayu Keluar";
      case TransactionType.damage: return "Kayu Rusak";
      case TransactionType.adjustment: return "Stock Opname";
    }
  }

  IconData get _icon {
    switch (widget.type) {
      case TransactionType.inWood: return Icons.add_circle;
      case TransactionType.outWood: return Icons.remove_circle;
      case TransactionType.damage: return Icons.warning;
      case TransactionType.adjustment: return Icons.fact_check;
    }
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    try {
      final qty = int.parse(qtyCtrl.text);
      bool success = false;

      switch (widget.type) {
        case TransactionType.inWood:
          success = await TransactionService.woodIn(code: widget.wood.code, qty: qty);
          break;
        case TransactionType.outWood:
          if (qty > widget.wood.stock) { _err("Stok kurang"); return; }
          success = await TransactionService.woodOut(code: widget.wood.code, qty: qty);
          break;
        case TransactionType.damage:
           if (qty > widget.wood.stock) { _err("Stok kurang"); return; }
          success = await TransactionService.woodDamage(code: widget.wood.code, qty: qty, note: "Rusak");
          break;
        case TransactionType.adjustment:
          // ✅ Panggil Logika Opname
          success = await TransactionService.woodAdjustment(
            code: widget.wood.code, 
            currentStock: widget.wood.stock, 
            actualStock: qty
          );
          break;
      }

      if (!mounted) return;
      setState(() => loading = false);
      
      if (success) {
        Navigator.pop(context, true); 
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil disimpan"), backgroundColor: Colors.green));
      } else {
        _err("Gagal menyimpan");
      }
    } catch (e) {
      _err("Error: $e");
    }
  }

  void _err(String msg) {
    setState(() => loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    String label = widget.type == TransactionType.adjustment ? "Stok Fisik (Nyata)" : "Jumlah";

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(title: Text(title), backgroundColor: _color, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Icon(_icon, size: 80, color: _color),
              const SizedBox(height: 20),
              Text(widget.wood.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text("Stok Sistem: ${widget.wood.stock}", style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 30),
              TextFormField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  labelText: label,
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (v) => (v == null || v.isEmpty) ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: loading 
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: submit, 
                      style: ElevatedButton.styleFrom(backgroundColor: _color),
                      child: const Text("SIMPAN", style: TextStyle(color: Colors.white, fontSize: 18)),
                    ),
              )
            ],
          ),
        ),
      ),
    );
  }
}