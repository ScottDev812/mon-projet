import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QRCodePage extends StatelessWidget {
  final String userId;
  const QRCodePage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Votre QR Code")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            QrImageView(
              data: userId,
              size: 250,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 20),
            Text(
              "Scannez ce code chez votre boutiquier",
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}