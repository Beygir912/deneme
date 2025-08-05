import 'package:flutter/material.dart';
import 'dart:math';
import '../models/oyuncu.dart';
import '../models/sozlesme_pazarligi.dart';
import '../utils/formatters.dart';

class PazarlikEkrani extends StatefulWidget {
  final SozlesmePazarligi pazarlik;
  final Function(bool, SozlesmePazarligi) onComplete; 

  const PazarlikEkrani({
    super.key, 
    required this.pazarlik,
    required this.onComplete,
  });

  @override
  _PazarlikEkraniState createState() => _PazarlikEkraniState();
}

class _PazarlikEkraniState extends State<PazarlikEkrani> {
  // State'i widget'tan gelen nesne ile başlatıyoruz.
  late SozlesmePazarligi _pazarlik;

  @override
  void initState() {
    super.initState();
    _pazarlik = widget.pazarlik;
    _pazarlik.puaniHesapla();
  }
  
  void _teklifiSun() {
    if (Random().nextInt(100) < _pazarlik.kabulEtmeSansi) {
      widget.onComplete(true, _pazarlik);
      Navigator.of(context).pop();
    } else {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Teklif Reddedildi!"),
          content: Text("${_pazarlik.oyuncu.isim}, bu şartlar altında bir anlaşma imzalamayacağını belirtti. Teklifini gözden geçir."),
          actions: [ TextButton(child: const Text("Tamam"), onPressed: () => Navigator.of(ctx).pop(),) ],
        ),
      );
    }
  }

  @override
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${_pazarlik.oyuncu.isim} ile Sözleşme Pazarlığı"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // DEBUG PANELİ KALDIRILDI
            
            // SLIDER'LAR
            _buildSliderRow(
              label: "Maaş Komisyonu (%)",
              value: _pazarlik.teklifMaasKomisyonu,
              min: 5.0,
              max: 25.0,
              divisions: (25 - 5) * 10,
              onChanged: (newValue) {
                setState(() {
                  _pazarlik.teklifMaasKomisyonu = newValue;
                  _pazarlik.puaniHesapla();
                });
              },
            ),
            _buildSliderRow(
              label: "Transfer Komisyonu (%)",
              value: _pazarlik.teklifTransferKomisyonu,
              min: 5.0,
              max: 30.0,
              divisions: (30 - 5) * 10,
              onChanged: (newValue) {
                setState(() {
                  _pazarlik.teklifTransferKomisyonu = newValue;
                  _pazarlik.puaniHesapla();
                });
              },
            ),
            _buildSliderRow(
              label: "Temsilcilik İmza Bonusu",
              value: _pazarlik.teklifImzaBonusu.toDouble(),
              max: _pazarlik.idealImzaBonusu > 0 ? _pazarlik.idealImzaBonusu.toDouble() * 2 : 100000,
              isCurrency: true,
              onChanged: (newValue) {
                setState(() {
                  _pazarlik.teklifImzaBonusu = newValue.round();
                  _pazarlik.puaniHesapla();
                });
              },
            ),
            _buildSliderRow(
              label: "Ayrılma Tazminatı",
              value: _pazarlik.teklifTazminat.toDouble(),
              max: _pazarlik.idealTazminat > 0 ? _pazarlik.idealTazminat.toDouble() * 2 : 500000,
              isCurrency: true,
              onChanged: (newValue) {
                setState(() {
                  _pazarlik.teklifTazminat = newValue.round();
                  _pazarlik.puaniHesapla();
                });
              },
            ),
            const SizedBox(height: 20),
            _buildKabulSansiGostergesi(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.gavel),
                label: const Text("Teklifi Sun"),
                onPressed: _teklifiSun,
              ),
            ),
          ],
        ),
      ),
    );
  }
  

  Widget _buildSliderRow({
    required String label,
    required double value,
    double min = 0,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
    bool isCurrency = false,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: value,
                    min: min,
                    max: max,
                    divisions: divisions,
                    label: isCurrency ? formatCurrency(value.round()) : value.toStringAsFixed(1),
                    onChanged: onChanged,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    isCurrency ? formatCurrency(value.round()) : value.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKabulSansiGostergesi() {
    double kabulSansi = _pazarlik.kabulEtmeSansi;
    Color barColor;
    if (kabulSansi >= 75) {
      barColor = Colors.green;
    } else if (kabulSansi >= 40) {
      barColor = Colors.orange;
    } else {
      barColor = Colors.red;
    }
    return Column(
      children: [
        Text(
          "Kabul Etme Şansı: ${kabulSansi.toStringAsFixed(1)}%", 
          style: Theme.of(context).textTheme.titleMedium
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: kabulSansi / 100.0,
          minHeight: 10,
          backgroundColor: Colors.grey.shade300,
          color: barColor,
        ),
      ],
    );
  }
}