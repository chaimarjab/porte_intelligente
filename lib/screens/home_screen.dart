import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Lit le nœud "statut" — c'est là que l'ESP32 écrit
    final ref = FirebaseDatabase.instance.ref('statut');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Surveillance'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout,
                color: Colors.grey),
            tooltip: 'Déconnexion',
            onPressed: () =>
                FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: ref.onValue,
        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Connexion à Firebase...',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off,
                        size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Erreur de connexion',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
            );
          }

          final dynamic raw =
              snapshot.data?.snapshot.value;

          if (raw == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_off,
                        size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('En attente de données...',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500)),
                    SizedBox(height: 8),
                    Text('Vérifie Firebase → statut/',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
            );
          }

          final Map<dynamic, dynamic> v =
          raw as Map<dynamic, dynamic>;

          // Lecture des vraies valeurs de l'ESP32
          // porte: "ouverte" ou "fermee" (string)
          final String porteVal =
          (v['porte'] ?? 'fermee').toString();
          final bool estOuverte = porteVal == 'ouverte';

          // buzzer et etat
          final String etat =
          (v['etat'] ?? 'hors ligne').toString();
          final String buzzer =
          (v['buzzer'] ?? 'inactif').toString();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.stretch,
              children: [
                // Grande carte porte
                _CartePorte(estOuverte: estOuverte),
                const SizedBox(height: 16),

                // Indicateurs secondaires
                Row(children: [
                  Expanded(child: _Mini(
                    label: 'État système',
                    val: etat,
                    c: etat == 'en ligne'
                        ? Colors.green : Colors.grey,
                    ico: Icons.wifi,
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: _Mini(
                    label: 'Buzzer',
                    val: buzzer,
                    c: buzzer == 'actif'
                        ? Colors.red : Colors.green,
                    ico: Icons.volume_up_outlined,
                  )),
                ]),
                const SizedBox(height: 16),

                // Indicateur connexion
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius:
                    BorderRadius.circular(10),
                    border: Border.all(
                        color: Colors.green.shade200),
                  ),
                  child: Row(children: [
                    Icon(Icons.circle,
                        size: 10,
                        color: Colors.green.shade600),
                    const SizedBox(width: 8),
                    const Text(
                        'Connecté — données en temps réel',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.green)),
                  ]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CartePorte extends StatelessWidget {
  final bool estOuverte;
  const _CartePorte({required this.estOuverte});
  @override
  Widget build(BuildContext context) {
    final c = estOuverte ? Colors.orange : Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(
          vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: c.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: c.withOpacity(0.35), width: 1.5),
      ),
      child: Column(children: [
        Icon(
            estOuverte
                ? Icons.door_front_door
                : Icons.lock,
            size: 88, color: c),
        const SizedBox(height: 16),
        Text(
            estOuverte ? 'PORTE OUVERTE' : 'PORTE FERMÉE',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: c,
                letterSpacing: 1)),
        const SizedBox(height: 8),
        Text(
            estOuverte
                ? 'Votre porte est actuellement ouverte'
                : 'Votre porte est correctement fermée',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.grey, fontSize: 13)),
      ]),
    );
  }
}

class _Mini extends StatelessWidget {
  final String label, val;
  final Color c;
  final IconData ico;
  const _Mini({required this.label, required this.val,
    required this.c, required this.ico});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(children: [
        Icon(ico, color: c, size: 28),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(
            fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(
            fontWeight: FontWeight.bold, color: c,
            fontSize: 12)),
      ]),
    );
  }
}