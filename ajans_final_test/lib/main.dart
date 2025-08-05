// lib/main.dart (DÜZELTİLMİŞ VE HATASIZ HALİ)
import 'package:flutter/material.dart';
import 'oyun.dart';
import 'package:ajans_final_test/models/karakter_ozelligi.dart';

import 'screens/oyuncular_ekrani.dart';
import 'screens/personel_yonetim_ekrani.dart';
import 'screens/gelen_raporlar_ekrani.dart';
import 'screens/haberler_ekrani.dart';
import 'utils/formatters.dart';
import 'models/olay.dart';
import 'screens/ofis_yonetim_ekrani.dart';
import 'screens/scout_merkezi_ekrani.dart';
import 'screens/transfer_pazari_ekrani.dart';
import 'screens/ligler_ekrani.dart';
import 'screens/rakip_ajanslar_ekrani.dart';
import 'models/enums.dart';
import 'models/kulup.dart';
import 'widgets/medya_diyalog.dart';
import 'screens/sponsorluk_firsatlari_ekrani.dart';
import 'screens/sosyal_medya_ekrani.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final oyun = await Oyun.create();
  runApp(AjansImparatorluguApp(oyun: oyun));
}

class AjansImparatorluguApp extends StatelessWidget {
  final Oyun oyun;

  const AjansImparatorluguApp({super.key, required this.oyun});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ajans İmparatorlugu',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: AnaEkran(oyun: oyun),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AnaEkran extends StatefulWidget {
  final Oyun oyun;

  const AnaEkran({super.key, required this.oyun});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  late final Oyun _oyun;

  @override
  void initState() {
    super.initState();
    _oyun = widget.oyun;
  }

 // lib/main.dart İÇİNDEKİ _haftayiIlerle METODUNU BUNUNLA DEĞİŞTİR

  void _haftayiIlerle() {
    // YENİ: AP=0 ise özel bildirim ekle
    if (_oyun.aksiyonPuani == 0 && _oyun.mevcutHafta < _oyun.toplamHafta) {
      _oyun.gorevBildirimleri.add("🔔 Aksiyon Puanın bittiği için bu hafta herhangi bir eylemde bulunmadın.");
    }

    bool sezonBitmekUzere = _oyun.mevcutHafta >= _oyun.toplamHafta;
    setState(() {
      _oyun.haftayiIlerle();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (sezonBitmekUzere && _oyun.mevcutHafta == 1) {
        _showSeasonEndReportDialog();
      } else {
        _showWeeklyReportDialog().then((_) {
          if (!mounted) return;
          if (_oyun.tetiklenenDinamikOlay != null) {
            _showDinamikOlayDialog(_oyun.tetiklenenDinamikOlay!);
          } else if (_oyun.bekleyenMedyaOlaylari.isNotEmpty) {
            _showMedyaOlayiDialog();
          }
        });
      }
    });
  }
  void _showDinamikOlayDialog(DinamikOlay olay) {
    String aciklama = olay.aciklama;
    if (olay.ilgiliOyuncu != null) {
      aciklama = aciklama.replaceAll('{OYUNCU_ISIM}', olay.ilgiliOyuncu!.isim);
      aciklama = aciklama.replaceAll('{PROFESYONELLIK}', olay.ilgiliOyuncu!.kisilik.profesyonellik.toString());
    }
    if (olay.ilgiliRakipAjans != null) {
      aciklama = aciklama.replaceAll('{RAKIP_AJANS_ISIM}', olay.ilgiliRakipAjans!);
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(olay.baslik),
          content: Text(aciklama),
          actions: olay.secenekler.map((secenek) {
            return TextButton(
              onPressed: () {
                final sonucMesaji = _oyun.dinamikOlayaYanitVer(secenek);
                Navigator.of(context).pop();
                _showSnackbar(sonucMesaji);
                setState(() {}); // Ana ekranı yenile
              },
              child: Text(secenek.metin),
            );
          }).toList(),
        );
      },
    );
  }
  
  void _showMedyaOlayiDialog() {
    final olay = _oyun.bekleyenMedyaOlaylari.first;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => MedyaDiyalog(
        medyaOlayi: olay,
        oyun: _oyun,
        onStateUpdate: () {
          setState(() {}); // Medya olayı bittiğinde ana ekranı yenile
        },
      ),
    );
  }
  
  void _showSnackbar(String message, {bool isError = false}) {
     if (!mounted) return;
     ScaffoldMessenger.of(context).hideCurrentSnackBar();
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : (message.contains("kazandın") || message.contains("arttı") || message.contains("kabul") ? Colors.green : Colors.blueGrey),
        ),
      );
  }

  void _developerCheatMenu() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Geliştirici Hile Menüsü"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              child: const Text("Para ve Saygınlık Ekle"),
              onPressed: () {
                setState(() {
                  _oyun.ajans.butce += 500000;
                  _oyun.ajans.sayginlik = (_oyun.ajans.sayginlik + 20).clamp(0, 100);
                });
                Navigator.of(ctx).pop();
                _showSnackbar("HİLE AKTİF: Bütçe +500K, Saygınlık +20", isError: true);
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              child: const Text("Bölge Hakimiyeti Ayarla"),
              onPressed: () {
                Navigator.of(ctx).pop();
                _showHakimiyetHileDialog();
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text("Kulüp İlişkilerini Ayarla"),
              onPressed: () {
                Navigator.of(ctx).pop();
                _showIliskiHileDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showHakimiyetHileDialog() {
    Bolge secilenUlke = Bolge.turkiye; // DÜZELTİLDİ
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Hakimiyet Fermanı"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<Bolge>(
                    value: secilenUlke,
                    isExpanded: true,
                    // DÜZELTİLDİ: enums.dart'a eklenen extension sayesinde bu kod çalışır
                    items: Bolge.values.map((Bolge bolge) {
                      return DropdownMenuItem<Bolge>(
                        value: bolge,
                        child: Text(bolge.displayName),
                      );
                    }).toList(),
                    onChanged: (Bolge? yeniDeger) {
                      if (yeniDeger != null) {
                        setDialogState(() {
                          secilenUlke = yeniDeger;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  Text("Mevcut Hakimiyet: ${_oyun.ajans.bolgeHakimiyeti[secilenUlke]}"),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text("İptal"),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
                ElevatedButton(
                  child: const Text("+25 Hakimiyet Ekle"),
                  onPressed: () {
                    setState(() {
                      _oyun.hileHakimiyetArtir(secilenUlke, 25);
                    });
                    Navigator.of(ctx).pop();
                     _showSnackbar("${secilenUlke.displayName} hakimiyeti artırıldı!");
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showIliskiHileDialog() {
    if (_oyun.tumKulupler.isEmpty) return;
    Kulup secilenKulup = _oyun.tumKulupler.values.first;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            int mevcutIliski = _oyun.ajans.kulupIliskileri[secilenKulup.isim] ?? 0;
            return AlertDialog(
              title: const Text("Diplomasi Fermanı"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<Kulup>(
                    value: secilenKulup,
                    isExpanded: true,
                    items: _oyun.tumKulupler.values.map((Kulup kulup) {
                      return DropdownMenuItem<Kulup>(
                        value: kulup,
                        child: Text(kulup.isim),
                      );
                    }).toList(),
                    onChanged: (Kulup? yeniKulup) {
                      if (yeniKulup != null) {
                        setDialogState(() {
                          secilenKulup = yeniKulup;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  Text("Mevcut İlişki: $mevcutIliski", style: TextStyle(fontWeight: FontWeight.bold, color: mevcutIliski > 0 ? Colors.green : (mevcutIliski < 0 ? Colors.red : Colors.black))),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.remove_circle, color: Colors.red),
                  onPressed: () { setState(() { _oyun.hileIliskiAyarla(secilenKulup.isim, -10); }); setDialogState(() {}); },
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.green),
                  onPressed: () { setState(() { _oyun.hileIliskiAyarla(secilenKulup.isim, 10); }); setDialogState(() {}); },
                ),
                TextButton(
                  child: const Text("Kapat"),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showWeeklyReportDialog() async {
    return showDialog<void>(
      context: context,
      builder: (context) {
        final bool noNews = _oyun.gorevBildirimleri.isEmpty && 
                            _oyun.sponsorlukGelirRaporu.isEmpty && 
                            _oyun.sakatlananlarRaporu.isEmpty && 
                            _oyun.iyilesenlerRaporu.isEmpty;

        return AlertDialog(
          title: Text("Hafta ${_oyun.toplamGecenHafta -1} Raporu"),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                if (_oyun.gorevBildirimleri.isNotEmpty) ...[
                  Text("Önemli Gelişmeler:", style: Theme.of(context).textTheme.titleMedium),
                  ..._oyun.gorevBildirimleri.map((rapor) {
                    final bool isCrisis = rapor.contains('KRİZ!') || rapor.contains('❗️') || rapor.contains('🚨') || rapor.contains('❌');
                    final bool isSuccess = rapor.contains('✅') || rapor.contains('Müjde!') || rapor.contains('📰');
                    Color raporRengi = Colors.black87;
                    if (isCrisis) raporRengi = Colors.red.shade700;
                    if (isSuccess) raporRengi = Colors.green.shade800;
                    if (rapor.contains('📰')) raporRengi = Colors.orange.shade800;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Text(rapor, style: TextStyle(color: raporRengi, fontWeight: (isCrisis || isSuccess) ? FontWeight.bold : FontWeight.normal)),
                    );
                  }),
                  const Divider(),
                ],
                if (_oyun.sponsorlukGelirRaporu.isNotEmpty) ...[
                  Text("Sponsorluk Gelirleri:", style: Theme.of(context).textTheme.titleMedium),
                  ..._oyun.sponsorlukGelirRaporu.map((rapor) => Text(rapor, style: const TextStyle(color: Colors.green))),
                  const Divider(),
                ],
                if (_oyun.sakatlananlarRaporu.isNotEmpty) ...[
                  Text("Yeni Sakatlıklar:", style: Theme.of(context).textTheme.titleMedium),
                  ..._oyun.sakatlananlarRaporu.map((rapor) => Text(rapor, style: const TextStyle(color: Colors.red))),
                  const Divider(),
                ],
                if (_oyun.iyilesenlerRaporu.isNotEmpty) ...[
                  Text("İyileşen Oyuncular:", style: Theme.of(context).textTheme.titleMedium),
                  ..._oyun.iyilesenlerRaporu.map((rapor) => Text("$rapor iyileşti.", style: const TextStyle(color: Colors.blue))),
                  const Divider(),
                ],
                if (noNews) const Text("Bu hafta önemli bir gelişme olmadı."),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Kapat")),
          ],
        );
      }
    );
  }

  Future<void> _showSeasonEndReportDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        // DÜZELTİLDİ: HaberTipi.Odul -> HaberTipi.odul
        final sezonunOdulleri = _oyun.tumHaberler.where((h) => h.tip == HaberTipi.odul && h.sezon == _oyun.mevcutSezon - 1).toList();
        return AlertDialog(
          title: Text("SEZON ${_oyun.mevcutSezon - 1} BİTTİ!"),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                if (sezonunOdulleri.isEmpty)
                  const Text("Bu sezon önemli bir başarı elde edilemedi."),
                ...sezonunOdulleri.map((haber) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.emoji_events, color: Colors.amber, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(haber.detay, style: const TextStyle(color: Colors.black87))),
                      ],
                    ),
                  );
                }),
              ]
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () { Navigator.of(context).pop(); setState(() {}); },
              child: const Text("Yeni Sezona Başla"),
            ),
          ],
        );
      }
    );
  }

  @override
// lib/main.dart İÇİNDEKİ build METODUNU BUNUNLA DEĞİŞTİR

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: _developerCheatMenu,
          child: Text(_oyun.ajans.ajansAdi)
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_oyun.gelenScoutRaporlari.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.mail_outline),
                    label: Text('Gelen Scout Raporları (${_oyun.gelenScoutRaporlari.length})'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, foregroundColor: Colors.white),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => GelenRaporlarEkrani(oyun: _oyun))).then((_) {
                        setState(() {});
                      });
                    },
                  ),
                ),
              if (_oyun.ajans.gelenTransferTeklifleri.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.swap_horiz),
                    label: Text('Gelen Transfer Teklifleri (${_oyun.ajans.gelenTransferTeklifleri.length})'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => TransferPazariEkrani(oyun: _oyun))).then((_) {
                        setState(() {});
                      });
                    },
                  ),
                ),
              if (_oyun.bekleyenMedyaOlaylari.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.mic),
                    label: Text('Basın Toplantısı Daveti (${_oyun.bekleyenMedyaOlaylari.length})'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade700, foregroundColor: Colors.white),
                    onPressed: _showMedyaOlayiDialog,
                  ),
                ),
              if (_oyun.bekleyenSponsorlukTeklifleri.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.monetization_on),
                    label: Text('Gelen Sponsorluk Teklifleri (${_oyun.bekleyenSponsorlukTeklifleri.length})'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600, foregroundColor: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SponsorlukFirsatlariEkrani(oyun: _oyun))
                      ).then((_) => setState(() {}));
                    },
                  ),
                ),

              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Text('Sezon: ${_oyun.mevcutSezon} | Hafta: ${_oyun.mevcutHafta}'),
                      const Divider(),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_buildInfoChip(Icons.account_balance_wallet, formatCurrency(_oyun.ajans.butce), Colors.green),_buildInfoChip(Icons.star, '${_oyun.ajans.sayginlik}', Colors.amber)],),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceAround,children: [_buildInfoChip(Icons.groups, formatFollowers(_oyun.ajans.takipciSayisi), Colors.blue),_buildInfoChip(Icons.bolt, '${_oyun.aksiyonPuani} AP', Colors.orange)],)
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              ElevatedButton.icon(
                icon: const Icon(Icons.newspaper),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => HaberlerEkrani(oyun: _oyun)));
                },
                label: const Text('Medya Merkezi'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey.shade700, foregroundColor: Colors.white),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.people_alt_outlined),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => SosyalMedyaEkrani(oyun: _oyun))).then((_) => setState(() {}));
                },
                label: const Text('Sosyal Medya'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.lightBlue, foregroundColor: Colors.white),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.public),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => LiglerEkrani(oyun: _oyun))).then((_) => setState((){}));
                },
                label: const Text('Dünya Ligleri'),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.visibility, color: Colors.white),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => RakipAjanslarEkrani(oyun: _oyun)));
                },
                label: const Text('Rakip Ajanslar'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
              ),
              const Divider(),
              ElevatedButton.icon(icon: const Icon(Icons.travel_explore), onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (context) => ScoutMerkeziEkrani(oyun: _oyun))).then((_) { setState(() {}); }); }, label: const Text('Scout Merkezi')),
              ElevatedButton.icon(
                icon: const Icon(Icons.apartment),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => OfisYonetimEkrani(oyun: _oyun,))).then((_) => setState((){}));
                },
                label: Text('Ofis Yönetimi (${_oyun.ajans.currentOffice.isim})'),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.people),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => OyuncularEkrani(oyun: _oyun,))).then((_) => setState((){}));
                },
                label: Text('Oyuncularım (${_oyun.ajans.oyuncular.length} / ${_oyun.ajans.maxOyuncuKapasitesi})'),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.support_agent),
                onPressed: () {
                   Navigator.push(context, MaterialPageRoute(builder: (context) => PersonelYonetimEkrani(oyun: _oyun,))).then((_) => setState((){}));
                },
                label: Text('Personel (${_oyun.ajans.personelListesi.length})'),
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _haftayiIlerle,
                child: const Text('Haftayı İlerle')
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Chip(
      avatar: Icon(icon, color: color, size: 20),
      label: Text(label),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}