import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toch2/tableau_client.dart';
import 'package:toch2/tableau_boutiquier.dart';

class InscriptionPage extends StatefulWidget {
  final bool isBoutiquier;
  const InscriptionPage({super.key, required this.isBoutiquier});

  @override
  State<InscriptionPage> createState() => _InscriptionPageState();
}

class _InscriptionPageState extends State<InscriptionPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _telController = TextEditingController();
  final _domicileController = TextEditingController();

  bool _isSaving = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _detecterAdresseAutomatique();
  }

  // ✅ Détection automatique de l’adresse via GPS
  Future<void> _detecterAdresseAutomatique() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        String adresse =
            "${place.locality ?? ''}, ${place.street ?? ''}, ${place.subLocality ?? ''}";
        setState(() {
          _domicileController.text = adresse;
        });
      }
    } catch (e) {
      debugPrint("Erreur GPS : $e");
    }
  }

  // ✅ Enregistrement Firestore + SharedPreferences
  Future<void> _enregistrerUtilisateur() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final tel = _telController.text.trim();

      // 1️⃣ Vérifie si le numéro a déjà 2 comptes
      final existing = await FirebaseFirestore.instance
          .collection("utilisateurs")
          .where("telephone", isEqualTo: tel)
          .get();

      if (existing.docs.length >= 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Ce numéro a déjà 2 comptes.")),
        );
        setState(() => _isSaving = false);
        return;
      }

      // 2️⃣ Données à enregistrer
      final data = {
        "nom": _nomController.text.trim(),
        "telephone": tel,
        "domicile": _domicileController.text.trim(),
        "type": widget.isBoutiquier ? "boutiquier" : "client",
        "dateInscription": Timestamp.now(),
      };

      // 3️⃣ Enregistrement Firestore
      DocumentReference doc =
          await FirebaseFirestore.instance.collection("utilisateurs").add(data);
      _userId = doc.id;

      // 4️⃣ Sauvegarde locale
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("userId", _userId!);
      await prefs.setString(
          "role", widget.isBoutiquier ? "boutiquier" : "client");
      await prefs.setString("userTel", tel);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Inscription réussie !")),
      );

      await Future.delayed(const Duration(seconds: 1));

      // 5️⃣ Redirection selon le rôle
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              widget.isBoutiquier ? const TableauBoutiquier() : const TableauClient(),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isBoutiquier
            ? "Inscription Boutiquier"
            : "Inscription Client"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nomController,
                    decoration: const InputDecoration(labelText: "Nom complet"),
                    validator: (v) =>
                        v!.isEmpty ? "Veuillez entrer le nom" : null,
                  ),
                  TextFormField(
                    controller: _telController,
                    decoration: const InputDecoration(
                        labelText: "Téléphone WhatsApp (+237...)"),
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                        v!.isEmpty ? "Numéro obligatoire" : null,
                  ),
                  TextFormField(
                    controller: _domicileController,
                    decoration: const InputDecoration(
                        labelText: "Adresse (auto ou manuelle)"),
                    validator: (v) =>
                        v!.isEmpty ? "Adresse obligatoire" : null,
                  ),
                  const SizedBox(height: 20),
                  _isSaving
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                          onPressed: _enregistrerUtilisateur,
                          icon: const Icon(Icons.check),
                          label: const Text("S'inscrire"),
                        ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_userId != null) ...[
              const Divider(),
              const Text("Votre QR Code", style: TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
              QrImageView(
                data: _userId!,
                version: QrVersions.auto,
                size: 200.0,
              ),
            ],
          ],
        ),
      ),
    );
  }
}