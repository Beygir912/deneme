// lib/screens/kulup_pazarlik_ekrani.dart (TAM VE HATASIZ HALİ)
import 'package:flutter/material.dart';
import '../models/kulup_pazarligi.dart';
import '../models/enums.dart';
import '../utils/formatters.dart';
import '../oyun.dart';

class KulupPazarlikEkrani extends StatefulWidget {
  final Oyun oyun;
  final KulupPazarligi pazarlik;

  const KulupPazarlikEkrani({super.key, required this.oyun, required this.pazarlik});

  @override
  _KulupPazarlikEkraniState createState() => _KulupPazarlikEkraniState();
}

class _KulupPazarlikEkraniState extends State<KulupPazarlikEkrani> {
  late KulupPazarligi _pazarlik;
  bool _anlasmaKabulEdildi = false;
  bool _karsiTeklifAlindi = false;

  @override
  void initState() {
    super.initState();
    _pazarlik = widget.pazarlik;
    _pazarlik.sansiHesapla();
  }

  void _guncelleVeHesapla(Function guncellemeIslemi) {
    setState(() {
      guncellemeIslemi();
      _pazarlik.sansiHesapla();
      _anlasmaKabulEdildi = false; 
      _karsiTeklifAlindi = false;
    });
  }
  
  void _karsiTeklifSun() {
    final sonuc = widget.oyun.kulupPazarliginiYurut(_pazarlik);
    _showSnackbar(sonuc['message'], sonuc['sonuc']);

    if (sonuc['sonuc'] == 'coktu') {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.of(context).pop(false);
      });
    } else {
      setState(() {
        _anlasmaKabulEdildi = (sonuc['sonuc'] == 'kabul');
        if(sonuc['sonuc'] == 'red') {
          _karsiTeklifAlindi = true; 
        }
      });
    }
  }
  
  void _anlasmayiImzala() {
      widget.oyun.transferiTamamla(_pazarlik);
      Navigator.of(context).pop(true);
  }

  void _karsiTeklifiKabulEt() {
    setState(() {
       _pazarlik.bizimTeklif_ImzaParasi = _pazarlik.anlasma_ImzaParasi;
       _pazarlik.bizimTeklif_KomisyonYuzdesi = _pazarlik.anlasma_KomisyonYuzdesi;
       _pazarlik.bizimTeklif_Maas = _pazarlik.anlasma_Maas;
       _pazarlik.bizimTeklif_KontratSuresi = _pazarlik.anlasma_KontratSuresi;
       _pazarlik.bizimTeklif_Rol = _pazarlik.anlasma_Rol;
       _pazarlik.bizimTeklif_SonrakiSatisPayi = _pazarlik.anlasma_SonrakiSatisPayi;
       _pazarlik.pazarligiKabulEttir();
    });
    _anlasmayiImzala();
  }

  void _showSnackbar(String message, String sonucTipi) {
    if (!mounted) return;
    Color renk;
    switch(sonucTipi) {
      case 'kabul': renk = Colors.green.shade700; break;
      case 'coktu': renk = Colors.red.shade900; break;
      case 'red': renk = Colors.orange.shade800; break;
      default: renk = Colors.blueGrey;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: renk, duration: const Duration(seconds: 3),));
  }
  
  @override
  Widget build(BuildContext context) {
    final minMaas = _pazarlik.ilkTeklif_Maas * 0.8;
    final maxMaas = _pazarlik.ilkTeklif_Maas * 2.5;
    final minImzaParasi = _pazarlik.ilkTeklif_ImzaParasi * 0.5;
    final maxImzaParasi = _pazarlik.oyuncu.piyasaDegeri * 1.5;
    
    final bool transferDonemiAktif = widget.oyun.transferDonemiAktifMi;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_pazarlik.serbestOyuncuMu ? "Serbest Oyuncu Pazarlığı" : "${_pazarlik.hedefKulup.isim} ile Pazarlık"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!transferDonemiAktif && !_pazarlik.serbestOyuncuMu)
              Card(
                color: Colors.red.shade800,
                child: const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text(
                    "DİKKAT: Transfer dönemi kapalı. Pazarlık yapabilirsin ancak anlaşma imzalanamaz.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

            _buildHeader(),
            const SizedBox(height: 16),
            
            _buildSectionTitle("Ajans Kazançları"),

            if (_pazarlik.serbestOyuncuMu) ...[
              _buildSliderRow(
                label: "İmza Parası",
                value: _pazarlik.bizimTeklif_ImzaParasi.toDouble(),
                min: minImzaParasi,
                max: maxImzaParasi.clamp(10000, 5000000),
                onChanged: (val) => _guncelleVeHesapla(() => _pazarlik.bizimTeklif_ImzaParasi = val.round()),
                isCurrency: true,
              ),
            ] else ...[
              _buildInfoRow("Önerilen Transfer Bedeli", formatCurrency(_pazarlik.ilkTeklif_TransferBedeli)),
              _buildSliderRow(
                label: "Sonraki Satıştan Pay (%)",
                value: _pazarlik.bizimTeklif_SonrakiSatisPayi,
                min: 0,
                max: 30,
                divisions: 30,
                onChanged: (val) => _guncelleVeHesapla(() => _pazarlik.bizimTeklif_SonrakiSatisPayi = val),
              ),
            ],

            _buildSliderRow(
              label: "Menajerlik Komisyonu (%)",
              value: _pazarlik.bizimTeklif_KomisyonYuzdesi,
              min: 5,
              max: 25,
              divisions: 20,
              onChanged: (val) => _guncelleVeHesapla(() => _pazarlik.bizimTeklif_KomisyonYuzdesi = val),
            ),
            
            const SizedBox(height: 16),
            _buildSectionTitle("Oyuncu Sözleşmesi"),
             _buildSliderRow(
              label: "Maaş (Haftalık)",
              value: _pazarlik.bizimTeklif_Maas.toDouble(),
              min: minMaas.clamp(100, 10000000),
              max: maxMaas.clamp(1000, 20000000),
              onChanged: (val) => _guncelleVeHesapla(() => _pazarlik.bizimTeklif_Maas = val.round()),
              isCurrency: true,
            ),
             _buildSliderRow(
              label: "Kontrat Süresi (Yıl)",
              value: _pazarlik.bizimTeklif_KontratSuresi.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              onChanged: (val) => _guncelleVeHesapla(() => _pazarlik.bizimTeklif_KontratSuresi = val.round()),
            ),
            _buildDropdownRow(
              label: "Takımdaki Rolü",
              value: _pazarlik.bizimTeklif_Rol,
              items: TakimRolu.values,
              onChanged: (TakimRolu? val) {
                if (val != null) {
                  _guncelleVeHesapla(() => _pazarlik.bizimTeklif_Rol = val);
                }
              },
            ),
            const SizedBox(height: 24),
            _buildSonucPaneli(),
            const SizedBox(height: 16),
            
            if (_anlasmaKabulEdildi)
              _buildActionButton(
                icon: Icons.check_circle,
                label: "Anlaşmayı İmzala",
                onPressed: (_pazarlik.serbestOyuncuMu || transferDonemiAktif) ? _anlasmayiImzala : null,
                color: Colors.green.shade700,
              )
            else
              Row(
                children: [
                  if (_karsiTeklifAlindi) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: (_pazarlik.serbestOyuncuMu || transferDonemiAktif) ? _karsiTeklifiKabulEt : null,
                        child: const Text("Teklifi Kabul Et"),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.gavel,
                      label: _karsiTeklifAlindi ? "Yeni Teklif Sun (1 AP)" : "Karşı Teklifi Sun (1 AP)",
                      onPressed: (_pazarlik.serbestOyuncuMu || transferDonemiAktif) ? _karsiTeklifSun : null,
                    ),
                  ),
                ],
              )
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(_pazarlik.oyuncu.isim, style: Theme.of(context).textTheme.headlineMedium),
            Text("Piyasa Değeri: ${formatCurrency(_pazarlik.oyuncu.piyasaDegeri)}"),
            if (!_pazarlik.serbestOyuncuMu)...[
              const Icon(Icons.arrow_downward_rounded, size: 30, color: Colors.grey),
              Text(_pazarlik.hedefKulup.isim, style: Theme.of(context).textTheme.titleLarge),
            ]
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildSliderRow({
    required String label,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
    bool isCurrency = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  divisions: divisions,
                  label: isCurrency ? formatCurrency(value.round()) : (value.toStringAsFixed(0)),
                  onChanged: onChanged,
                ),
              ),
              SizedBox(
                width: 90,
                child: Text(
                  isCurrency ? formatCurrency(value.round()) : (value.toStringAsFixed(0)),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildDropdownRow({
    required String label,
    required TakimRolu value,
    required List<TakimRolu> items,
    required ValueChanged<TakimRolu?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          DropdownButtonFormField<TakimRolu>(
            value: value,
            items: items.map((rol) => DropdownMenuItem(
              value: rol,
              child: Text(rol.displayName),
            )).toList(), 
            onChanged: onChanged,
            decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildSonucPaneli() {
    double sans = _pazarlik.kabulEtmeSansi;
    Color renk = sans >= 75 ? Colors.green : (sans >= 40 ? Colors.orange : Colors.red);
    return Card(
      color: renk.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Kulübün Kabul Şansı:", style: Theme.of(context).textTheme.titleMedium),
            Text("%${sans.toStringAsFixed(1)}", style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: renk, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, VoidCallback? onPressed, Color? color}) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: color,
        foregroundColor: color != null ? Colors.white : null,
        disabledBackgroundColor: color?.withOpacity(0.5) ?? Colors.grey.shade400,
      ),
      onPressed: onPressed,
    );
  }
}