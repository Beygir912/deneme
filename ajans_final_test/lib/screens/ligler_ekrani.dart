import 'package:flutter/material.dart';
import '../models/lig.dart';
import '../oyun.dart';
import 'puan_durumu_ekrani.dart';

class LiglerEkrani extends StatelessWidget {
  final Oyun oyun;

  const LiglerEkrani({super.key, required this.oyun});

  @override
  Widget build(BuildContext context) {
    List<Lig> siraliLigler = List.from(oyun.ligler);
    siraliLigler.sort((a, b) => a.isim.compareTo(b.isim));

    return Scaffold(
      appBar: AppBar(
        title: Text('Ligler (Sezon ${oyun.mevcutSezon})'),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView.builder(
        itemCount: siraliLigler.length,
        itemBuilder: (context, index) {
          final lig = siraliLigler[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: ListTile(
              leading: const Icon(Icons.shield_outlined, color: Colors.deepPurple),
              title: Text(
                lig.isim,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${lig.kulupler.length} Takım'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PuanDurumuEkrani(
                      oyun: oyun,
                      lig: lig,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}