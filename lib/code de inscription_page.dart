import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'qr_code_page.dart';

class InscriptionPage extends StatefulWidget {
  const InscriptionPage({super.key});

  @override
  State<InscriptionPage> createState() => _InscriptionPageState();
}

class _InscriptionPageState extends State<InscriptionPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  Position? _position;
  bool _loading = false;

  Future<void> _obtenirPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activez la localisation')),
      );
      return;
    }

    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permission refusée')),
      );
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _position = position;
    });
  }

  Future<void> _enregistrerClient() async {
    if (!_formKey.currentState!.validate()) return;
    if (_position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez d’abord obtenir votre position')),
      );
      return;
    }

    setState(() => _loading = true);

    final docRef = await FirebaseFirestore.instance.collection('utilisateurs').add({
      'nom': _nomController.text.trim(),
      'email': _emailController.text.trim(),
      'telephone': _telephoneController.text.trim(),
      'latitude': _position!.latitude,
      'longitude': _position!.longitude,
      'dateInscription': DateTime.now(),
    });

    setState(() => _loading = false);

    // Redirige vers la page du QR code
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => QRCodePage(userId: docRef.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inscription utilisateur")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nomController,
                    decoration: const InputDecoration(labelText: 'Nom complet'),
                    validator: (v) => v!.isEmpty ? 'Entrez un nom' : null,
                  ),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  TextFormField(
                    controller: _telephoneController,
                    decoration: const InputDecoration(labelText: 'Téléphone'),
                    validator: (v) => v!.isEmpty ? 'Entrez un numéro' : null,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _obtenirPosition,
                    icon: const Icon(Icons.location_on),
                    label: const Text("Obtenir ma position"),
                  ),
                  if (_position != null)
                    Text(
                        "Lat: ${_position!.latitude}, Lon: ${_position!.longitude}",
                        style: const TextStyle(color: Colors.green)),
                  const SizedBox(height: 20),
                  _loading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _enregistrerClient,
                          child: const Text("Enregistrer"),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}