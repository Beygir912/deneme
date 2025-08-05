// lib/screens/yeni_gorev_ekrani.dart (DÜZELTİLMİŞ)
import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../models/personel.dart';
import '../models/scout_gorevi.dart';
import '../oyun.dart';
import '../utils/formatters.dart';

class YeniGorevEkrani extends StatefulWidget {
  final Oyun oyun;
  final Scout scout;

  const YeniGorevEkrani({super.key, required this.oyun, required this.scout});

  @override
  State<YeniGorevEkrani> createState() => _YeniGorevEkraniState();
}

class _YeniGorevEkraniState extends State<YeniGorevEkrani> {
  Bolge? _secilenUlke;
  Mevki? _secilenMevki;
  double _secilenSure = 4.0;

  int _hesaplananMaliyet = 0;
  double _tahminiBasariSansi = 0.0;

  @override
  void initState() {
    super.initState();
    // DÜZELTİLDİ: Başlangıç değerleri lowerCamelCase yapıldı
    _secilenUlke = Bolge.turkiye;
    _secilenMevki = Mevki.forvet;
    _bilgileriGuncelle();
  }

  void _bilgileriGuncelle() {
    if (_secilenUlke == null || _secilenMevki == null) return;
    _hesaplananMaliyet = 5000 + (_secilenSure.toInt() * 2500);
    int scoutYetenegi = (widget.scout.gozlemYetenegi + widget.scout.agYetenegi) ~/ 2;
    double scoutEtkisi = scoutYetenegi * 0.5; 
    int hakimiyetPuani = widget.oyun.ajans.bolgeHakimiyeti[_secilenUlke!] ?? 0;
    double hakimiyetEtkisi = hakimiyetPuani * 0.35;
    double sureEtkisi = _secilenSure * 1.25;
    _tahminiBasariSansi = scoutEtkisi + hakimiyetEtkisi + sureEtkisi;
    _tahminiBasariSansi = _tahminiBasariSansi.clamp(5.0, 95.0);
    setState(() {});
  }
  
  void _goreviOnayla() {
    if (_secilenUlke == null || _secilenMevki == null) return;

    if (widget.oyun.aksiyonPuani < 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Yetersiz Aksiyon Puanı (AP)!"), backgroundColor: Colors.red));
      return;
    }
    
    if (widget.oyun.ajans.butce < _hesaplananMaliyet) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Yetersiz Bütçe! ${formatCurrency(_hesaplananMaliyet)} gerekli."), backgroundColor: Colors.red));
      return;
    }

    widget.oyun.aksiyonPuani--;
    widget.oyun.ajans.butce -= _hesaplananMaliyet;
    widget.scout.musaitMi = false;

    final yeniGorev = ScoutGorevi(
      gorevliScout: widget.scout,
      hedefUlke: _secilenUlke!,
      arananMevki: _secilenMevki!,
      sureHafta: _secilenSure.toInt(),
    );
    widget.oyun.ajans.aktifScoutGorevleri.add(yeniGorev);
    
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${widget.scout.isim}, ${widget.oyun.ajans.ajansAdi} için ${_secilenUlke!.displayName} bölgesine gönderildi!"), backgroundColor: Colors.green));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("${widget.scout.isim} için Yeni Görev")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Hedef Ülke", style: Theme.of(context).textTheme.titleMedium),
            DropdownButtonFormField<Bolge>(
              value: _secilenUlke,
              items: Bolge.values.map((bolge) {
                // Not: displayName extension'ı sayesinde bu kod artık çalışacak
                return DropdownMenuItem(value: bolge, child: Text(bolge.displayName));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() { _secilenUlke = value; });
                  _bilgileriGuncelle();
                }
              },
              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            ),
            const SizedBox(height: 20),
            Text("Aranan Mevki", style: Theme.of(context).textTheme.titleMedium),
            DropdownButtonFormField<Mevki>(
              value: _secilenMevki,
              items: Mevki.values.map((mevki) {
                return DropdownMenuItem(value: mevki, child: Text(mevki.name[0].toUpperCase() + mevki.name.substring(1)));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() { _secilenMevki = value; });
                  _bilgileriGuncelle();
                }
              },
               decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            ),
            const SizedBox(height: 20),
            Text("Görev Süresi: ${_secilenSure.toInt()} Hafta", style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: _secilenSure,
              min: 2,
              max: 12,
              divisions: 5,
              label: "${_secilenSure.toInt()} Hafta",
              onChanged: (value) { setState(() { _secilenSure = value; }); },
              onChangeEnd: (value) { _bilgileriGuncelle(); },
            ),
            const Divider(height: 30),
            Card(
              elevation: 2,
              color: Colors.indigo.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.monetization_on, "Görev Maliyeti:", "${formatCurrency(_hesaplananMaliyet)} + 1 AP"),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.map_outlined, "Bölge Hakimiyeti:", "${widget.oyun.ajans.bolgeHakimiyeti[_secilenUlke!] ?? 0} / 100"),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.shield_outlined, "Scout Yeteneği:", "${(widget.scout.gozlemYetenegi + widget.scout.agYetenegi) ~/ 2}"),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.check_circle, "Tahmini Başarı:", "%${_tahminiBasariSansi.toStringAsFixed(1)}", isBold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.send),
              label: const Text("Görevi Onayla"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
              ),
              onPressed: _goreviOnayla,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: [ Icon(icon, size: 20, color: Colors.indigo.shade700), const SizedBox(width: 10), Text(label, style: const TextStyle(fontSize: 16)), ],),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}