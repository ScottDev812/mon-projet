import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'inscription_page.dart';
import 'enregistrer_vente_page.dart';
import 'gestion_client_page.dart';
import 'scan_qr_page.dart';
import 'qr_code_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print("✅ Firebase bien initialisé !");

  // --- Vérifie si l’utilisateur est déjà connecté ---
  final prefs = await SharedPreferences.getInstance();
  final role = prefs.getString('role'); // "client" ou "boutiquier"

  Widget pageDepart;

  if (role == 'client') {
    pageDepart = const TableauClient();
  } else if (role == 'boutiquier') {
    pageDepart = const TableauBoutiquier();
  } else {
    pageDepart = const AccueilPage();
  }

  runApp(TochApp(pageDepart: pageDepart));
}

// --- APPLICATION PRINCIPALE ---
class TochApp extends StatelessWidget {
  final Widget pageDepart;
  const TochApp({super.key, required this.pageDepart});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: pageDepart,
    );
  }
}

// --- PAGE D’ACCUEIL ---
class AccueilPage extends StatelessWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bienvenue sur Toch'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Bonjour 👋\nBienvenue sur ton application Toch !',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChoixRolePage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text('Continuer'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- PAGE DE CHOIX DE RÔLE ---
class ChoixRolePage extends StatelessWidget {
  const ChoixRolePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choisissez votre rôle'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Vous êtes un client ou un boutiquier ?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 50),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const InscriptionPage(isBoutiquier: false),
                  ),
                );
              },
              icon: const Icon(Icons.person_outline),
              label: const Text('Je suis un client'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const InscriptionPage(isBoutiquier: true),
                  ),
                );
              },
              icon: const Icon(Icons.storefront),
              label: const Text('Je suis un boutiquier'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- TABLEAU CLIENT ---
class TableauClient extends StatelessWidget {
  const TableauClient({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord - Client'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const AccueilPage()),
                (route) => false,
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              children: [
                _carteAction(Icons.shopping_cart, 'Passer une commande', Colors.blue),
                _carteAction(Icons.history, 'Historique des achats', Colors.orange),
                _carteAction(Icons.wallet, 'Voir mes dettes', Colors.red),
                _carteAction(Icons.help, 'Aide et support', Colors.purple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _carteAction(IconData icone, String texte, Color couleur) {
    return Card(
      color: couleur,
      child: InkWell(
        onTap: () {},
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, color: Colors.white, size: 40),
              const SizedBox(height: 10),
              Text(
                texte,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- TABLEAU BOUTIQUIER ---
class TableauBoutiquier extends StatelessWidget {
  const TableauBoutiquier({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord - Boutiquier'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const AccueilPage()),
                (route) => false,
              );
            },
          )
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        children: [
          _carteAction(Icons.sell, 'Enregistrer une vente', Colors.green, context),
          _carteAction(Icons.people, 'Gestion des clients', Colors.red, context),
          _carteAction(Icons.analytics, 'Voir bénéfices', Colors.blue, context),
          _carteAction(Icons.settings, 'Paramètres', Colors.purple, context),
        ],
      ),
    );
  }

  Widget _carteAction(IconData icone, String titre, Color couleur, BuildContext context) {
    return Card(
      color: couleur,
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Action : $titre')),
          );
        },
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, color: Colors.white, size: 40),
              const SizedBox(height: 10),
              Text(
                titre,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}