import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../../models/wood_model.dart';
import '../../models/wood_transaction_model.dart';
import '../../transaction/wood_receipt_page.dart';

class WoodDetailPage extends StatefulWidget {
  final Wood wood;
  const WoodDetailPage({super.key, required this.wood});

  @override
  State<WoodDetailPage> createState() => _WoodDetailPageState();
}

class _WoodDetailPageState extends State<WoodDetailPage> {
  late Future<List<WoodTransaction>> future;

  @override
  void initState() {
    super.initState();
    future = ApiService.getWoodTransactions(code: widget.wood.code);
  }

  Color _typeColor(String type) {
    switch (type) {
      case "IN":
        return Colors.green;
      case "OUT":
        return Colors.blue;
      case "DAMAGE":
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case "IN":
        return Icons.add;
      case "OUT":
        return Icons.remove;
      case "DAMAGE":
        return Icons.warning;
      default:
        return Icons.receipt_long;
    }
  }

  String _formatDate(DateTime dt) {
    // tanpa package intl
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return "$y-$m-$d $hh:$mm";
    }

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 6),
                Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.wood;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Detail Kayu"),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            future = ApiService.getWoodTransactions(code: w.code);
          });
        },
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // ===== HEADER INFO =====
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(w.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text("Kode: ${w.code} • Type: ${w.type} • Unit: ${w.unit}",
                        style: TextStyle(color: Colors.grey.shade700)),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        _statCard("Stok Baik", "${w.stock}", Colors.green, Icons.inventory_2),
                        const SizedBox(width: 10),
                        _statCard("Stok Rusak", "${w.damagedStock}", Colors.orange, Icons.warning_amber),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        _statCard("Masuk", "${w.totalIn}", Colors.teal, Icons.add_circle_outline),
                        const SizedBox(width: 10),
                        _statCard("Keluar", "${w.totalOut}", Colors.blue, Icons.remove_circle_outline),
                        const SizedBox(width: 10),
                        _statCard("Rusak", "${w.totalDamage}", Colors.orange, Icons.report_gmailerrorred),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ===== HISTORY =====
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text("Riwayat Transaksi", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),

            FutureBuilder<List<WoodTransaction>>(
              future: future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final list = snap.data ?? [];
                if (list.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text("Belum ada transaksi untuk kayu ini")),
                  );
                }

                return Column(
                  children: list.map((t) {
                    final c = _typeColor(t.type);
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: c.withOpacity(0.12),
                          child: Icon(_typeIcon(t.type), color: c),
                        ),
                        title: Text("${t.type} • Qty: ${t.qty} ${t.woodUnit}"),
                        subtitle: Text(
                          "${_formatDate(t.createdAt)}\nKode: ${t.transactionCode}",
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WoodReceiptPage(code: t.transactionCode),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
