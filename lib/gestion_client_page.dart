import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enregistrer_client_page.dart';

class GestionClientsPage extends StatefulWidget {
  const GestionClientsPage({super.key});

  @override
  State<GestionClientsPage> createState() => _GestionClientsPageState();
}

class _GestionClientsPageState extends State<GestionClientsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nomController = TextEditingController();
  final TextEditingController telephoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController detteController = TextEditingController();

  final clientsRef = FirebaseFirestore.instance.collection('clients');

  Future<void> _ajouterClient() async {
    if (_formKey.currentState!.validate()) {
      await clientsRef.add({
        'nom': nomController.text,
        'telephone': telephoneController.text,
        'email': emailController.text,
        'dette': double.tryParse(detteController.text) ?? 0,
        'date': FieldValue.serverTimestamp(),
      });

      // On vide les champs après enregistrement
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

      // Fermer le formulaire
      Navigator.pop(context);
    }
  }

  void _supprimerClient(String id) async {
    await clientsRef.doc(id).delete();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("🗑 Client supprimé avec succès"),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _ouvrirFormulaireAjout() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Ajouter un Client"),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nomController,
                    decoration: const InputDecoration(labelText: "Nom du client"),
                    validator: (value) =>
                        value == null || value.isEmpty ? "Entrez le nom" : null,
                  ),
                  TextFormField(
                    controller: telephoneController,
                    decoration: const InputDecoration(labelText: "Téléphone"),
                  ),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: "Email"),
                  ),
                  TextFormField(
                    controller: detteController,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: "Dette (en FCFA)"),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler"),
            ),
            ElevatedButton(
              onPressed: _ajouterClient,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text("Enregistrer"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des Clients"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: _ouvrirFormulaireAjout,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: clientsRef.orderBy('date', descending: true).snapshots(),
        builder: (context, snapshot) {
          // Chargement
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Erreur
          if (snapshot.hasError) {
            return Center(
              child: Text("Erreur : ${snapshot.error}"),
            );
          }

          // Aucun client
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Aucun client enregistré pour l’instant."),
            );
          }

          final clients = snapshot.data!.docs;

          return ListView.builder(
            itemCount: clients.length,
            itemBuilder: (context, index) {
              final client = clients[index];
              final data = client.data() as Map<String, dynamic>;
              final nom = data['nom'] ?? 'Inconnu';
              final dette = data['dette'] ?? 0;
              final telephone = data['telephone'] ?? '';
              final email = data['email'] ?? 'Non renseigné';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                elevation: 3,
                child: ListTile(
                  leading: const Icon(Icons.person, color: Colors.orange),
                  title: Text(
                    nom,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Text(
                    "Dette : ${dette} FCFA\nTel : $telephone\nEmail : $email",
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _supprimerClient(client.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}