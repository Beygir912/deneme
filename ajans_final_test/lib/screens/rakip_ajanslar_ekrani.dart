import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/rakip_ajans.dart';
import '../utils/formatters.dart';
import 'rakip_ajans_detay_ekrani.dart';

class RakipAjanslarEkrani extends StatelessWidget {
  final Oyun oyun;

  const RakipAjanslarEkrani({super.key, required this.oyun});

  @override
  Widget build(BuildContext context) {
    final siraliAjanslar = List<RakipAjans>.from(oyun.rakipAjanslar);
    siraliAjanslar.sort((a, b) => b.sayginlik.compareTo(a.sayginlik));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rakip Ajanslar'),
        backgroundColor: Colors.red.shade800,
      ),
      body: ListView.builder(
        itemCount: siraliAjanslar.length,
        itemBuilder: (context, index) {
          final ajans = siraliAjanslar[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            elevation: 3,
            child: ListTile(
              leading: Icon(Icons.business_center, color: Colors.red.shade700),
              title: Text(ajans.ajansAdi, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                'Saygınlık: ${ajans.sayginlik} | Toplam Değer: ${formatCurrency(ajans.toplamPiyasaDegeri)}',
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RakipAjansDetayEkrani(rakipAjans: ajans, oyun: oyun),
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