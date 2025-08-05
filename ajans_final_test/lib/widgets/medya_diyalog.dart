import 'package:flutter/material.dart';
import '../models/medya_olayi.dart';
import '../oyun.dart';

class MedyaDiyalog extends StatelessWidget {
  final MedyaOlayi medyaOlayi;
  final Oyun oyun;
  final Function() onStateUpdate; // Ana ekranı yenilemek için callback

  const MedyaDiyalog({
    super.key,
    required this.medyaOlayi,
    required this.oyun,
    required this.onStateUpdate,
  });

  void _cevabiSec(BuildContext context, MedyaCevapSecenegi cevap) {
    if (oyun.aksiyonPuani < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bu toplantıya katılmak için yeterli Aksiyon Puanın yok! (1 AP gerekli)"), backgroundColor: Colors.red),
      );
      return;
    }

    // Aksiyon Puanını düşür
    oyun.aksiyonPuani--;

    // Cevabın sonucunu uygula
    final sonucMesaji = cevap.sonuc(oyun, medyaOlayi.ilgiliOyuncu);

    // Medya olayını bekleyenler listesinden kaldır
    oyun.bekleyenMedyaOlaylari.remove(medyaOlayi);

    // Diyalogu kapat
    Navigator.of(context).pop();

    // Sonuç mesajını göster ve ana ekranı güncelle
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(sonucMesaji), backgroundColor: Colors.blueGrey),
    );
    onStateUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.mic),
          const SizedBox(width: 8),
          Expanded(child: Text(medyaOlayi.baslik)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gazeteci Sorusu:',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              '"${medyaOlayi.soru}"',
              style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 16),
            ),
            const Divider(height: 24),
            Text(
              'Cevap Seçenekleri:',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            // Cevap seçeneklerini buton olarak listele
            ...medyaOlayi.cevaplar.map((cevap) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _cevabiSec(context, cevap),
                    child: Text(cevap.metin, textAlign: TextAlign.center),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            // Toplantıdan kaçmak AP harcamaz ama olayı listeden kaldırır.
            oyun.bekleyenMedyaOlaylari.remove(medyaOlayi);
            Navigator.of(context).pop();
            onStateUpdate();
          },
          child: const Text("Toplantıdan Kaç", style: TextStyle(color: Colors.red)),
        )
      ],
    );
  }
}