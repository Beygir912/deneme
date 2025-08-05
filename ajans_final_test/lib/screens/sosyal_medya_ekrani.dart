import 'package:flutter/material.dart';
import '../models/sosyal_medya_yorumu.dart';
import '../oyun.dart';

class SosyalMedyaEkrani extends StatefulWidget {
  final Oyun oyun;
  const SosyalMedyaEkrani({super.key, required this.oyun});

  @override
  State<SosyalMedyaEkrani> createState() => _SosyalMedyaEkraniState();
}

class _SosyalMedyaEkraniState extends State<SosyalMedyaEkrani> {
  Color _getBorderColor(YorumTipi tip) {
    switch (tip) {
      case YorumTipi.Olumlu:
        return Colors.green;
      case YorumTipi.Olumsuz:
        return Colors.red;
      case YorumTipi.Notr:
        return Colors.blueGrey;
      case YorumTipi.Haber:
        return Colors.blue;
      default:
        return Colors.grey.shade300;
    }
  }

  IconData _getIcon(YorumTipi tip) {
     switch (tip) {
      case YorumTipi.Olumlu:
        return Icons.thumb_up_alt_rounded;
      case YorumTipi.Olumsuz:
        return Icons.thumb_down_alt_rounded;
      default:
        return Icons.comment_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final yorumlar = widget.oyun.sosyalMedyaYorumlari;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sosyal Medya Akışı"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Arayüzü yeniden çizmek için setState çağırıyoruz.
              // oyun.dart içindeki _sosyalMedyayiGuncelle her hafta zaten çalışıyor.
              setState(() {});
            },
          ),
        ],
      ),
      body: yorumlar.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.comment_bank_outlined, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Sosyal medyada henüz bir hareketlilik yok.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: yorumlar.length,
              itemBuilder: (context, index) {
                final yorum = yorumlar[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: _getBorderColor(yorum.tip).withOpacity(0.5), width: 1)
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              backgroundColor: _getBorderColor(yorum.tip),
                              child: Icon(_getIcon(yorum.tip), color: Colors.white, size: 18),
                              radius: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    yorum.yazar,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    yorum.yazarHesap,
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "Sezon ${yorum.sezon}, Hafta ${yorum.hafta}",
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        Text(
                          yorum.metin,
                          style: const TextStyle(fontSize: 15, height: 1.4),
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