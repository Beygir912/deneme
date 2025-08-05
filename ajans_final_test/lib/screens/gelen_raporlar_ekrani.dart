// lib/screens/gelen_raporlar_ekrani.dart (DÜZELTİLMİŞ)
import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/oyuncu.dart';
import '../models/sozlesme_pazarligi.dart';
import 'pazarlik_ekrani.dart';
import '../utils/formatters.dart'; // formatCurrency için

class GelenRaporlarEkrani extends StatefulWidget {
  final Oyun oyun;

  const GelenRaporlarEkrani({
    super.key,
    required this.oyun,
  });

  @override
  State<GelenRaporlarEkrani> createState() => _GelenRaporlarEkraniState();
}

class _GelenRaporlarEkraniState extends State<GelenRaporlarEkrani> {

  void _pazarlikBaslat(Oyuncu oyuncu, Map<String, dynamic> rapor) {
    final pazarlikOturumu = SozlesmePazarligi(
      oyuncu: oyuncu,
      ajansSayginligi: widget.oyun.ajans.sayginlik,
      bolgeHakimiyeti: widget.oyun.ajans.bolgeHakimiyeti[oyuncu.ulke] ?? 0,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PazarlikEkrani(
          pazarlik: pazarlikOturumu,
          onComplete: (basariliMi, sonPazarlik) {
            if (basariliMi) {
              // DÜZELTİLDİ: Oyuncu modelinde komisyon alanları yok. 
              // Bütçe işlemleri merkezi olarak yönetiliyor.
              
              // İmza bonusu bütçeden düşülür.
              widget.oyun.ajans.butce -= sonPazarlik.teklifImzaBonusu;

              final sonuc = widget.oyun.ajans.oyuncuImzala(oyuncu);

              if (sonuc == null) {
                _showSnackbar("${oyuncu.isim} ile anlaşma sağlandı! Ajansına hoş geldi. İmza Bonusu: -${formatCurrency(sonPazarlik.teklifImzaBonusu)}", isError: false);
              } else {
                _showSnackbar(sonuc, isError: true);
                // Başarısız olursa parayı iade et
                widget.oyun.ajans.butce += sonPazarlik.teklifImzaBonusu;
                return;
              }
            }
            
            setState(() {
              (rapor['oyuncular'] as List<Oyuncu>).remove(oyuncu);
              if ((rapor['oyuncular'] as List<Oyuncu>).isEmpty) {
                widget.oyun.gelenScoutRaporlari.remove(rapor);
              }
            });
          },
        ),
      ),
    );
  }

  void _oyuncuyuReddet(Oyuncu oyuncu, Map<String, dynamic> rapor) {
    setState(() {
      (rapor['oyuncular'] as List<Oyuncu>).remove(oyuncu);
      if ((rapor['oyuncular'] as List<Oyuncu>).isEmpty) {
        widget.oyun.gelenScoutRaporlari.remove(rapor);
      }
      _showSnackbar("${oyuncu.isim} teklifi reddedildi.", isError: true);
    });
  }
  
  void _showSnackbar(String message, {bool isError = false}) {
     if (!mounted) return;
     ScaffoldMessenger.of(context).hideCurrentSnackBar();
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.orange : Colors.green,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final gelenRaporlar = widget.oyun.gelenScoutRaporlari;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Gelen Scout Raporları"),
      ),
      body: gelenRaporlar.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  "Okunacak yeni bir rapor yok. Scout merkezinden yeni görevler vererek potansiyel yetenekleri keşfet!",
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              itemCount: gelenRaporlar.length,
              itemBuilder: (context, index) {
                final rapor = gelenRaporlar[index];
                final scoutAdi = rapor['scoutAdi'] as String;
                final bolge = rapor['bolge'] as String;
                final oyuncular = rapor['oyuncular'] as List<Oyuncu>;

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            "Rapor: $scoutAdi - $bolge Bölgesi",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        const Divider(),
                        ...oyuncular.map((oyuncu) {
                          return ListTile(
                            leading: const Icon(Icons.person_search_outlined, size: 36,),
                            title: Text("${oyuncu.isim} (${oyuncu.yas}) - ${oyuncu.mevki}"),
                            subtitle: Text("Genel Güç: ${oyuncu.genelGuc} | Potansiyel: ${oyuncu.potansiyel}"),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.close, color: Colors.red),
                                  onPressed: () => _oyuncuyuReddet(oyuncu, rapor),
                                  tooltip: "Reddet",
                                ),
                                IconButton(
                                  icon: const Icon(Icons.draw_outlined, color: Colors.green),
                                  onPressed: () => _pazarlikBaslat(oyuncu, rapor),
                                  tooltip: "Sözleşme Pazarlığı Yap",
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}