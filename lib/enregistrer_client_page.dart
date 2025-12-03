import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EnregistrerClientPage extends StatefulWidget {
  const EnregistrerClientPage({super.key});

  @override
  State<EnregistrerClientPage> createState() => _EnregistrerClientPageState();
}

class _EnregistrerClientPageState extends State<EnregistrerClientPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nomController = TextEditingController();
  final TextEditingController telephoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController detteController = TextEditingController();

  final CollectionReference clientsRef =
      FirebaseFirestore.instance.collection('clients');

  Future<void> _enregistrerClient() async {
    if (_formKey.currentState!.validate()) {
      await clientsRef.add({
        'nom': nomController.text.trim(),
        'telephone': telephoneController.text.trim(),
        'email': emailController.text.trim(),
        'dette': double.tryParse(detteController.text) ?? 0,
        'date': FieldValue.serverTimestamp(),
      });

      // Effacer les champs
      nomController.clear();
      telephoneController.clear();
      emailController.clear();
      detteController.clear();

      // Alerte de confirmation
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Client enregistré avec succès !"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Revenir automatiquement à la page précédente
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un Client"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nomController,
                decoration: const InputDecoration(
                  labelText: "Nom du client",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Veuillez entrer le nom" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: telephoneController,
                decoration: const InputDecoration(
                  labelText: "Téléphone",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: detteController,
                decoration: const InputDecoration(
                  labelText: "Dette (en FCFA)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _enregistrerClient,
                icon: const Icon(Icons.save),
                label: const Text("Enregistrer le Client"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}