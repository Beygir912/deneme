import 'ajans_pazarlik_ekrani.dart';
import 'package:flutter/material.dart';
import '../models/rakip_ajans.dart';
import '../models/oyuncu.dart';
import '../oyun.dart';
import '../utils/formatters.dart';

class RakipAjansDetayEkrani extends StatefulWidget {
  final RakipAjans rakipAjans;
  final Oyun oyun;

  const RakipAjansDetayEkrani({
    super.key,
    required this.rakipAjans,
    required this.oyun,
  });

  @override
  State<RakipAjansDetayEkrani> createState() => _RakipAjansDetayEkraniState();
}

class _RakipAjansDetayEkraniState extends State<RakipAjansDetayEkrani> {

  void _piyasaYokla(Oyuncu oyuncu) {
    if (widget.oyun.aksiyonPuani < 1) {
       _showSnackbar("Yeterli Aksiyon Puanı (AP) yok!", isError: true);
      return;
    }
    
    final sonuc = widget.oyun.rakipOyuncuDurumunuSor(oyuncu, widget.rakipAjans);
    final String mesaj = sonuc['message'];
    final bool pazarligaAcik = sonuc['pazarligaAcik'] ?? false;
    final int? baslangicFiyati = sonuc['istenen_fiyat'];

    setState(() {});

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(pazarligaAcik ? Icons.check_circle_outline : Icons.highlight_off, color: pazarligaAcik ? Colors.green : Colors.red),
            const SizedBox(width: 10),
            const Text("Piyasa Raporu"),
          ],
        ),
        content: Text(mesaj),
        actions: [
          if (pazarligaAcik)
            ElevatedButton(
              child: const Text("Pazarlık Masasına Otur"),
              onPressed: () {
                Navigator.of(ctx).pop(); 
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AjansPazarlikEkrani(
                      oyun: widget.oyun,
                      hedefOyuncu: oyuncu,
                      rakipAjans: widget.rakipAjans,
                      baslangicFiyati: baslangicFiyati,
                    ),
                  ),
                );
              },
            ),
          TextButton(
            child: const Text("Kapat"),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }
  
  void _showSnackbar(String message, {bool isError = false}) {
     ScaffoldMessenger.of(context).hideCurrentSnackBar();
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.blueGrey,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final iliski = widget.oyun.ajans.rakipAjansIliskileri[widget.rakipAjans.ajansAdi] ?? 0;
    // ----- GÜNCELLENDİ: Transfer Dönemi Kontrolü için değişken -----
    final bool transferDonemiAktif = widget.oyun.transferDonemiAktifMi;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.rakipAjans.ajansAdi),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Text(widget.rakipAjans.ajansAdi, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Chip(avatar: const Icon(Icons.star), label: Text("Saygınlık: ${widget.rakipAjans.sayginlik}")),
                          Chip(avatar: const Icon(Icons.handshake), label: Text("İlişki: $iliski")),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
            
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Temsil Ettiği Oyuncular (${widget.rakipAjans.oyuncular.length})",
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),

            // ----- GÜNCELLENDİ: Transfer Dönemi Uyarı Barı -----
            if (!transferDonemiAktif)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Text(
                  "Transfer dönemi kapalı olduğu için oyuncularla pazarlık başlatılamaz.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade600),
                ),
              ),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.rakipAjans.oyuncular.length,
              itemBuilder: (context, index) {
                final oyuncu = widget.rakipAjans.oyuncular[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(oyuncu.isim),
                    subtitle: Text("${oyuncu.mevki} | ${oyuncu.yas} Yaşında | Değer: ${formatCurrency(oyuncu.piyasaDegeri)}"),
                    
                    // ----- GÜNCELLENDİ: Transfer Dönemi Kontrolü -----
                    trailing: Tooltip(
                      message: transferDonemiAktif ? "Durumunu Sor (1 AP)" : "Transfer dönemi kapalı",
                      child: IconButton(
                        icon: const Icon(Icons.help_outline),
                        color: transferDonemiAktif ? Colors.blue : Colors.grey,
                        onPressed: transferDonemiAktif ? () => _piyasaYokla(oyuncu) : null, // Butonu pasif yap
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}