import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/oyuncu.dart';
import '../models/rakip_ajans.dart';
import '../utils/formatters.dart';

class AjansPazarlikEkrani extends StatefulWidget {
  final Oyun oyun;
  final Oyuncu hedefOyuncu;
  final RakipAjans rakipAjans;
  final int? baslangicFiyati;

  const AjansPazarlikEkrani({
    super.key,
    required this.oyun,
    required this.hedefOyuncu,
    required this.rakipAjans,
    this.baslangicFiyati,
  });

  @override
  State<AjansPazarlikEkrani> createState() => _AjansPazarlikEkraniState();
}

class _AjansPazarlikEkraniState extends State<AjansPazarlikEkrani> {
  
  late double _nakitTeklifi;
  double _sonrakiSatisPayi = 0;
  Oyuncu? _takasOyuncusu;

  // YENİ: Toplam teklif değerini hesaplayan getter.
  double get _toplamTeklifDegeri {
    double deger = _nakitTeklifi;
    if (_takasOyuncusu != null) {
      // Takas oyuncusunun değeri, piyasa değerinin %80'i olarak kabul ediliyor.
      deger += _takasOyuncusu!.piyasaDegeri * 0.8;
    }
    return deger;
  }

  @override
  void initState() {
    super.initState();
    _nakitTeklifi = (widget.baslangicFiyati ?? widget.hedefOyuncu.piyasaDegeri) * 0.9;
  }
  
  void _showSnackbar(String message, {bool isError = false}) {
     ScaffoldMessenger.of(context).hideCurrentSnackBar();
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : (message.contains("ANLAŞMA TAMAM") ? Colors.green : Colors.blueGrey),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _takasOyuncusuSec() {
    if (widget.oyun.ajans.oyuncular.isEmpty) {
      _showSnackbar("Takasta kullanabileceğin hiç oyuncun yok!", isError: true);
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Takasta Kullanılacak Oyuncuyu Seç"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: widget.oyun.ajans.oyuncular.length,
            itemBuilder: (context, index) {
              final oyuncu = widget.oyun.ajans.oyuncular[index];
              // Hedef oyuncuyu takasta kullanamayız
              if (oyuncu == widget.hedefOyuncu) return const SizedBox.shrink();
              
              return ListTile(
                title: Text(oyuncu.isim),
                subtitle: Text("Değer: ${formatCurrency(oyuncu.piyasaDegeri)}"),
                onTap: () {
                  setState(() {
                    _takasOyuncusu = oyuncu;
                  });
                  Navigator.of(ctx).pop();
                },
              );
            },
          ),
        ),
        actions: [
          if (_takasOyuncusu != null)
            TextButton(
              child: const Text("Takası Kaldır", style: TextStyle(color: Colors.red)),
              onPressed: () {
                setState(() {
                  _takasOyuncusu = null;
                });
                Navigator.of(ctx).pop();
              },
            ),
          TextButton(
            child: const Text("Vazgeç"),
            onPressed: () => Navigator.of(ctx).pop(),
          )
        ],
      ),
    );
  }

  void _karsiTeklifSun() {
    if (widget.oyun.aksiyonPuani < 1) {
      _showSnackbar("Yetersiz Aksiyon Puanı (AP)!", isError: true);
      return;
    }

    final sonuc = widget.oyun.rakipAjansaTeklifSun(
      hedefOyuncu: widget.hedefOyuncu,
      rakipAjans: widget.rakipAjans,
      nakitTeklifi: _nakitTeklifi.round(),
      sonrakiSatisPayi: _sonrakiSatisPayi,
      takasOyuncusu: _takasOyuncusu,
    );

    _showSnackbar(sonuc['message'], isError: !sonuc['success']);

    if (sonuc['success']) {
      Future.delayed(const Duration(seconds: 2), () {
        if(mounted) {
          Navigator.of(context).pop(); 
        }
      });
    }
    
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.hedefOyuncu.isim} İçin Pazarlık"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Text(widget.rakipAjans.ajansAdi, style: Theme.of(context).textTheme.headlineSmall)),
            const SizedBox(height: 8),
            Center(child: Text("${widget.hedefOyuncu.isim} için teklifimiz:", style: Theme.of(context).textTheme.titleLarge)),
            const Divider(height: 32),

            // YENİ BİLGİ KARTI
            Card(
              color: Colors.indigo.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Hedef Değeri:", style: TextStyle(fontSize: 16)),
                        Text(
                          formatCurrency(widget.hedefOyuncu.piyasaDegeri),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Toplam Teklif Değeri:", style: TextStyle(fontSize: 18, color: Colors.indigo)),
                        Text(
                          formatCurrency(_toplamTeklifDegeri.round()),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text("Nakit Teklifi", style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: _nakitTeklifi,
              min: 0,
              max: widget.hedefOyuncu.piyasaDegeri * 3.0,
              divisions: 60,
              label: formatCurrency(_nakitTeklifi.round()),
              onChanged: (yeniDeger) {
                setState(() {
                  _nakitTeklifi = yeniDeger;
                });
              },
            ),
            Center(child: Text(formatCurrency(_nakitTeklifi.round()), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            const SizedBox(height: 24),
            
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.swap_horiz, color: Colors.blue, size: 40),
              title: const Text("Takas Oyuncusu"),
              subtitle: Text(_takasOyuncusu?.isim ?? "Oyuncu seçilmedi"),
              trailing: ElevatedButton(
                onPressed: _takasOyuncusuSec,
                child: Text(_takasOyuncusu == null ? "Seç" : "Değiştir"),
              ),
            ),
            const SizedBox(height: 24),

            Text("Sonraki Satıştan Pay (%)", style: Theme.of(context).textTheme.titleMedium),
             Slider(
              value: _sonrakiSatisPayi,
              min: 0,
              max: 50,
              divisions: 10,
              label: "${_sonrakiSatisPayi.toInt()}%",
              onChanged: (yeniDeger) {
                setState(() {
                  _sonrakiSatisPayi = yeniDeger;
                });
              },
            ),
            Center(child: Text("${_sonrakiSatisPayi.toInt()}%", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ElevatedButton.icon(
          icon: const Icon(Icons.gavel),
          label: const Text("Teklifi Sun (1 AP)"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(fontSize: 18)
          ),
          onPressed: _karsiTeklifSun,
        ),
      ),
    );
  }
}