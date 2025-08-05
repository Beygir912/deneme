// lib/screens/oyuncu_detay_ekrani.dart (TAMAMEN DÜZELTİLMİŞ)
import 'package:flutter/material.dart';
import '../oyun.dart';
import '../models/oyuncu.dart';
import '../models/olay.dart';
import '../utils/formatters.dart';
import 'oyuncu_yasam_ekrani.dart';
import 'oyuncu_oner_ekrani.dart';
import '../models/enums.dart';
import 'oyuncu_konusma_ekrani.dart';

String formatKarakter(Karakter karakter) {
  String name = karakter.name;
  return name[0].toUpperCase() + name.substring(1);
}

class OyuncuDetayEkrani extends StatefulWidget {
  final Oyuncu oyuncu;
  final Oyun oyun;
  final Function() onGuncelle;

  const OyuncuDetayEkrani({
    super.key,
    required this.oyuncu,
    required this.oyun,
    required this.onGuncelle,
  });

  @override
  State<OyuncuDetayEkrani> createState() => _OyuncuDetayEkraniState();
}

class _OyuncuDetayEkraniState extends State<OyuncuDetayEkrani> {

  void _karakterHileMenusu() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text("${widget.oyuncu.isim} - Karakter Fermanı"),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: Karakter.values.map((karakter) {
                    final bool sahipMi = widget.oyuncu.gorunurKarakter.contains(karakter);
                    return CheckboxListTile(
                      title: Text(formatKarakter(karakter)),
                      value: sahipMi,
                      onChanged: (bool? secildi) {
                        setDialogState(() {
                          if (secildi == true) {
                            widget.oyuncu.gorunurKarakter.add(karakter);
                          } else {
                            widget.oyuncu.gorunurKarakter.remove(karakter);
                          }
                        });
                        setState(() {}); 
                      },
                    );
                  }).toList(),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              child: const Text("Kapat"),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        );
      },
    );
  }

  void _talepYanitla(OyuncuTalep talep, bool sozVerildi) {
    if (widget.oyun.aksiyonPuani < 1) {
      _showSnackbar("Yeterli Aksiyon Puanı (AP) yok!", isError: true);
      return;
    }
    widget.oyun.aksiyonPuani--;

    if (sozVerildi) {
      setState(() {
        widget.oyuncu.moral = (widget.oyuncu.moral + 5).clamp(0, 100);
        talep.durum = TalepDurumu.sozVerildi;
        talep.sonTarihHafta = widget.oyun.toplamGecenHafta + 12;
      });
      _showSnackbar("Oyuncuya söz verdin. Talebini 12 hafta içinde karşılamalısın.");
    } else {
      setState(() {
        widget.oyuncu.moral = (widget.oyuncu.moral - 25).clamp(0, 100);
        widget.oyuncu.sadakat = (widget.oyuncu.sadakat - 20).clamp(0, 100);
        widget.oyuncu.aktifTalep = null;
      });
      _showSnackbar("Oyuncunun talebini reddettin. Bu durum onu hayal kırıklığına uğrattı.", isError: true);
    }
  }

    void _oyuncuylaKonus() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OyuncuKonusmaEkrani(oyun: widget.oyun, oyuncu: widget.oyuncu))
    ).then((_) {
      setState(() {});
    });
  }

  void _ozelAntrenmanAyarla() {
    const int antrenmanMaliyeti = 5000;
    if (widget.oyun.aksiyonPuani < 1) {
      _showSnackbar("Yeterli Aksiyon Puanı (AP) yok!", isError: true);
      return;
    }
    if (widget.oyun.ajans.butce < antrenmanMaliyeti) {
      _showSnackbar("Yetersiz bütçe! Antrenman için ${formatCurrency(antrenmanMaliyeti)} gerekli.", isError: true);
      return;
    }
     if (widget.oyuncu.sakatMi) {
      _showSnackbar("Sakat bir oyuncu antrenman yapamaz!", isError: true);
      return;
    }
    setState(() {
      widget.oyun.aksiyonPuani--;
      widget.oyun.ajans.butce -= antrenmanMaliyeti;
      int ilgiArtisi = 15;
      if (widget.oyuncu.gorunurKarakter.contains(Karakter.caliskan) || widget.oyuncu.gorunurKarakter.contains(Karakter.hirsli)){
        ilgiArtisi = 25;
      }
      widget.oyuncu.ilgiPuani = (widget.oyuncu.ilgiPuani + ilgiArtisi).clamp(0, 100);
    });
    _showSnackbar("${widget.oyuncu.isim} için özel antrenman ayarlandı. Gelişim şansı (ilgi) arttı.");
  }

  void _sozlesmeFeshet() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Sözleşmeyi Feshet"),
        content: Text("${widget.oyuncu.isim} ile olan temsilcilik sözleşmesini feshetmek istediğine emin misin? Bu durum yüksek bir tazminata ve saygınlık düşüşüne yol açabilir."),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("İptal"),),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              final result = widget.oyun.ajans.feshetSozlesme(widget.oyuncu);
              _showSnackbar(result["message"], isError: !result["success"]);
              if (result["success"]) {
                Navigator.of(context).pop();
              }
            },
            child: const Text("Feshet", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showSnackbar(String message, {bool isError = false}) {
     if (!mounted) return;
     ScaffoldMessenger.of(context).hideCurrentSnackBar();
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
        ),
      );
  }

  String _formatKalanSure(int hafta) {
    if (hafta <= 0) return "Sözleşme Sona Erdi";
    if (hafta < 52) return "$hafta hafta";
    double yil = hafta / 52;
    return "${yil.toStringAsFixed(1)} yıl";
  }

  void _kriziYonet(String secim) {
    final Map<String, dynamic> sonuc = widget.oyun.krizYonet(widget.oyuncu, secim);
    
    _showSnackbar(sonuc['message'], isError: !sonuc['success']);
    
    if (sonuc['oyuncuGitti'] == true) {
      Navigator.of(context).pop();
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onGuncelle();
      }
    });
    
    final aktifTalep = widget.oyuncu.aktifTalep;
    final bool transferDonemiAktif = widget.oyun.transferDonemiAktifMi;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: _karakterHileMenusu, 
          child: Text(widget.oyuncu.isim)
        )
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.oyuncu.akliCelindi)
              _buildKrizKarti(),

            if (aktifTalep != null && aktifTalep.durum != TalepDurumu.cozuldu)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: _buildTalepKarti(aktifTalep),
              ),

            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Genel Güç: ${widget.oyuncu.genelGuc} / Potansiyel: ${widget.oyuncu.potansiyel}", style: Theme.of(context).textTheme.headlineSmall),
                    Text("Mevki: ${widget.oyuncu.mevki} | Yaş: ${widget.oyuncu.yas}"),
                    Text("Kulüp: ${widget.oyuncu.kulup ?? 'Kulüpsüz'}"),
                    if (widget.oyuncu.milliMacSayisi > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          children: [
                            Icon(Icons.flag, color: Colors.green.shade700, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              "Milli Takım: ${widget.oyuncu.milliMacSayisi} Maç / ${widget.oyuncu.milliGolSayisi} Gol",
                              style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Row(
                        children: [
                          Icon(Icons.visibility, color: Colors.blueGrey, size: 16),
                          const SizedBox(width: 4),
                          Text("Popülerite: ${widget.oyuncu.populerite.toStringAsFixed(1)} / 100", style: const TextStyle(color: Colors.blueGrey)),
                        ],
                      ),
                    ),
                    if (widget.oyuncu.sakatMi)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text("SAKAT: ${widget.oyuncu.sakatlikSuresi} hafta", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ),
                    const Divider(),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                        _buildStatChip(Icons.sentiment_satisfied, "Moral", widget.oyuncu.moral, Colors.blue),
                        _buildStatChip(Icons.favorite, "Sadakat", widget.oyuncu.sadakat, Colors.red),
                        _buildStatChip(Icons.star_purple500_outlined, "İlgi", widget.oyuncu.ilgiPuani, Colors.purple),
                      ],),
                    const Divider(),
                    Text("Piyasa Değeri: ${formatCurrency(widget.oyuncu.piyasaDegeri)}"),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Text("Ana Motivasyonu: ${widget.oyuncu.motivasyon.name[0].toUpperCase() + widget.oyuncu.motivasyon.name.substring(1)}", style: const TextStyle(fontStyle: FontStyle.italic)),
                    ),
                    Text("Takipçi Sayısı: ${formatFollowers(widget.oyuncu.takipciSayisi)}"),
                    Text("Sözleşme Kalan Süre: ${_formatKalanSure(widget.oyuncu.kalanSozlesmeSuresiHafta)}"),
                    if (widget.oyuncu.gorunurKarakter.isNotEmpty) ...[
                      const Divider(),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 4.0,
                        children: widget.oyuncu.gorunurKarakter.map((ozellik) {
                          return Chip(label: Text(formatKarakter(ozellik)), backgroundColor: Colors.blue.shade100);
                        }).toList(),
                      )
                    ],
                    if (widget.oyuncu.aktifSponsorluklar.isNotEmpty) ...[
                      const Divider(),
                      Text("Aktif Sponsorluklar", style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 4),
                      ...widget.oyuncu.aktifSponsorluklar.map((anlasma) {
                        return Chip(
                          avatar: const Icon(Icons.business_center, size: 16),
                          label: Text("${anlasma.markaAdi} (${formatCurrency(anlasma.yillikUcret.round())}/yıl)"),
                          backgroundColor: Colors.green.shade100,
                        );
                      }),
                    ]
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Sezon ${widget.oyun.mevcutSezon} Performansı", style: Theme.of(context).textTheme.titleLarge),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildSeasonStat("Maç", widget.oyuncu.sezonlukMacSayisi.toString(), Icons.sports_soccer),
                        _buildSeasonStat("Ort. Puan", widget.oyuncu.sezonlukMacPuaniOrtalamasi.toStringAsFixed(1), Icons.star_half),
                         if (widget.oyuncu.mevki == 'Kaleci')
                           _buildSeasonStat("KG", widget.oyuncu.cleanSheets.toString(), Icons.shield)
                         else if (widget.oyuncu.mevki == 'Defans')
                           _buildSeasonStat("TK", widget.oyuncu.basariliMudahale.toString(), Icons.security)
                         else ...[
                           _buildSeasonStat("Gol", widget.oyuncu.sezonlukGol.toString(), Icons.ads_click),
                           _buildSeasonStat("Asist", widget.oyuncu.sezonlukAsist.toString(), Icons.assistant_photo),
                         ]
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Text("Yetenekler", style: Theme.of(context).textTheme.titleLarge),
                     const Divider(),
                     ...widget.oyuncu.yetenekSkorlari.entries.map((entry) {
                       return Padding(
                         padding: const EdgeInsets.symmetric(vertical: 4.0),
                         child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(entry.key),Text(entry.value.toString()),],),);
                     })
                  ],
                )
              )
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Kariyer Geçmişi", style: Theme.of(context).textTheme.titleLarge),
                    const Divider(),
                    DataTable(
                      columnSpacing: 10,
                      horizontalMargin: 0,
                      headingRowHeight: 30,
                      columns: const [
                        DataColumn(label: Text("Sezon", style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text("Kulüp", style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text("Maç", style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text("Gol", style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text("Ast", style: TextStyle(fontWeight: FontWeight.bold))),
                      ], 
                      rows: widget.oyuncu.kariyerGecmisi.isEmpty 
                      ? [const DataRow(cells: [DataCell(Text("")), DataCell(Text("Henüz bir sezon tamamlamadı.")), DataCell(Text("")), DataCell(Text("")), DataCell(Text(""))])]
                      : widget.oyuncu.kariyerGecmisi.map((gecmis) => DataRow(
                          cells: [
                            DataCell(Text(gecmis.sezon.toString())),
                            DataCell(Text(gecmis.kulupAdi)),
                            DataCell(Text(gecmis.macSayisi.toString())),
                            DataCell(Text(gecmis.golSayisi.toString())),
                            DataCell(Text(gecmis.asistSayisi.toString())),
                          ]
                        )).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text("Eylemler", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            _buildActionButton(icon: Icons.chat, label: "Oyuncuyla Konuş (1 AP)", onPressed: _oyuncuylaKonus,),
            const SizedBox(height: 8),
            if (widget.oyuncu.sakatMi)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: _buildActionButton(icon: Icons.medical_services, label: "Özel Tedavi Ayarla (1 AP)", onPressed: () {final sonuc = widget.oyun.ozelTedaviUygula(widget.oyuncu); _showSnackbar(sonuc['message'], isError: !sonuc['success']); setState(() {});}, color: Colors.teal,),),
            _buildActionButton(icon: Icons.fitness_center, label: "Özel Antrenman Ayarla (1 AP, ${formatCurrency(5000)})", onPressed: _ozelAntrenmanAyarla,),
            const SizedBox(height: 8),
            Tooltip(
              message: !(transferDonemiAktif || widget.oyuncu.kulup == null) ? "Sadece transfer dönemlerinde veya kulüpsüz oyuncuları önerebilirsin." : "",
              child: _buildActionButton(
                icon: Icons.hail, 
                label: "Kulüplere Öner (1 AP)", 
                onPressed: (transferDonemiAktif || widget.oyuncu.kulup == null) ? () {
                  if (widget.oyun.aksiyonPuani < 1) {_showSnackbar("Yeterli Aksiyon Puanı (AP) yok!", isError: true);return;} 
                  setState(() {widget.oyun.aksiyonPuani--;}); 
                  Navigator.push(context, MaterialPageRoute(builder: (context) => OyuncuOnerEkrani(oyun: widget.oyun, oyuncu: widget.oyuncu))).then((_) => setState(() {}));
                } : null,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 8),
            _buildActionButton(icon: Icons.diamond, label: "Yaşam Tarzı / Lüks Harcamalar", onPressed: () {Navigator.push(context, MaterialPageRoute(builder: (context) => OyuncuYasamEkrani(oyuncu: widget.oyuncu, oyun: widget.oyun))).then((_) => setState(() {}));}, color: Colors.blue.shade700,),
            const SizedBox(height: 8),
            _buildActionButton(icon: Icons.gavel, label: "Sözleşmeyi Feshet", onPressed: _sozlesmeFeshet, color: Colors.red.shade700,),
          ],
        ),
      ),
    );
  }

  Widget _buildTalepKarti(OyuncuTalep talep) {
    String talepBaslik = "";
    String talepAciklama = "";
    IconData talepIkon = Icons.help_outline;

    switch (talep.tip) {
      case TalepTipi.maasZammi:
        talepBaslik = "Maaş Zammı Talebi";
        talepAciklama = "${widget.oyuncu.isim}, gösterdiği performanstan sonra maaşında bir iyileştirme yapılmasını bekliyor.";
        talepIkon = Icons.paid;
        break;
      case TalepTipi.dahaCokOynamak:
        talepBaslik = "Forma Talebi";
        talepAciklama = "${widget.oyuncu.isim}, yeterince şans bulamadığını düşünüyor ve takımda daha önemli bir rol almak istiyor.";
        talepIkon = Icons.event_seat;
        break;
      case TalepTipi.dahaBuyukKulup:
        talepBaslik = "Transfer Talebi";
        talepAciklama = "${widget.oyuncu.isim}, kariyerinde bir sonraki adımı atmak ve daha büyük hedefleri olan bir kulübe transfer olmak istiyor.";
        talepIkon = Icons.trending_up;
        break;
      case TalepTipi.baskaKulubeTransfer:
        talepBaslik = "Kulüpten Ayrılma Talebi";
        talepAciklama = "${widget.oyuncu.isim}, mevcut kulübünde mutsuz ve forma şansı bulabileceği başka bir takıma gitmek istiyor.";
        talepIkon = Icons.swap_horiz;
        break;
      case TalepTipi.mutsuz:
        talepBaslik = "Görüşme Talebi";
        talepAciklama = "${widget.oyuncu.isim}, genel bir mutsuzluk içinde olduğunu ve seninle özel olarak görüşmek istediğini belirtti.";
        talepIkon = Icons.sentiment_very_dissatisfied;
        break;
    }

    return Card(
      color: Colors.orange.shade50,
      elevation: 4,
      shape: RoundedRectangleBorder(side: BorderSide(color: Colors.orange.shade700, width: 2), borderRadius: BorderRadius.circular(12),),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
                Icon(talepIkon, color: Colors.orange.shade800),
                const SizedBox(width: 8),
                Text(talepBaslik, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.orange.shade800)),
              ],),
            const Divider(),
            Text(talepAciklama),
            const SizedBox(height: 16),
            if (talep.durum == TalepDurumu.yeni)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => _talepYanitla(talep, false), style: TextButton.styleFrom(foregroundColor: Colors.red.shade700), child: const Text("Reddet"),),
                  const SizedBox(width: 8),
                  ElevatedButton(onPressed: () => _talepYanitla(talep, true), child: const Text("Söz Ver (1 AP)"),),
                ],
              )
            else if (talep.durum == TalepDurumu.sozVerildi)
              Text(
                "Söz verildi. Son tarih: ${talep.sonTarihHafta! - widget.oyun.toplamGecenHafta} hafta sonra.",
                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.green),
              )
          ],
        ),
      ),
    );
  }
  
  Widget _buildKrizKarti() {
    return Card(
      color: Colors.red.shade900,
      elevation: 8,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Text("KRİZ!", style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
              ],
            ),
            const Divider(color: Colors.white54),
            Text("${widget.oyuncu.isim}, rakip bir ajansın teklifiyle ayrılmanın eşiğinde! Onu kaybedebilirsin. Ne yapacaksın?", style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildKrizButton(label: "İkna Et\n(1 AP)", icon: Icons.record_voice_over, onPressed: () => _kriziYonet('ikna_et')),
                _buildKrizButton(label: "Yeni Sözleşme\n(2 AP)", icon: Icons.draw, onPressed: () => _kriziYonet('yeni_sozlesme')),
                _buildKrizButton(label: "Gitmesine\nİzin Ver", icon: Icons.exit_to_app, onPressed: () => _kriziYonet('izin_ver')),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildKrizButton({required String label, required IconData icon, required VoidCallback onPressed}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ElevatedButton.icon(
          icon: Icon(icon),
          label: Text(label, textAlign: TextAlign.center),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.red.shade900,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(vertical: 8),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, VoidCallback? onPressed, Color? color}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          backgroundColor: color,
          foregroundColor: color != null ? Colors.white : null,
          disabledBackgroundColor: color?.withOpacity(0.5) ?? Colors.grey.shade300,
          disabledForegroundColor: Colors.white70
        ),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label, int value, Color color) {
    return Tooltip(
      message: label,
      child: Chip(
        avatar: Icon(icon, color: color, size: 18),
        label: Text('$value'),
      ),
    );
  }

  Widget _buildSeasonStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.blueGrey),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}