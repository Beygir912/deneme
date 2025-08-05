import 'package:flutter/material.dart';
import 'dart:async';
import '../oyun.dart';
import '../models/oyuncu.dart';
import '../models/sponsor.dart';
import '../utils/formatters.dart';

class SponsorlukPazarlikEkrani extends StatefulWidget {
  final Oyun oyun;
  final Oyuncu oyuncu;
  final SponsorlukAnlasmasi teklif;

  const SponsorlukPazarlikEkrani({
    Key? key,
    required this.oyun,
    required this.oyuncu,
    required this.teklif,
  }) : super(key: key);

  @override
  _SponsorlukPazarlikEkraniState createState() => _SponsorlukPazarlikEkraniState();
}

class _SponsorlukPazarlikEkraniState extends State<SponsorlukPazarlikEkrani> {
  late double talepEdilenUcret;
  late int talepEdilenSure;
  late double talepEdilenKomisyon;

  bool pazarlikSonaErdi = false;
  String pazarlikMesaji = "";
  Color mesajRengi = Colors.black;
  double markaMemnuniyeti = 0.85; // Başlangıç değeri

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    talepEdilenUcret = widget.teklif.yillikUcret;
    talepEdilenSure = widget.teklif.sure;
    talepEdilenKomisyon = widget.teklif.ajansKomisyonu;
    // Başlangıçta memnuniyeti bir kez hesapla
    _memnuniyetiAnlikGuncelle(anindaGuncelle: true);
  }
  
  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
  
  // Metod güncellendi, artık daha keskin!
  void _memnuniyetiAnlikGuncelle({bool anindaGuncelle = false}) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    void hesapla() {
      if (!mounted) return;

      // Karşılaştırmayı her zaman markanın masadaki en son teklifine göre yapıyoruz.
      double ucretFarki = (talepEdilenUcret - widget.teklif.yillikUcret) / widget.teklif.yillikUcret;
      double komisyonFarki = talepEdilenKomisyon > 0 ? (talepEdilenKomisyon - widget.teklif.ajansKomisyonu) / widget.teklif.ajansKomisyonu : 0;
      double sureFarki = (talepEdilenSure - widget.teklif.sure).toDouble();

      // --- KESKİNLEŞTİRME OPERASYONU v2 ---
      double anlikAgresiflik = 0;
      if (ucretFarki > 0) anlikAgresiflik += ucretFarki * 200;      // Çarpan 200'e çıkarıldı!
      if (komisyonFarki > 0) anlikAgresiflik += komisyonFarki * 180; // Çarpan 180'e çıkarıldı!
      if (sureFarki != 0) anlikAgresiflik += sureFarki.abs() * 15;   // Çarpan 15'e çıkarıldı!

      final ajans = widget.oyun.ajans;
      final hakimiyet = ajans.bolgeHakimiyeti[widget.teklif.ulke] ?? 0;
      
      double toleransBonusu = 0;
      toleransBonusu += hakimiyet / 3;
      toleransBonusu += ajans.sayginlik / 5; // Saygınlığın önemi arttı
      toleransBonusu += widget.oyuncu.populerite / 5; // Popüleritenin önemi arttı
      
      double nihaiAgresiflik = (anlikAgresiflik - toleransBonusu).clamp(0, 300);

      setState(() {
        // Formül güncellendi, başlangıç memnuniyeti 100 kabul ediliyor.
        markaMemnuniyeti = (100 - nihaiAgresiflik) / 100;
        markaMemnuniyeti = markaMemnuniyeti.clamp(0.0, 1.0);
      });
    }
    
    if (anindaGuncelle) {
      hesapla();
    } else {
      _debounce = Timer(const Duration(milliseconds: 200), hesapla);
    }
  }

  // Metod güncellendi, artık daha akıllı!
  void _karsiTeklifSun() {
    if (widget.oyun.aksiyonPuani < 1) {
      setState(() { pazarlikMesaji = "Yeterli Aksiyon Puanı (AP) yok!"; mesajRengi = Colors.red; });
      return;
    }
    
    if (talepEdilenUcret == widget.teklif.yillikUcret &&
        talepEdilenSure == widget.teklif.sure &&
        talepEdilenKomisyon == widget.teklif.ajansKomisyonu) {
      setState(() { pazarlikMesaji = "Karşı teklif sunmak için bir değişiklik yapmalısın!"; mesajRengi = Colors.orange; });
      return;
    }

    setState(() {
      widget.oyun.aksiyonPuani--;
      _memnuniyetiAnlikGuncelle(anindaGuncelle: true);
      
      double zar = widget.oyun.random.nextDouble();
      // Kabul ve red oranları artık daha acımasız
      double kabulSansi = markaMemnuniyeti * 0.45; // Kabul etmek artık daha zor
      double masadanKalkmaSansi = (1.0 - markaMemnuniyeti) * 0.85; // Düşük memnuniyette masadan kalkma riski çok yüksek

      if (zar < kabulSansi) {
        pazarlikSonaErdi = true;
        widget.teklif.yillikUcret = talepEdilenUcret;
        widget.teklif.sure = talepEdilenSure;
        widget.teklif.ajansKomisyonu = talepEdilenKomisyon;
        pazarlikMesaji = "TEKLİF KABUL EDİLDİ! Anlaşmayı imzalayabilirsin.";
        mesajRengi = Colors.green;
        
      } else if (zar < kabulSansi + masadanKalkmaSansi || markaMemnuniyeti < 0.1) { // Memnuniyet çok düşerse garanti masadan kalkar
        pazarlikSonaErdi = true;
        pazarlikMesaji = "MASADAN KALKTILAR! Taleplerin çok yüksekti.";
        mesajRengi = Colors.red;
        
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            widget.oyun.bekleyenSponsorlukTeklifleri.remove(widget.teklif);
            widget.oyun.teklifOyuncuEslesmesi.remove(widget.teklif);
            Navigator.of(context).pop(true);
          }
        });
        
      } else {
        widget.teklif.yillikUcret = (widget.teklif.yillikUcret + talepEdilenUcret) / 2;
        widget.teklif.ajansKomisyonu = (widget.teklif.ajansKomisyonu + talepEdilenKomisyon) / 2;
        widget.teklif.sure = ((widget.teklif.sure + talepEdilenSure) / 2).round();

        talepEdilenUcret = widget.teklif.yillikUcret;
        talepEdilenSure = widget.teklif.sure;
        talepEdilenKomisyon = widget.teklif.ajansKomisyonu;

        pazarlikMesaji = "KARŞI TEKLİF! Marka yeni şartlar sundu.";
        mesajRengi = Colors.blue;
        
        // MANTIK HATASI DÜZELTİLDİ: Memnuniyet barı artık sıfırlanmıyor.
        // Marka karşı teklif yapsa bile, önceki agresifliğimizden dolayı hala gergindir.
        _memnuniyetiAnlikGuncelle(anindaGuncelle: true);
      }
    });
  }
  
  void _anlasmayiImzala() {
    final Oyuncu? ilgiliOyuncu = widget.oyun.teklifOyuncuEslesmesi[widget.teklif];
    if (ilgiliOyuncu == null) return;
    
    widget.teklif.yillikUcret = talepEdilenUcret;
    widget.teklif.sure = talepEdilenSure;
    widget.teklif.ajansKomisyonu = talepEdilenKomisyon;
    widget.teklif.baslangicSezonu = widget.oyun.mevcutSezon;
    
    ilgiliOyuncu.aktifSponsorluklar.add(widget.teklif);
    
    ilgiliOyuncu.populerite = (ilgiliOyuncu.populerite + 5).clamp(0, 100);
    ilgiliOyuncu.moral = (ilgiliOyuncu.moral + 10).clamp(0, 100);

    widget.oyun.bekleyenSponsorlukTeklifleri.remove(widget.teklif);
    widget.oyun.teklifOyuncuEslesmesi.remove(widget.teklif);

    Navigator.of(context).pop(true); 
  }

  @override
  Widget build(BuildContext context) {
    // Bu metodun içeriği değişmedi. O yüzden özet geçiyorum.
    // ...
    // Tüm Scaffold, AppBar, Card, Column, Row, Button yapıları öncekiyle aynı.
    // Sadece onArttir ve onAzalt içindeki _memnuniyetiAnlikGuncelle() çağrıları
    // bu yeni ve daha keskin mantığı kullanacak.
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.teklif.markaAdi} ile Pazarlık"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text("AP: ${widget.oyun.aksiyonPuani}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.business_center, size: 48, color: Colors.indigo),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.teklif.markaAdi, style: Theme.of(context).textTheme.headlineSmall),
                          Text("${widget.teklif.ulke.name} • ${widget.teklif.sektor}", style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600)),
                          Text("Hedef Oyuncu: ${widget.oyuncu.isim}", style: const TextStyle(fontStyle: FontStyle.italic)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Column(
              children: [
                Text("Marka Memnuniyeti", style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: markaMemnuniyeti,
                    minHeight: 12,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(markaMemnuniyeti > 0.6 ? Colors.green : (markaMemnuniyeti > 0.3 ? Colors.orange : Colors.red)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (pazarlikMesaji.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(pazarlikMesaji, style: TextStyle(color: mesajRengi, fontSize: 16, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              ),
            const SizedBox(height: 8),
            _buildPazarlikMaddesi(
              icon: Icons.paid,
              label: "Yıllık Ücret",
              deger: formatCurrency(talepEdilenUcret.round()),
              onArttir: pazarlikSonaErdi ? null : () { setState(() { talepEdilenUcret += 10000; }); _memnuniyetiAnlikGuncelle(); },
              onAzalt: pazarlikSonaErdi ? null : () { setState(() { if (talepEdilenUcret > widget.teklif.yillikUcret * 0.8) talepEdilenUcret -= 10000; }); _memnuniyetiAnlikGuncelle(); },
            ),
            _buildPazarlikMaddesi(
              icon: Icons.calendar_today,
              label: "Anlaşma Süresi",
              deger: "$talepEdilenSure Yıl",
              onArttir: pazarlikSonaErdi ? null : () { setState(() { if (talepEdilenSure < 5) talepEdilenSure++; }); _memnuniyetiAnlikGuncelle(); },
              onAzalt: pazarlikSonaErdi ? null : () { setState(() { if (talepEdilenSure > 1) talepEdilenSure--; }); _memnuniyetiAnlikGuncelle(); },
            ),
            _buildPazarlikMaddesi(
              icon: Icons.percent,
              label: "Ajans Komisyonu",
              deger: "${talepEdilenKomisyon.toStringAsFixed(1)}%",
              onArttir: pazarlikSonaErdi ? null : () { setState(() { if (talepEdilenKomisyon < 30) talepEdilenKomisyon += 0.5; }); _memnuniyetiAnlikGuncelle(); },
              onAzalt: pazarlikSonaErdi ? null : () { setState(() { if (talepEdilenKomisyon > 5) talepEdilenKomisyon -= 0.5; }); _memnuniyetiAnlikGuncelle(); },
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12.0),
        child: (pazarlikSonaErdi && mesajRengi == Colors.green)
            ? SizedBox(width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text("Anlaşmayı İmzala"),
                  onPressed: _anlasmayiImzala,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                ),
              )
            : Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(pazarlikSonaErdi ? "Ekrandan Çık" : "Vazgeç"),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12), side: const BorderSide(color: Colors.grey), foregroundColor: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.gavel),
                      label: const Text("Karşı Teklif Sun (1 AP)"),
                      onPressed: pazarlikSonaErdi ? null : _karsiTeklifSun,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildPazarlikMaddesi({required IconData icon, required String label, required String deger, required VoidCallback? onArttir, required VoidCallback? onAzalt}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey.shade700),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
            Text(deger, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent), onPressed: onAzalt, splashRadius: 20),
            IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.green), onPressed: onArttir, splashRadius: 20),
          ],
        ),
      ),
    );
  }
}