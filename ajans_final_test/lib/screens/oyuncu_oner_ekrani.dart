import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/oyuncu.dart';
import '../models/kulup.dart';

class OyuncuOnerEkrani extends StatefulWidget {
  final Oyun oyun;
  final Oyuncu oyuncu;
  const OyuncuOnerEkrani({super.key, required this.oyun, required this.oyuncu});

  @override
  State<OyuncuOnerEkrani> createState() => _OyuncuOnerEkraniState();
}

class _OyuncuOnerEkraniState extends State<OyuncuOnerEkrani> {
  // Bu liste artık hangi kulübe öneri yapıldığını değil,
  // hangi kulüple aktif bir görüşme olduğunu tutacak.
  List<String> _gorusmeYapilanKulupler = [];

  @override
  void initState() {
    super.initState();
    // Ekran açıldığında aktif kulisleri listeye ekle
    _gorusmeYapilanKulupler = widget.oyun.aktifKulisFaaliyetleri
        .where((f) => f.oyuncu == widget.oyuncu)
        .map((f) => f.hedefKulup.isim)
        .toList();
  }

  void _oyuncuyuOner(Kulup kulup) {
    // AP KONTROLÜ
    if (widget.oyun.aksiyonPuani < 1) {
      _showSnackbar("Yeterli Aksiyon Puanı (AP) yok!", true);
      return;
    }
    
    // YENİ MERKEZİ FONKSİYONU ÇAĞIR
    final sonuc = widget.oyun.kulisFaaliyetiBaslat(widget.oyuncu, kulup);

    if (sonuc['success']) {
      // Başarılı ise AP düşür ve ekranı güncelle
      setState(() {
        widget.oyun.aksiyonPuani--;
        _gorusmeYapilanKulupler.add(kulup.isim);
      });
      _showSnackbar(sonuc['message'], false);
    } else {
      // Başarısız ise (zaten görüşülüyor vb.) sadece mesaj göster
      _showSnackbar(sonuc['message'], true);
    }
  }
  
  void _showSnackbar(String message, bool isError) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message), 
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      duration: const Duration(seconds: 4),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final List<Kulup> siraliKulupler = widget.oyun.tumKulupler.values.toList();
    siraliKulupler.sort((a, b) => b.itibar.compareTo(a.itibar));

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.oyuncu.isim} için Kulis Yap"),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: siraliKulupler.length,
        itemBuilder: (context, index) {
          final kulup = siraliKulupler[index];
          final iliskiPuani = widget.oyun.ajans.kulupIliskileri[kulup.isim] ?? 0;
          final bool gorusmeYapiliyor = _gorusmeYapilanKulupler.contains(kulup.isim);

          return Card(
            color: gorusmeYapiliyor ? Colors.grey.shade300 : null,
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: Icon(Icons.shield, color: Colors.blueGrey.shade300),
              title: Text("${kulup.isim} (${kulup.lig})"),
              subtitle: Text("İtibar: ${kulup.itibar} | İlişki: $iliskiPuani"),
              trailing: ElevatedButton(
                onPressed: gorusmeYapiliyor ? null : () => _oyuncuyuOner(kulup),
                child: Text(gorusmeYapiliyor ? "Görüşülüyor" : "Öner (1 AP)"),
              ),
            ),
          );
        },
      ),
    );
  }
}