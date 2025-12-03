import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toch2/main.dart';

class TableauClient extends StatelessWidget {
  const TableauClient({super.key});

  Future<void> _deconnexion(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AccueilPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tableau de bord client"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            onPressed: () => _deconnexion(context),
            icon: const Icon(Icons.logout),
            tooltip: "Déconnexion",
          ),
        ],
      ),
      body: const Center(
        child: Text(
          "Bienvenue dans votre tableau de bord client !",
          style: TextStyle(fontSize: 18),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}