// lib/screens/transfer_pazari_ekrani.dart (DÜZELTİLMİŞ)
import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/transfer_teklifi.dart';
import '../utils/formatters.dart';
import '../models/kulup_pazarligi.dart';
import 'kulup_pazarlik_ekrani.dart';
import '../models/enums.dart';

class TransferPazariEkrani extends StatefulWidget {
  final Oyun oyun;
  const TransferPazariEkrani({super.key, required this.oyun});

  @override
  State<TransferPazariEkrani> createState() => _TransferPazariEkraniState();
}

class _TransferPazariEkraniState extends State<TransferPazariEkrani> {
  @override
  Widget build(BuildContext context) {
    final gelenTeklifler = widget.oyun.ajans.gelenTransferTeklifleri;
    final bool transferDonemiAktif = widget.oyun.transferDonemiAktifMi;

    return Scaffold(
      appBar: AppBar(title: const Text("Gelen Transfer Teklifleri")),
      body: Column(
        children: [
          if (!transferDonemiAktif)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8.0),
              color: Colors.amber.shade700,
              child: const Text(
                "Transfer dönemi kapalı. Pazarlık yapılamaz.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          Expanded(
            child: gelenTeklifler.isEmpty
                ? const Center(child: Text("Gelen bir transfer teklifi yok.", style: TextStyle(fontSize: 18)))
                : ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: gelenTeklifler.length,
                    itemBuilder: (context, index) {
                      final teklif = gelenTeklifler[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${teklif.oyuncu.isim} (${teklif.oyuncu.genelGuc})", style: Theme.of(context).textTheme.headlineSmall),
                              const Divider(),
                              Text("Mevcut Kulübü: ${teklif.oyuncu.kulup ?? 'Kulüpsüz'}", style: TextStyle(color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
                              const SizedBox(height: 4),
                              Text("Teklif Yapan: ${teklif.teklifYapanKulup}", style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text("Teklif Miktarı: ${formatCurrency(teklif.transferBedeli)}"),
                              Text("Teklif Edilen Maaş: ${formatCurrency(teklif.teklifEdilenMaas)} / hafta"),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(onPressed: () => _teklifiReddet(teklif), child: const Text("Reddet", style: TextStyle(color: Colors.red))),
                                  const SizedBox(width: 8),
                                  Tooltip(
                                    message: !transferDonemiAktif ? "Pazarlık için transfer dönemi açık olmalı." : "",
                                    child: ElevatedButton(
                                      onPressed: transferDonemiAktif ? () => _pazarligaBasla(teklif) : null, 
                                      child: const Text("Masaya Otur")
                                    ),
                                  ),
                                ],
                              )
                            ],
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
  
  Bolge? getBolgeFromLig(String ligAdi) {
    // DÜZELTİLDİ: Tüm Bolge enum'ları lowerCamelCase yapıldı.
    switch (ligAdi) {
      case "Süper Lig": return Bolge.turkiye;
      case "Premier League": return Bolge.ingiltere;
      case "La Liga": return Bolge.ispanya;
      case "Bundesliga": return Bolge.almanya;
      case "Serie A": return Bolge.italya;
      case "Ligue 1": return Bolge.fransa;
      // "Eredivisie" için Hollanda'yı eklemek iyi bir fikir olabilir. enums.dart'a eklemiştim.
      case "Eredivisie": return Bolge.hollanda; 
      default: return null;
    }
  }

  void _pazarligaBasla(TransferTeklifi teklif) async {
    final hedefKulup = widget.oyun.tumKulupler[teklif.teklifYapanKulup];
    if (hedefKulup == null) {
      _showSnackbar("HATA: Kulüp bulunamadı!", true);
      return;
    }
    
    final pazarlikOturumu = KulupPazarligi.kulubuVar(
      oyuncu: teklif.oyuncu,
      hedefKulup: hedefKulup,
      ajansSayginligi: widget.oyun.ajans.sayginlik,
      kulupIliskisi: widget.oyun.ajans.kulupIliskileri[hedefKulup.isim] ?? 0,
      // DÜZELTİLDİ: Bolge.Turkiye -> Bolge.turkiye
      bolgeHakimiyeti: widget.oyun.ajans.bolgeHakimiyeti[getBolgeFromLig(hedefKulup.lig) ?? Bolge.turkiye] ?? 0,
      ilkTransferBedeli: teklif.transferBedeli,
      ilkMaas: teklif.teklifEdilenMaas,
      ilkKontratSuresi: teklif.kontratSuresiYil,
      ilkRol: teklif.teklifEdilenRol,
      ilkSonrakiSatisPayi: teklif.sonrakiSatistanPay,
    );
    
    final bool? transferTamamlandi = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => KulupPazarlikEkrani(
        oyun: widget.oyun, 
        pazarlik: pazarlikOturumu,
      ))
    );

    if (transferTamamlandi == true) {
      _showSnackbar("${teklif.oyuncu.isim} için transfer süreci tamamlandı.", false);
      if (mounted) {
        setState(() {}); 
      }
    }
  }

  void _teklifiReddet(TransferTeklifi teklif) {
    setState(() {
      widget.oyun.ajans.gelenTransferTeklifleri.remove(teklif);
      widget.oyun.ajans.iliskiGelistir(teklif.teklifYapanKulup, -5);
      _showSnackbar("${teklif.teklifYapanKulup}'in teklifi reddedildi. (İlişki -5)", true);
    });
  }
  
  void _showSnackbar(String message, bool isError) {
    if(!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message), 
          backgroundColor: isError ? Colors.orange.shade700 : Colors.green.shade700,
        ),
      );
  }
}