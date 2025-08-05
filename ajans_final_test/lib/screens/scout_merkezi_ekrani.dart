// lib/screens/scout_merkezi_ekrani.dart (HATASIZ)
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import '../oyun.dart';
import '../models/personel.dart';
import '../models/scout_gorevi.dart';
import 'yeni_gorev_ekrani.dart';
import '../models/enums.dart'; // displayName için import

class ScoutMerkeziEkrani extends StatefulWidget {
  final Oyun oyun;
  const ScoutMerkeziEkrani({super.key, required this.oyun});

  @override
  _ScoutMerkeziEkraniState createState() => _ScoutMerkeziEkraniState();
}

class _ScoutMerkeziEkraniState extends State<ScoutMerkeziEkrani> {

  @override
  Widget build(BuildContext context) {
    final tumScoutlar = widget.oyun.ajans.personelListesi.whereType<Scout>().toList();
    final musaitScoutlar = tumScoutlar.where((s) => s.musaitMi).toList();
    final gorevdekiScoutlar = tumScoutlar.where((s) => !s.musaitMi).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scout Merkezi"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Chip(
              avatar: const Icon(Icons.person_search, size: 18),
              label: Text('${tumScoutlar.length} / ${widget.oyun.ajans.maxScoutSlotlari}'),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Müsait Scoutlar", style: Theme.of(context).textTheme.headlineSmall),
            const Divider(),
            if (musaitScoutlar.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 20.0), child: Text("Müsait scout yok."))),
            ListView.builder(
              itemCount: musaitScoutlar.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (ctx, index) => _buildScoutKarti(musaitScoutlar[index], isMusait: true),
            ),
            const SizedBox(height: 24),
            Text("Görevdeki Scoutlar", style: Theme.of(context).textTheme.headlineSmall),
            const Divider(),
            if (gorevdekiScoutlar.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 20.0), child: Text("Görevde scout yok."))),
            ListView.builder(
              itemCount: gorevdekiScoutlar.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (ctx, index) => _buildScoutKarti(gorevdekiScoutlar[index], isMusait: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoutKarti(Scout scout, {required bool isMusait}) {
    final aktifGorev = isMusait ? null : widget.oyun.ajans.aktifScoutGorevleri.firstWhereOrNull((g) => g.gorevliScout == scout);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(
          Icons.person_search,
          color: isMusait ? Colors.green.shade600 : Colors.blueGrey,
          size: 40,
        ),
        title: Text("${scout.isim} (Seviye ${scout.seviye})"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Gözlem: ${scout.gozlemYetenegi} | Ağ: ${scout.agYetenegi}"),
            if (!isMusait && aktifGorev != null)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  // Bu satır artık doğru çalışacak
                  "Görev: ${aktifGorev.hedefUlke.displayName} (${aktifGorev.kalanSureHafta} Hafta)",
                  style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),
                ),
              )
          ],
        ),
        trailing: isMusait
            ? ElevatedButton(
                child: const Text("Görev Ver"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => YeniGorevEkrani(oyun: widget.oyun, scout: scout),
                    ),
                  ).then((_) {
                    setState(() {});
                  });
                },
              )
            : Chip(
                label: const Text("Görevde"),
                backgroundColor: Colors.blueGrey.shade100,
              ),
      ),
    );
  }
}