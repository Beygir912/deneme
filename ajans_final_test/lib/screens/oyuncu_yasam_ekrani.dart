// lib/screens/oyuncu_yasam_ekrani.dart (DÜZELTİLMİŞ)
import 'package:flutter/material.dart';
import '../models/oyuncu.dart';
import '../oyun.dart';
import '../models/yasam_tarzi.dart';
import '../utils/formatters.dart';
import '../models/enums.dart';

class OyuncuYasamEkrani extends StatefulWidget {
  final Oyuncu oyuncu;
  final Oyun oyun;
  const OyuncuYasamEkrani({super.key, required this.oyuncu, required this.oyun});

  @override
  _OyuncuYasamEkraniState createState() => _OyuncuYasamEkraniState();
}

class _OyuncuYasamEkraniState extends State<OyuncuYasamEkrani> {

  void _satinAl(LuksEsyaOzellikleri esya) {
    final sonuc = widget.oyun.satinAlLuksEsya(widget.oyuncu, esya);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(sonuc['message']),
        backgroundColor: sonuc['success'] ? Colors.green : Colors.red,
      ),
    );
    if (sonuc['success']) {
      setState(() {});
    }
  }

  IconData _getIconForEsya(LuksEsyaTipi tip) {
    // DÜZELTİLDİ: case'ler lowerCamelCase
    switch (tip) {
      case LuksEsyaTipi.sporAraba:
        return Icons.directions_car;
      case LuksEsyaTipi.markaSaat:
        return Icons.watch;
      case LuksEsyaTipi.ozelVilla:
        return Icons.villa;
      case LuksEsyaTipi.ozelAntrenor:
        return Icons.fitness_center;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tumEsyalar = LuksEsyaOzellikleri.esyalar.values.toList();
    
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.oyuncu.isim} - Yaşam Tarzı"),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.indigo.shade700,
            padding: const EdgeInsets.all(12.0),
            child: Text(
              "Ajans Bütçesi: ${formatCurrency(widget.oyun.ajans.butce)}",
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: tumEsyalar.length,
              itemBuilder: (context, index) {
                final esya = tumEsyalar[index];
                final bool sahipMi = widget.oyuncu.sahipOlunanLuksEsyalar.contains(esya.tip);
                
                // DÜZELTİLDİ: enum'lar lowerCamelCase
                bool ozelEtkili = (esya.tip == LuksEsyaTipi.sporAraba && widget.oyuncu.motivasyon == Motivasyon.gosteris) ||
                                  (esya.tip == LuksEsyaTipi.ozelVilla && widget.oyuncu.motivasyon == Motivasyon.aile);

                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      color: ozelEtkili ? Colors.amber.shade700 : Colors.transparent,
                      width: 2.5,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    leading: Icon(_getIconForEsya(esya.tip), size: 40, color: Colors.indigo.shade300),
                    title: Row(
                      children: [
                        Text(esya.isim, style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (ozelEtkili) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.star, color: Colors.amber.shade700, size: 18),
                        ]
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text("Maliyet: ${formatCurrency(esya.maliyet)}\nEtki: ${esya.etkiAciklamasi}"),
                    ),
                    trailing: ElevatedButton(
                      onPressed: sahipMi ? null : () => _satinAl(esya),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: sahipMi ? Colors.grey : Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(sahipMi ? "Alındı" : "Hediye Et"),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}