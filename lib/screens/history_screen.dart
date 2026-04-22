import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des alertes'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<DatabaseEvent>(
        // Lit le nœud "alertes" — la vraie collection
          stream: FirebaseDatabase.instance
              .ref('alertes')
              .onValue,
          builder: (context, snapshot) {

            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                  child: Text('Erreur: ${snapshot.error}',
                      style: const TextStyle(
                          color: Colors.red)));
            }

            final dynamic raw =
                snapshot.data?.snapshot.value;

            if (raw == null) {
              return const Center(
                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_none,
                        size: 64, color: Colors.grey),
                    SizedBox(height: 14),
                    Text('Aucune alerte pour le moment',
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey)),
                  ],
                ),
              );
            }

            // Convertir les données en liste
            final Map<dynamic, dynamic> map =
            raw as Map<dynamic, dynamic>;
            final alertes = map.entries.toList();

            // Trier : porte_ et vibration_ par ID
            // (l'ID contient le timestamp en suffixe)
            alertes.sort((a, b) {
              // Extraire le numéro à la fin de la clé
              final keyA = a.key.toString();
              final keyB = b.key.toString();
              final numA = int.tryParse(
                  keyA.replaceAll(RegExp(r'[^0-9]'), ''))
                  ?? 0;
              final numB = int.tryParse(
                  keyB.replaceAll(RegExp(r'[^0-9]'), ''))
                  ?? 0;
              return numB.compareTo(numA);
            });

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: alertes.length,
              separatorBuilder: (_, __) =>
              const SizedBox(height: 8),
              itemBuilder: (ctx, i) {
                final key = alertes[i].key.toString();
                final val = alertes[i].value;
                return _AlerteCard(
                    alerteKey: key, data: val);
              },
            );
          },
      ),
    );
  }
}

class _AlerteCard extends StatelessWidget {
  final String alerteKey;
  final dynamic data;
  const _AlerteCard(
      {required this.alerteKey, required this.data});

  @override
  Widget build(BuildContext context) {
    // Détecter le type depuis la clé (porte_xxx ou vibration_xxx)
    Color c;
    IconData ico;
    String titre;

    if (alerteKey.startsWith('porte_')) {
      c = Colors.blue;
      ico = Icons.door_front_door_outlined;
      titre = 'Porte ouverte';
    } else if (alerteKey.startsWith('vibration_')) {
      c = Colors.red;
      ico = Icons.vibration;
      titre = 'Vibration détectée';
    } else {
      c = Colors.orange;
      ico = Icons.notifications_outlined;
      titre = 'Alerte';
    }

    // Extraire des infos depuis les données si disponibles
    String details = '';
    String photoUrl = '';
    if (data is Map) {
      final m = data as Map;
      details = (m['message'] ?? m['details'] ?? '').toString();
      photoUrl = (m['photo'] ?? m['photoUrl'] ?? '').toString();
    }

    return Card(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        elevation: 0,
        color: Colors.white,
        child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: c.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child:  Icon(ico, color: c, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
              Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: c.withOpacity(0.12),
                borderRadius:
                BorderRadius.circular(20),
              ),
              child: Text(titre,
                  style: TextStyle(
                      color: c,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
            ),
            const SizedBox(height: 6),
            Text(alerteKey,
                style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey)),
            if (details.isNotEmpty)
              Text(details,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey)),
                  ],
              ),
            ),
            ]),
        ),
    );
  }
}

