import 'package:flutter/material.dart';
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord TOCH'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Bienvenue sur TOCH 👋',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Bouton 1 : Nouvelle vente
            ElevatedButton(
              onPressed: () {},
              child: const Text("Nouvelle vente"),
            ),

            const SizedBox(height: 10),

            // Bouton 2 : Voir les dettes
            ElevatedButton(
              onPressed: () {},
              child: const Text("Voir les dettes"),
            ),

            const SizedBox(height: 10),

            // Bouton 3 : Statistiques
            ElevatedButton(
              onPressed: () {},
              child: const Text("Statistiques journalières"),
            ),
          ],
        ),
      ),
    );
  }
}