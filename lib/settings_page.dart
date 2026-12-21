
import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(
            child: Column(
              children: [
                Icon(
                  Icons.eco,
                  size: 65,
                  color: Colors.green,
                ),
                SizedBox(height: 10),
                Text(
                  'Ecostar Maroc',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('Application de gestion des collectes'),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Compte',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const ListTile(
            leading: Icon(Icons.person),
            title: Text('Type de compte'),
            subtitle: Text('Admin / Utilisateur'),
          ),

          const Divider(),

          const Text(
            'Synchronisation',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const ListTile(
            leading: Icon(Icons.cloud_sync),
            title: Text('Firebase'),
            subtitle: Text('Synchronisation automatique'),
          ),

          const Divider(),

          const Text(
            'Application',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('À propos'),
            subtitle: Text('Ecostar Maroc - Version 1.0.0'),
          ),
        ],
      ),
    );
  }
}

