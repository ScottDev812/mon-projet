import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EnregistrerVentePage extends StatefulWidget {
  const EnregistrerVentePage({super.key});

  @override
  State<EnregistrerVentePage> createState() => _EnregistrerVentePageState();
}

class _EnregistrerVentePageState extends State<EnregistrerVentePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _produitController = TextEditingController();
  final TextEditingController _quantiteController = TextEditingController();
  final TextEditingController _prixUnitaireController = TextEditingController();

  String _unite = 'Unité';
  bool _isLoading = false;

  final List<String> _unites = [
    'Unité',
    'Boîte',
    'Sceau',
    'Litre',
    'Kg',
    'Paquet',
  ];

  Future<void> enregistrerVente() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final produit = _produitController.text.trim();
      final quantite = double.parse(_quantiteController.text.trim());
      final prixUnitaire = double.parse(_prixUnitaireController.text.trim());
      final total = quantite * prixUnitaire;

      await FirebaseFirestore.instance.collection('ventes').add({
        'produit': produit,
        'quantite': quantite,
        'unite': _unite,
        'prixUnitaire': prixUnitaire,
        'total': total,
        'date': DateTime.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Vente enregistrée avec succès !')),
      );

      _produitController.clear();
      _quantiteController.clear();
      _prixUnitaireController.clear();
      setState(() => _unite = 'Unité');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enregistrer une vente'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _produitController,
                decoration: const InputDecoration(
                  labelText: 'Nom du produit',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Entrez le nom du produit' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _quantiteController,
                decoration: const InputDecoration(
                  labelText: 'Quantité',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? 'Entrez la quantité' : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _unite,
                decoration: const InputDecoration(
                  labelText: 'Unité de mesure',
                  border: OutlineInputBorder(),
                ),
                items: _unites.map((unite) {
                  return DropdownMenuItem(value: unite, child: Text(unite));
                }).toList(),
                onChanged: (val) => setState(() => _unite = val!),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _prixUnitaireController,
                decoration: const InputDecoration(
                  labelText: 'Prix unitaire (FCFA)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? 'Entrez le prix unitaire' : null,
              ),
              const SizedBox(height: 25),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: enregistrerVente,
                      icon: const Icon(Icons.check),
                      label: const Text('Enregistrer la vente'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 20),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}