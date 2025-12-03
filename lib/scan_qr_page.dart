import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScanQRPage extends StatefulWidget {
  const ScanQRPage({super.key});

  @override
  State<ScanQRPage> createState() => _ScanQRPageState();
}

class _ScanQRPageState extends State<ScanQRPage> {
  bool _scanned = false;

  void _onDetect(BarcodeCapture capture) async {
    if (_scanned) return;
    final barcode = capture.barcodes.first.rawValue;
    if (barcode == null) return;

    setState(() => _scanned = true);

    final doc = await FirebaseFirestore.instance
        .collection('utilisateurs')
        .doc(barcode)
        .get();

    if (!doc.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Client introuvable !')),
      );
      return;
    }

    final data = doc.data()!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Client trouvé : ${data['nom']}"),
        content: Text("Tel : ${data['telephone']}"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scanner un client")),
      body: MobileScanner(onDetect: _onDetect),
    );
  }
}