import 'package:flutter/material.dart';
import '../models/lig.dart';
import '../models/lig_stats.dart';
import '../oyun.dart';

class PuanDurumuEkrani extends StatefulWidget {
  final Oyun oyun;
  final Lig lig;

  const PuanDurumuEkrani({super.key, required this.oyun, required this.lig});

  @override
  State<PuanDurumuEkrani> createState() => _PuanDurumuEkraniState();
}

class _PuanDurumuEkraniState extends State<PuanDurumuEkrani> {
  late List<LeagueStats> _siraliPuanDurumu;

  @override
  void initState() {
    super.initState();
    _siraliPuanDurumu = widget.lig.siraliPuanDurumu;
  }

  TextStyle _headerStyle() {
    return const TextStyle(fontWeight: FontWeight.bold, color: Colors.white);
  }
  
  TextStyle _cellStyle(bool isBold) {
    return TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lig.isim),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _siraliPuanDurumu = widget.lig.siraliPuanDurumu;
              });
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: DataTable(
            headingRowColor: WidgetStateColor.resolveWith((states) => Colors.deepPurple.shade400),
            columnSpacing: 18.0,
            columns: [
              DataColumn(label: Text('S', style: _headerStyle())),
              DataColumn(label: Text('Takım', style: _headerStyle())),
              DataColumn(label: Text('O', style: _headerStyle())),
              DataColumn(label: Text('G', style: _headerStyle())),
              DataColumn(label: Text('B', style: _headerStyle())),
              DataColumn(label: Text('M', style: _headerStyle())),
              DataColumn(label: Text('A', style: _headerStyle())),
              DataColumn(label: Text('Y', style: _headerStyle())),
              DataColumn(label: Text('Av', style: _headerStyle())),
              DataColumn(label: Text('P', style: _headerStyle())),
            ],
            rows: _siraliPuanDurumu.asMap().entries.map((entry) {
              int sira = entry.key + 1;
              LeagueStats stats = entry.value;

              return DataRow(
                cells: [
                  DataCell(Text(sira.toString(), style: _cellStyle(true))),
                  DataCell(SizedBox(
                      width: 150,
                      child: Text(stats.kulup.isim, style: _cellStyle(true), overflow: TextOverflow.ellipsis),
                  )),
                  DataCell(Text(stats.oynananMac.toString(), style: _cellStyle(false))),
                  DataCell(Text(stats.galibiyet.toString(), style: _cellStyle(false))),
                  DataCell(Text(stats.beraberlik.toString(), style: _cellStyle(false))),
                  DataCell(Text(stats.maglubiyet.toString(), style: _cellStyle(false))),
                  DataCell(Text(stats.atilanGol.toString(), style: _cellStyle(false))),
                  DataCell(Text(stats.yenilenGol.toString(), style: _cellStyle(false))),
                  DataCell(Text(stats.averaj.toString(), style: _cellStyle(false))),
                  DataCell(Text(stats.puan.toString(), style: _cellStyle(true))),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}