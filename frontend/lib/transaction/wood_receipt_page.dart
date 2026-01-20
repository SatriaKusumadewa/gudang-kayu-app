import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
// import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../core/api_service.dart';
import '../models/wood_transaction_model.dart';

class WoodReceiptPage extends StatefulWidget {
  final String code; // transactionCode
  const WoodReceiptPage({super.key, required this.code});

  @override
  State<WoodReceiptPage> createState() => _WoodReceiptPageState();
}

class _WoodReceiptPageState extends State<WoodReceiptPage> {
  final GlobalKey _receiptKey = GlobalKey();
  bool exporting = false;
  bool loading = true;
  WoodReceipt? _receiptData;
  
  // Tema Warna Hijau
  final Color _primaryColor = const Color(0xFF2E7D32);
  final Color _accentColor = const Color(0xFF4CAF50);
  final Color _lightGreen = const Color(0xFFE8F5E9);
  final Color _darkGreen = const Color(0xFF1B5E20);
  final Color _infoBlue = const Color(0xFF2196F3);
  final Color _warningOrange = const Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    _loadReceipt();
  }

  void _loadReceipt() async {
    try {
      final receipt = await ApiService.getWoodReceipt(widget.code);
      if (mounted) {
        setState(() {
          _receiptData = receipt;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        _showSnackBar("Gagal memuat data: $e", Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case "IN": return _accentColor;
      case "OUT": return _infoBlue;
      case "DAMAGE": return _warningOrange;
      default: return Colors.grey;
    }
  }

  String _typeLabel(String type) {
    switch (type) {
      case "IN": return "MASUK";
      case "OUT": return "KELUAR";
      case "DAMAGE": return "RUSAK";
      default: return type;
    }
  }

  // --- LOGIC EKSPOR ---

  Future<Uint8List> _capturePngBytes() async {
    final boundary = _receiptKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<bool> _ensureGalleryPermission() async {
    if (Platform.isIOS) {
      final status = await Permission.photosAddOnly.request();
      return status.isGranted || status.isLimited;
    }
    final photos = await Permission.photos.request();
    if (photos.isGranted) return true;
    final storage = await Permission.storage.request();
    return storage.isGranted;
  }

  Future<File> _writeTempPng(Uint8List pngBytes) async {
    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/kwitansi-${widget.code}.png");
    await file.writeAsBytes(pngBytes, flush: true);
    return file;
  }

  Future<bool> _saveToGallery({bool openAfter = false}) async {
    try {
      setState(() => exporting = true);
      final ok = await _ensureGalleryPermission();
      if (!ok) {
        _showSnackBar("Izin akses galeri diperlukan", Colors.orange);
        return false;
      }

      final pngBytes = await _capturePngBytes();
      // final result = await .saveImage(pngBytes, quality: 100, name: "Kwitansi-${widget.code}");

      // if (result["isSuccess"] == true || result["success"] == true) {
      //   _showSnackBar("Kwitansi berhasil disimpan ke galeri", _primaryColor);
      //   if (openAfter) {
      //     final tempFile = await _writeTempPng(pngBytes);
      //     await OpenFilex.open(tempFile.path);
      //   }
      //   return true;
      // }
      return false;
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  Future<void> _sharePng() async {
    try {
      setState(() => exporting = true);
      final pngBytes = await _capturePngBytes();
      final file = await _writeTempPng(pngBytes);
      await Share.shareXFiles([XFile(file.path)], text: "Kwitansi Transaksi ${widget.code}");
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  // --- UI COMPONENTS ---

  Widget _buildReceiptCard() {
    final r = _receiptData!;
    return RepaintBoundary(
      key: _receiptKey,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.polymer, color: _primaryColor, size: 40),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.wood, style: TextStyle(fontWeight: FontWeight.w900, color: _darkGreen, fontSize: 18)),
                    Text("Sistem Manajemen Kayu", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _typeColor(r.type).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(_typeLabel(r.type), style: TextStyle(color: _typeColor(r.type), fontWeight: FontWeight.bold, fontSize: 12)),
                )
              ],
            ),
            const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider()),
            
            // Info Barcode-like area
            _infoRow("ID Transaksi", r.transactionCode, isBold: true),
            // _infoRow("Tanggal", r.date, isBold: true),
            _infoRow("Petugas", "Admin"),
            const SizedBox(height: 20),
            
            // Detail Produk
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: _lightGreen, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(r.wood, style: TextStyle(fontWeight: FontWeight.bold, color: _darkGreen, fontSize: 16)),
                      Text("${r.qty} Unit", style: TextStyle(fontWeight: FontWeight.w900, color: _primaryColor, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Align(alignment: Alignment.centerLeft, child: Text("Kode Kayu: ${r.woodCode}", style: TextStyle(color: Colors.grey.shade600, fontSize: 12))),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            // Perubahan Stok
            Row(
              children: [
                _stockBox("Sebelum", r.stockBefore.toString(), Colors.grey),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.arrow_forward, size: 16, color: Colors.grey)),
                _stockBox("Sesudah", r.stockAfter.toString(), _primaryColor),
              ],
            ),

            if (r.note != null && r.note!.isNotEmpty) ...[
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Catatan: ${r.note}", style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade700, fontSize: 13)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _stockBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(border: Border.all(color: color.withOpacity(0.2)), borderRadius: BorderRadius.circular(8)),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Detail Transaksi", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: _darkGreen,
        elevation: 0.5,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : _receiptData == null
              ? const Center(child: Text("Data tidak ditemukan"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildReceiptCard(),
                      const SizedBox(height: 30),
                        ],
                  ),
                ),
    );
  }
}