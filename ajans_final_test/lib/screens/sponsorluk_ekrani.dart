import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/oyuncu.dart';
import '../models/sponsor.dart';
import '../utils/formatters.dart';
import 'sponsorluk_pazarlik_ekrani.dart'; // Yeni pazarlık ekranını import ediyoruz

class SponsorlukMerkeziEkrani extends StatefulWidget {
  final Oyun oyun;
  const SponsorlukMerkeziEkrani({Key? key, required this.oyun}) : super(key: key);

  @override
  _SponsorlukMerkeziEkraniState createState() => _SponsorlukMerkeziEkraniState();
}

class _SponsorlukMerkeziEkraniState extends State<SponsorlukMerkeziEkrani> {
  late List<SponsorlukAnlasmasi> bekleyenTeklifler;

  @override
  void initState() {
    super.initState();
    bekleyenTeklifler = List.from(widget.oyun.bekleyenSponsorlukTeklifleri);
  }

  // Bu iki metod artık kullanılmayacak, çünkü pazarlık ekranına taşıdık.
  // void _teklifiKabulEt(...) {}
  // void _teklifiReddet(...) {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sponsorluk Merkezi"),
      ),
      body: bekleyenTeklifler.isEmpty
          ? const Center( // Boş ekran kodu doğru ve hatasız
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("Gelen sponsorluk teklifi bulunmuyor.", style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: bekleyenTeklifler.length,
              itemBuilder: (context, index) {
                final teklif = bekleyenTeklifler[index];
                final oyuncu = widget.oyun.teklifOyuncuEslesmesi[teklif];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SponsorlukPazarlikEkrani(
                            oyun: widget.oyun,
                            teklif: teklif,
                            oyuncu: oyuncu!, // oyuncu'nun null olmayacağını varsayıyoruz
                          ),
                        ),
                      ).then((_) {
                        // Pazarlık ekranından geri dönüldüğünde listeyi yenile
                        // Bu, bir teklif kabul edildiğinde veya reddedildiğinde listenin güncel kalmasını sağlar.
                        setState(() {
                           bekleyenTeklifler = List.from(widget.oyun.bekleyenSponsorlukTeklifleri);
                        });
                      });
                    },
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo.shade50,
                      child: Icon(Icons.handshake, color: Colors.indigo.shade400),
                    ),
                    // DÜZELTİLMİŞ BÖLÜM: Yorum satırları kaldırıldı ve orijinal kod eklendi.
                    title: Text(
                      "${teklif.markaAdi} ➡️ ${oyuncu?.isim ?? 'Bilinmeyen Oyuncu'}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Yıllık Değer: ${formatCurrency(teklif.yillikUcret.round())}"),
                          Text("Süre: ${teklif.sure} Yıl  •  Komisyon: %${teklif.ajansKomisyonu.toStringAsFixed(1)}"),
                        ],
                      ),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  ),
                );
              },
            ),
    );
  }
}