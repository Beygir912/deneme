import 'package:flutter/material.dart';
import '../models/sponsor.dart';
import '../oyun.dart';
import '../utils/formatters.dart';
import 'sponsorluk_pazarlik_ekrani.dart'; // Artık bu ekranı kullanacağız

class SponsorlukFirsatlariEkrani extends StatefulWidget {
  final Oyun oyun;

  const SponsorlukFirsatlariEkrani({super.key, required this.oyun});

  @override
  State<SponsorlukFirsatlariEkrani> createState() =>
      _SponsorlukFirsatlariEkraniState();
}

class _SponsorlukFirsatlariEkraniState
    extends State<SponsorlukFirsatlariEkrani> {
      
  void _anlasmayiKabulEt(SponsorlukAnlasmasi anlasma) {
    final oyuncu = widget.oyun.teklifOyuncuEslesmesi[anlasma];
    
    // oyun.dart içindeki asıl metodu çağırıyoruz.
    widget.oyun.sponsorluguKabulEt(anlasma);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${anlasma.markaAdi} ile ${oyuncu?.isim} için anlaşma imzalandı!"),
        backgroundColor: Colors.green,
      ),
    );

    setState(() {});
  }

  void _pazarligaGit(SponsorlukAnlasmasi anlasma) {
    final oyuncu = widget.oyun.teklifOyuncuEslesmesi[anlasma];
    if (oyuncu == null) return;

    if (widget.oyun.aksiyonPuani < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Yeterli Aksiyon Puanı (AP) yok!"), backgroundColor: Colors.red),
      );
      return;
    }

    // Pazarlık ekranına gitmeden önce AP düşürülür.
    setState(() {
      widget.oyun.aksiyonPuani--;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SponsorlukPazarlikEkrani(
          oyun: widget.oyun,
          oyuncu: oyuncu,
          teklif: anlasma,
        ),
      ),
    ).then((_) => setState(() {})); // Pazarlıktan geri dönüldüğünde listeyi yenile
  }

  @override
  Widget build(BuildContext context) {
    final teklifler = widget.oyun.bekleyenSponsorlukTeklifleri;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gelen Sponsorluk Fırsatları'),
      ),
      body: teklifler.isEmpty
          ? const Center(
              child: Text(
                'Bekleyen sponsorluk teklifi yok.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: teklifler.length,
              itemBuilder: (context, index) {
                final anlasma = teklifler[index];
                final oyuncu = widget.oyun.teklifOyuncuEslesmesi[anlasma];
                if (oyuncu == null) return const SizedBox.shrink();

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          anlasma.markaAdi,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Sektör: ${anlasma.sektor}',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        const Divider(),
                        _buildInfoRow(
                            Icons.person, 'Hedef Oyuncu', oyuncu.isim),
                        _buildInfoRow(Icons.calendar_today, 'Süre', '${anlasma.sure} Yıl'),
                        _buildInfoRow(Icons.monetization_on, 'Yıllık Ücret', formatCurrency(anlasma.yillikUcret.round())),
                        _buildInfoRow(Icons.pie_chart, 'Ajans Komisyonu', '%${anlasma.ajansKomisyonu.toStringAsFixed(1)}'),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _pazarligaGit(anlasma),
                                child: const Text('Pazarlık Yap (1 AP)'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.check),
                                label: const Text('Hemen Kabul Et'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade600,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => _anlasmayiKabulEt(anlasma),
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
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).primaryColor),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}