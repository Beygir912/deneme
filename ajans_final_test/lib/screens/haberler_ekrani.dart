// lib/screens/haberler_ekrani.dart (DÜZELTİLMİŞ)
import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/haber.dart';
import '../models/enums.dart';

class HaberlerEkrani extends StatelessWidget {
  final Oyun oyun;

  const HaberlerEkrani({super.key, required this.oyun});

  Map<String, dynamic> _getHaberStili(HaberTipi tip) {
    // DÜZELTİLDİ: Tüm case'ler lowerCamelCase yapıldı.
    switch (tip) {
      case HaberTipi.buyukTransfer:
        return {'icon': Icons.gavel_rounded, 'color': Colors.amber.shade700};
      case HaberTipi.normalTransfer:
        return {'icon': Icons.swap_horiz, 'color': Colors.blue.shade700};
      case HaberTipi.surprizSonuc:
        return {'icon': Icons.whatshot, 'color': Colors.orange.shade700};
      case HaberTipi.sakatlik:
        return {'icon': Icons.local_hospital, 'color': Colors.red.shade700};
      case HaberTipi.odul:
        return {'icon': Icons.emoji_events, 'color': Colors.yellow.shade800};
      case HaberTipi.dunyaGundemi:
        return {'icon': Icons.public, 'color': Colors.green.shade800};
      default:
        return {'icon': Icons.article, 'color': Colors.grey.shade700};
    }
  }

  @override
  Widget build(BuildContext context) {
    final siraliHaberler = oyun.tumHaberler;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medya Merkezi'),
        backgroundColor: Colors.blueGrey.shade800,
      ),
      body: siraliHaberler.isEmpty
          ? const Center(
              child: Text(
                'Futbol dünyasında henüz önemli bir gelişme olmadı.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: siraliHaberler.length,
              itemBuilder: (context, index) {
                final haber = siraliHaberler[index];
                final stil = _getHaberStili(haber.tip);

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 6.0),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: stil['color'], width: 2.0),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(stil['icon'], color: stil['color']),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                haber.baslik,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: stil['color'],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        Text(
                          haber.detay,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Text(
                            "Sezon ${haber.sezon}, Hafta ${haber.hafta}",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}