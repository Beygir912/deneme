// lib/screens/ofis_yonetim_ekrani.dart (DÜZELTİLMİŞ)
import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/ofis.dart';
import '../utils/formatters.dart';
import '../models/enums.dart';

class OfisYonetimEkrani extends StatefulWidget {
  final Oyun oyun;
  const OfisYonetimEkrani({super.key, required this.oyun});

  @override
  State<OfisYonetimEkrani> createState() => _OfisYonetimEkraniState();
}

class _OfisYonetimEkraniState extends State<OfisYonetimEkrani> {

  void _ofisiYukselt() {
    final sonuc = widget.oyun.upgradeOffice();
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(sonuc ?? "Bir hata oluştu."),
        backgroundColor: sonuc != null && sonuc.startsWith("Tebrikler") ? Colors.green : Colors.red,
      ),
    );
    setState(() {});
  }

  IconData _getOfisIkon(OfisSeviyesi seviye) {
    // DÜZELTİLDİ: Tüm case'ler lowerCamelCase yapıldı.
    switch (seviye) {
      case OfisSeviyesi.kucukOfis:
        return Icons.house_siding;
      case OfisSeviyesi.ortaOlcekliOfis:
        return Icons.apartment;
      case OfisSeviyesi.buyukPlaza:
        return Icons.location_city;
      case OfisSeviyesi.globalMerkez:
        return Icons.public;
    }
  }

  @override
// lib/screens/ofis_yonetim_ekrani.dart İÇİNDEKİ build METODUNU BUNUNLA DEĞİŞTİR

  @override
  Widget build(BuildContext context) {
    final ajans = widget.oyun.ajans;
    final mevcutOfis = ajans.currentOffice;
    final sonrakiOfis = mevcutOfis.sonrakiOfis != null 
        ? OfisOzellikleri.getOzellikler(mevcutOfis.sonrakiOfis!) 
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text("Ofis Yönetimi")),
      // YENİ: body, SingleChildScrollView ile sarıldı.
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(_getOfisIkon(mevcutOfis.seviye), size: 64, color: Theme.of(context).primaryColor),
                      const SizedBox(height: 16),
                      Text(mevcutOfis.isim, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 16),
                      _buildOfisOzellikRow(Icons.people, "Oyuncu Kapasitesi:", "${ajans.oyuncular.length} / ${mevcutOfis.oyuncuKapasitesi}"),
                      _buildOfisOzellikRow(Icons.person_search, "Scout Slotu:", "${ajans.mevcutScoutSayisi} / ${mevcutOfis.scoutSlotlari}"),
                      _buildOfisOzellikRow(Icons.alternate_email, "Sosyal Medya Slotu:", "${ajans.mevcutSosyalMedyaSayisi} / ${mevcutOfis.sosyalMedyaSlotlari}"),
                      _buildOfisOzellikRow(Icons.account_balance, "Finans Danışmanı Slotu:", "${ajans.mevcutFinansDanismaniSayisi} / ${mevcutOfis.finansDanismaniSlotlari}"),
                      _buildOfisOzellikRow(Icons.campaign, "Halkla İlişkiler Slotu:", "${ajans.mevcutHalklaIliskilerSayisi} / ${mevcutOfis.halklaIliskilerSlotlari}"),
                      _buildOfisOzellikRow(Icons.gavel, "Avukat Slotu:", "${ajans.mevcutAvukatSayisi} / ${mevcutOfis.avukatSlotlari}"),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),

              if (sonrakiOfis != null)
                Card(
                  elevation: 4,
                  color: Colors.green.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text("Sonraki Seviye: ${sonrakiOfis.isim}", style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.green.shade800)),
                        const SizedBox(height: 16),
                        Text("Yükseltme Gereksinimleri", style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        _buildGereksinimRow(Icons.account_balance_wallet, "Maliyet:", formatCurrency(sonrakiOfis.maliyet), ajans.butce >= sonrakiOfis.maliyet),
                        _buildGereksinimRow(Icons.star, "Saygınlık:", "${sonrakiOfis.sayginlikGereksinimi}", ajans.sayginlik >= sonrakiOfis.sayginlikGereksinimi),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.upgrade),
                          label: const Text("Ofisi Yükselt"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                            textStyle: const TextStyle(fontSize: 16)
                          ),
                          onPressed: _ofisiYukselt,
                        )
                      ],
                    ),
                  ),
                )
              else
                const Center(
                  child: Text("Zaten en yüksek ofis seviyesine ulaştın!", style: TextStyle(fontSize: 18, color: Colors.grey)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOfisOzellikRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.grey.shade600, size: 20),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontSize: 16)),
            ],
          ),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildGereksinimRow(IconData icon, String label, String value, bool karsilaniyor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Row(
            children: [
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Icon(
                karsilaniyor ? Icons.check_circle : Icons.cancel,
                color: karsilaniyor ? Colors.green : Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }
}