// lib/screens/oyuncu_konusma_ekrani.dart (DÜZELTİLMİŞ)

import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/oyuncu.dart';

class OyuncuKonusmaEkrani extends StatefulWidget {
  final Oyuncu oyuncu;
  final Oyun oyun;

  const OyuncuKonusmaEkrani({super.key, required this.oyuncu, required this.oyun});

  @override
  State<OyuncuKonusmaEkrani> createState() => _OyuncuKonusmaEkraniState();
}

class _OyuncuKonusmaEkraniState extends State<OyuncuKonusmaEkrani> {
  void _showSnackbar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  void _tavsiyeVer() {
    setState(() {
      widget.oyuncu.moral = (widget.oyuncu.moral + 10).clamp(0, 100);
      widget.oyuncu.ilgiPuani = (widget.oyuncu.ilgiPuani + 5).clamp(0, 100);
    });
    Navigator.of(context).pop();
    _showSnackbar("Oyuncuna tavsiyelerde bulundun. (Moral +10, İlgi +5)");
  }

  void _hedefKoy() {
    int secilenHedef = 15;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("${widget.oyuncu.isim} için Gol Hedefi Belirle"),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Bu sezon en az kaç gol atmasını bekliyorsun?"),
                Slider(
                  value: secilenHedef.toDouble(),
                  min: 5, max: 30, divisions: 25,
                  label: secilenHedef.toString(),
                  onChanged: (yeniDeger) {
                    setDialogState(() { secilenHedef = yeniDeger.round(); });
                  },
                ),
                Text("$secilenHedef Gol", style: Theme.of(context).textTheme.headlineSmall),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text("Vazgeç")),
          ElevatedButton(
            onPressed: () {
              setState(() {
                // DÜZELTİLDİ: GolHedefiGorevi kurucu metodu yeni haline göre güncellendi.
                widget.oyuncu.aktifGorev = GolHedefiGorevi(
                  hedefGolSayisi: secilenHedef,
                  bitisHaftasi: widget.oyun.toplamHafta,
                );
              });
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
              _showSnackbar("Hedef belirlendi! Sezon sonunda sonuçları göreceksin.");
            },
            child: const Text("Hedefi Onayla"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hedefKoyulabilirMi = widget.oyuncu.aktifGorev == null && widget.oyuncu.mevki != "Kaleci" && widget.oyuncu.mevki != "Defans";
    
    return Scaffold(
      appBar: AppBar(title: Text("${widget.oyuncu.isim} ile Konuş")),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildKonusmaSecenegi(
            icon: Icons.lightbulb_outline,
            title: "Tavsiye Ver",
            subtitle: "Oyuncunun moralini ve sana olan saygısını artırır.",
            onTap: _tavsiyeVer,
          ),
          _buildKonusmaSecenegi(
            icon: Icons.flag_outlined,
            title: "Gol Hedefi Koy",
            subtitle: "Sezon sonu için bir gol hedefi belirle. Başarı, gelişimi hızlandırır.",
            onTap: hedefKoyulabilirMi ? _hedefKoy : null,
          ),
        ],
      ),
    );
  }

  Widget _buildKonusmaSecenegi({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 40, color: onTap != null ? Theme.of(context).primaryColor : Colors.grey),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: onTap != null ? Colors.black : Colors.grey)),
        subtitle: Text(subtitle, style: TextStyle(color: onTap != null ? Colors.black54 : Colors.grey)),
        onTap: onTap,
        enabled: onTap != null,
      ),
    );
  }
}