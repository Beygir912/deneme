import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/oyuncu.dart';
import 'oyuncu_detay_ekrani.dart';

class OyuncularEkrani extends StatefulWidget {
  final Oyun oyun;

  const OyuncularEkrani({
    super.key,
    required this.oyun,
  });

  @override
  State<OyuncularEkrani> createState() => _OyuncularEkraniState();
}

class _OyuncularEkraniState extends State<OyuncularEkrani> {
  @override
  Widget build(BuildContext context) {
    // Oyuncuları genel güce göre sırala
    final siraliOyuncular = List<Oyuncu>.from(widget.oyun.ajans.oyuncular);
    siraliOyuncular.sort((a, b) => b.genelGuc.compareTo(a.genelGuc));

    return Scaffold(
      appBar: AppBar(
        title: Text("Oyuncularım (${siraliOyuncular.length} / ${widget.oyun.ajans.maxOyuncuKapasitesi})"),
      ),
      body: siraliOyuncular.isEmpty
          ? const Center(
              child: Text(
                "Henüz temsil ettiğin bir oyuncu yok.",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: siraliOyuncular.length,
              itemBuilder: (context, index) {
                final oyuncu = siraliOyuncular[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(oyuncu.genelGuc.toString()),
                    ),
                    title: Text("${oyuncu.isim} (${oyuncu.yas})"),
                    subtitle: Text("${oyuncu.mevki} - ${oyuncu.kulup ?? 'Kulüpsüz'}"),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OyuncuDetayEkrani(
                            oyuncu: oyuncu,
                            oyun: widget.oyun,
                            onGuncelle: () => setState(() {}),
                          ),
                        ),
                      ).then((_) => setState(() {})); // Detay ekranından dönüldüğünde listeyi yenile
                    },
                  ),
                );
              },
            ),
    );
  }
}