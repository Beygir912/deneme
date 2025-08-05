import 'models/milli_takim.dart';
import 'package:ajans_final_test/models/karakter_ozelligi.dart';
import 'package:ajans_final_test/models/karakter_ozelligi.dart';

import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart' show rootBundle;
import 'package:collection/collection.dart';
import 'models/enums.dart';
import 'models/ajans.dart';
import 'models/olay.dart';
import 'models/dunya_olayi.dart';
import 'models/oyuncu.dart';
import 'models/personel.dart';
import 'models/sponsor.dart';
import 'models/ofis.dart';
import 'utils/formatters.dart';
import 'models/yasam_tarzi.dart';
import 'models/scout_gorevi.dart';
import 'models/transfer_teklifi.dart';
import 'models/kulup.dart';
import 'models/lig.dart';
import 'models/mac.dart';
import 'models/rakip_ajans.dart';
import 'models/haber.dart';
import 'models/kulup_pazarligi.dart';
import 'data/medya_veritabani.dart';
import 'models/medya_olayi.dart';
import 'data/sosyal_medya_veritabani.dart';
import 'models/sosyal_medya_yorumu.dart';

class KulisFaaliyeti {
  final Oyuncu oyuncu;
  final Kulup hedefKulup;
  final int basladigiToplamHafta;

  KulisFaaliyeti({
    required this.oyuncu,
    required this.hedefKulup,
    required this.basladigiToplamHafta
  });
}

const Map<Bolge, List<String>> adHavuzlari = {
  Bolge.turkiye: ["Ahmet", "Mehmet", "Mustafa", "Ali", "Hasan", "Hüseyin", "İbrahim", "Yusuf", "Emre", "Can", "Arda", "Burak", "Kerem", "Uğur", "Ozan"],
  Bolge.almanya: ["Hans", "Klaus", "Lars", "Sven", "Erik", "Peter", "Jürgen", "Thomas", "Daniel", "Michael", "Andreas"],
  Bolge.brezilya: ["Thiago", "Lucas", "Gabriel", "Mateo", "Neymar", "Ronaldo", "Kaka", "Roberto", "Marcelo", "Felipe"],
  Bolge.arjantin: ["Juan", "Carlos", "Diego", "Javier", "Luis", "Lionel", "Sergio", "Hector", "Gonzalo", "Angel"],
  Bolge.hollanda: ["Jan", "Kees", "Arjen", "Wesley", "Robin", "Dirk", "Ruud", "Frank", "Dennis", "Marco"],
  Bolge.fransa: ["Pierre", "Louis", "Zinedine", "Thierry", "Kylian", "Antoine", "Olivier", "Hugo", "Paul"],
  Bolge.ingiltere: ["John", "James", "David", "Harry", "Wayne", "Steven", "Frank", "Paul", "Michael", "Daniel"],
  Bolge.nijerya: ["Jay-Jay", "Nwankwo", "John", "Victor", "Ahmed", "Kelechi", "Alex", "Odion"],
  Bolge.ispanya: ["Juan", "Carlos", "David", "Sergio", "Andres", "Xavi", "Iker", "Fernando", "Raul"],
  Bolge.italya: ["Marco", "Luca", "Andrea", "Alessandro", "Francesco", "Gianluigi", "Paolo", "Fabio"],
};

const Map<Bolge, List<String>> soyadHavuzlari = {
  Bolge.turkiye: ["Yilmaz", "Kaya", "Demir", "Çelik", "Şahin", "Yildiz", "Yildirim", "Öztürk", "Aydin", "Özdemir", "Arslan", "Doğan", "Kiliç", "Çetin", "Koç"],
  Bolge.almanya: ["Müller", "Schmidt", "Schneider", "Fischer", "Weber", "Meyer", "Wagner", "Becker", "Schulz"],
  Bolge.brezilya: ["Silva", "Santos", "Pereira", "Alves", "Ferreira", "Lima", "Costa", "Gomes"],
  Bolge.arjantin: ["Gonzalez", "Rodriguez", "Gomez", "Fernandez", "Lopez", "Diaz", "Martinez", "Perez", "Sanchez"],
  Bolge.hollanda: ["Jansen", "De Vries", "Van den Berg", "Bakker", "Smit", "Meijer", "De Jong"],
  Bolge.fransa: ["Martin", "Bernard", "Dubois", "Thomas", "Robert", "Richard", "Petit", "Durand"],
  Bolge.ingiltere: ["Smith", "Jones", "Taylor", "Brown", "Williams", "Wilson", "Johnson", "Walker"],
  Bolge.nijerya: ["Okocha", "Kanu", "Mikel", "Musa", "Iheanacho", "Iwobi", "Ighalo"],
  Bolge.ispanya: ["Garcia", "Rodriguez", "Gonzalez", "Fernandez", "Lopez", "Martinez", "Sanchez", "Perez"],
  Bolge.italya: ["Rossi", "Ricci", "Russo", "Ferrari", "Esposito", "Bianchi", "Romano", "Gallo"],
};


class Oyun {
  late Ajans ajans;
  Random random = Random();
  int mevcutHafta = 1;
  int toplamGecenHafta = 1;
  late int toplamHafta;
  int mevcutSezon = 1;
  int aksiyonPuani = 3;
  final int maksAksiyonPuani = 3;
  List<Map<String, dynamic>> gelenScoutRaporlari = [];
  List<String> gorevBildirimleri = [];
  
  Map<String, List<Map<String, dynamic>>> tumSponsorMarkalari = {};
  List<SponsorlukAnlasmasi> bekleyenSponsorlukTeklifleri = [];
  Map<SponsorlukAnlasmasi, Oyuncu> teklifOyuncuEslesmesi = {};
  
  List<String> iyilesenlerRaporu = [];
  List<String> sakatlananlarRaporu = [];
  List<String> sponsorlukGelirRaporu = [];
  List<String> bitenSozlesmeRaporu = [];
  List<RakipAjans> rakipAjanslar = [];
  List<Haber> tumHaberler = [];
  List<Lig> ligler = [];
  Map<String, Kulup> tumKulupler = {};
  List<KulisFaaliyeti> aktifKulisFaaliyetleri = [];
  List<MedyaOlayi> bekleyenMedyaOlaylari = [];
  List<MilliTakim> milliTakimlar = [];
  List<SosyalMedyaYorumu> sosyalMedyaYorumlari = [];

  late Map<String, List<DinamikOlay>> _tumKrizler;
  DinamikOlay? tetiklenenDinamikOlay;
  
  late Map<String, List<DunyaOlayi>> _tumDunyaOlaylari;

  bool ilkScoutGoreviTamamlandiMi = false;

  bool get transferDonemiAktifMi {
    bool yazDonemi = mevcutHafta >= 1 && mevcutHafta <= 4;
    bool kisDonemi = mevcutHafta >= 19 && mevcutHafta <= 22;
    return yazDonemi || kisDonemi;
  }

  Oyun._(); 

  static Future<Oyun> create() async {
    var oyun = Oyun._();
    await oyun._initialize();
    return oyun;
  }

  Future<void> _initialize() async {
    ajans = Ajans(ajansAdi: "Yükselen Yildizlar Menajerlik");
    await _ligleriVeKulupleriBaslat();
    await _oyunculariDagit();
    _rakipAjanslariBaslat();
    await _krizleriYukle();
    await _dunyaOlaylariniYukle();
    _milliTakimlariBaslat();
    await _yukleSponsorMarkalari();
  }
  
  void sponsorluguKabulEt(SponsorlukAnlasmasi anlasma) {
    final oyuncu = teklifOyuncuEslesmesi[anlasma];
    if (oyuncu == null) return; 

    anlasma.baslangicSezonu = mevcutSezon;
    oyuncu.aktifSponsorluklar.add(anlasma);
    bekleyenSponsorlukTeklifleri.remove(anlasma);
    teklifOyuncuEslesmesi.remove(anlasma);
    _yorumUret('SPONSORLUK_ANLASMASI', oyuncu: oyuncu, anlasma: anlasma);
  }

  void _rakipIliskiGuncelle(String rakipAjansAdi, int puan) {
    if (!ajans.rakipAjansIliskileri.containsKey(rakipAjansAdi)) {
      ajans.rakipAjansIliskileri[rakipAjansAdi] = 0;
    }
    ajans.rakipAjansIliskileri[rakipAjansAdi] = (ajans.rakipAjansIliskileri[rakipAjansAdi]! + puan).clamp(-100, 100);
  }

  Map<String, dynamic> rakipOyuncuDurumunuSor(Oyuncu hedefOyuncu, RakipAjans rakipAjans) {
    aksiyonPuani--;

    double oyuncuIstekPuani = 50.0;
    oyuncuIstekPuani += (ajans.sayginlik - rakipAjans.sayginlik) * 0.5;
    oyuncuIstekPuani += (ajans.bolgeHakimiyeti[hedefOyuncu.ulke] ?? 0) * 0.3;
    oyuncuIstekPuani -= hedefOyuncu.sadakat * 0.4;
    if (hedefOyuncu.gorunurKarakter.contains(KarakterOzelligi.hirsli)) {
      oyuncuIstekPuani += 15;
    }
    if (hedefOyuncu.gorunurKarakter.contains(KarakterOzelligi.sadik)) {
      oyuncuIstekPuani -= 25;
    }
    bool oyuncuIstekli = oyuncuIstekPuani.clamp(5, 95) > 50;

    final iliski = ajans.rakipAjansIliskileri[rakipAjans.ajansAdi] ?? 0;
    double ajansIstekPuani = 40.0; 
    
    ajansIstekPuani += (ajans.sayginlik - rakipAjans.sayginlik) * 1.5; 
    ajansIstekPuani += iliski * 0.5;

    if (rakipAjans.profil == YapayZekaProfili.agresif) ajansIstekPuani += 10;
    if (rakipAjans.profil == YapayZekaProfili.yildizOdakli && hedefOyuncu.genelGuc < 80) ajansIstekPuani += 10;
    
    bool ajansIstekli = ajansIstekPuani.clamp(0, 100) > 50;
    
    _rakipIliskiGuncelle(rakipAjans.ajansAdi, -2);

    if (ajansIstekli && oyuncuIstekli) {
      double fiyatCarpani = 1.2 - (iliski / 200);
      int istenenFiyat = (hedefOyuncu.piyasaDegeri * fiyatCarpani).round();
      return {"message": "Görünüşe göre herkes bu işe sicak bakiyor. ${rakipAjans.ajansAdi}, ${formatCurrency(istenenFiyat)} civarinda bir teklifle masaya oturmaya hazir.", "pazarligaAcik": true, "istenen_fiyat": istenenFiyat};
    } 
    else if (ajansIstekli && !oyuncuIstekli) {
      return {"message": "${rakipAjans.ajansAdi} kâr elde etmeye hevesli görünüyor ama ${hedefOyuncu.isim} ajansindan ayrilmaya pek niyetli değil. Onu ikna etmek zor olacak.", "pazarligaAcik": true, "istenen_fiyat": (hedefOyuncu.piyasaDegeri * 1.5).round()};
    }
    else if (!ajansIstekli && oyuncuIstekli) {
      _rakipIliskiGuncelle(rakipAjans.ajansAdi, -3);
      return {"message": "${rakipAjans.ajansAdi} seninle masaya oturmayi reddetti. Belki de ajansini yeterince saygin buluyorlar veya aranizdaki ilişki kötü. (İlişki -3)", "pazarligaAcik": false, "istenen_fiyat": null};
    }
    else { 
       _rakipIliskiGuncelle(rakipAjans.ajansAdi, -5);
      return {"message": "Bu kapi şimdilik kapali. Ne ajans oyuncuyu satmaya niyetli ne de oyuncu ayrilmayi düşünüyor. (İlişki -5)", "pazarligaAcik": false, "istenen_fiyat": null};
    }
  }

  Map<String, dynamic> rakipAjansaTeklifSun({
    required Oyuncu hedefOyuncu,
    required RakipAjans rakipAjans,
    required int nakitTeklifi,
    required double sonrakiSatisPayi,
    Oyuncu? takasOyuncusu,
  }) {
    if (ajans.butce < nakitTeklifi) {
      return {"success": false, "message": "Bu teklifi yapmak için yeterli bütçen yok!"};
    }

    aksiyonPuani--;

    double teklifDegeri = nakitTeklifi.toDouble();
    if (takasOyuncusu != null) {
      teklifDegeri += takasOyuncusu.piyasaDegeri * 0.8;
    }
    teklifDegeri += (hedefOyuncu.piyasaDegeri * (sonrakiSatisPayi / 100) * 0.5);

    final iliski = ajans.rakipAjansIliskileri[rakipAjans.ajansAdi] ?? 0;
    
    double beklentiCarpani = 1.2 - (iliski / 200);
    int beklentiDegeri = (hedefOyuncu.piyasaDegeri * beklentiCarpani).round();

    double basariOrani = teklifDegeri / beklentiDegeri;
    
    if (ajans.sayginlik < rakipAjans.sayginlik) {
      basariOrani -= (rakipAjans.sayginlik - ajans.sayginlik) / 100.0;
    }

    if (rakipAjans.profil == YapayZekaProfili.agresif) basariOrani -= 0.1;
    
    double zar = random.nextDouble();

    if (zar < basariOrani.clamp(0.05, 0.95)) {
      _rakipIliskiGuncelle(rakipAjans.ajansAdi, 10);
      ajans.butce -= nakitTeklifi;
      rakipAjans.butce += nakitTeklifi;
      rakipAjans.oyuncular.remove(hedefOyuncu);
      ajans.oyuncuImzala(hedefOyuncu);
      if (takasOyuncusu != null) {
        ajans.oyuncular.remove(takasOyuncusu);
        rakipAjans.oyuncular.add(takasOyuncusu);
      }
      return {"success": true, "message": "ANLAŞMA TAMAM! ${rakipAjans.ajansAdi} teklifini kabul etti. ${hedefOyuncu.isim} artik senin oyuncun! (İlişki +10)"};
    } else {
      _rakipIliskiGuncelle(rakipAjans.ajansAdi, -5);
      return {"success": false, "message": "Teklifin reddedildi. ${rakipAjans.ajansAdi} daha iyi şartlar bekliyor veya seninle iş yapmak istemiyor. (İlişki -5)"};
    }
  }
  
  Future<void> _yukleSponsorMarkalari() async {
    try {
      final String response = await rootBundle.loadString('assets/sponsor_markalari.json');
      final Map<String, dynamic> data = json.decode(response);
      tumSponsorMarkalari = data.map((key, value) {
        return MapEntry(key, List<Map<String, dynamic>>.from(value));
      });
    } catch (e) {
      print("Sponsor markalari yüklenirken hata: $e");
    }
  }

  void _yeniSponsorlukFirsatlariniKontrolEt() {
    if (tumSponsorMarkalari.isEmpty) return;
    
    List<Oyuncu> uygunOyuncular = ajans.oyuncular.where((p) => p.kulup != null).toList();

    for (var oyuncu in uygunOyuncular) {
      if (teklifOyuncuEslesmesi.values.any((o) => o == oyuncu)) continue;

      final bolge = oyuncu.ulke;
      final hakimiyet = ajans.bolgeHakimiyeti[bolge] ?? 0;
      
      double sans = 2.0 + (hakimiyet * 0.1) + (oyuncu.populerite * 0.07);

      final finansDanismani = ajans.personelListesi.whereType<FinansDanismani>().firstOrNull;
      if (finansDanismani != null) {
        sans += finansDanismani.pazarlikGucu / 10.0;
      }
      
      final sosyalMedyaMng = ajans.personelListesi.whereType<SosyalMedyaMenajeri>().firstOrNull;
      if(sosyalMedyaMng != null){
        sans += sosyalMedyaMng.trendTakibi / 15.0;
      }

      if (oyuncu.gorunurKarakter.contains(KarakterOzelligi.medyaDostu)) {
        sans += 5.0;
      }

      if (random.nextDouble() * 100 < sans.clamp(1.0, 50.0)) {
        String ulkeAnahtari = bolge.toString().split('.').last;
        if (!tumSponsorMarkalari.containsKey(ulkeAnahtari)) continue;
        
        int ulasilabilirSeviye = (hakimiyet > 60) ? 3 : (hakimiyet > 30) ? 2 : 1;
        var uygunMarkalar = tumSponsorMarkalari[ulkeAnahtari]!.where((m) => m['seviye'] <= ulasilabilirSeviye).toList();
        
        if (uygunMarkalar.isEmpty) continue;
        
        var marka = uygunMarkalar[random.nextInt(uygunMarkalar.length)];
        double minTeklif = (marka['min_teklif'] as int).toDouble();
        double maxTeklif = (marka['max_teklif'] as int).toDouble();
        
        double teklifEdilenUcret = minTeklif + random.nextDouble() * (maxTeklif - minTeklif);
        teklifEdilenUcret *= (1 + (oyuncu.populerite / 200)); 
        
        var yeniTeklif = SponsorlukAnlasmasi(
          markaAdi: marka['ad'],
          sektor: marka['sektor'],
          ulke: bolge,
          seviye: marka['seviye'],
          yillikUcret: teklifEdilenUcret.roundToDouble(),
          sure: random.nextInt(3) + 1,
          ajansKomisyonu: 15.0,
        );
        
        bekleyenSponsorlukTeklifleri.add(yeniTeklif); 
        teklifOyuncuEslesmesi[yeniTeklif] = oyuncu;
        gorevBildirimleri.add("✅ Sponsorluk Firsati: ${oyuncu.isim} için ${marka['ad']} firmasindan yeni bir teklif geldi!");
      }
    }
  }

  void _yeniSponsorlukOdemeleriniYap() {
    sponsorlukGelirRaporu.clear();
    for (var oyuncu in ajans.oyuncular) {
      oyuncu.aktifSponsorluklar.removeWhere((anlasma) {
        if (anlasma.baslangicSezonu != null) {
          int gecenSezon = mevcutSezon - anlasma.baslangicSezonu!;
          if (gecenSezon >= anlasma.sure) return true;
        }
        return false;
      });
      for (var anlasma in oyuncu.aktifSponsorluklar) {
        double ajansKomisyonu = anlasma.yillikUcret * (anlasma.ajansKomisyonu / 100.0);
        ajans.butce += ajansKomisyonu.round();
        sponsorlukGelirRaporu.add("${oyuncu.isim} (${anlasma.markaAdi}): Ajans Komisyonu +${formatCurrency(ajansKomisyonu.round())}");
      }
    }
  }

  void _medyaOlaylariniKontrolEt() {
    if (bekleyenMedyaOlaylari.isNotEmpty) return;
    if (ajans.gelenTransferTeklifleri.isNotEmpty) {
      if (random.nextInt(100) < 30) {
        final teklif = ajans.gelenTransferTeklifleri.firstOrNull;
        if (teklif != null) {
          final medyaOlayi = transferDedikodusuSablonu(teklif.oyuncu, teklif.teklifYapanKulup);
          bekleyenMedyaOlaylari.add(medyaOlayi);
          gorevBildirimleri.add("📰 Basin, ${teklif.oyuncu.isim}'in transfer dedikodulari hakkinda bir toplanti talep ediyor!");
        }
      }
    }
  }

  void hileHakimiyetArtir(Bolge ulke, int miktar) {
    if (ajans.bolgeHakimiyeti.containsKey(ulke)) {
      ajans.bolgeHakimiyeti[ulke] = (ajans.bolgeHakimiyeti[ulke]! + miktar).clamp(0, 100);
    }
  }

  void hileIliskiAyarla(String kulupAdi, int miktar) {
    ajans.iliskiGelistir(kulupAdi, miktar);
  }

  Map<String, dynamic> personelIseAl(Personel yeniPersonel) {
    if (aksiyonPuani < 1) {
      return {"success": false, "message": "Yeterli Aksiyon Puani (AP) yok!"};
    }

    String? hataMesaji;
    
    if (yeniPersonel is Scout && ajans.mevcutScoutSayisi >= ajans.maxScoutSlotlari) {
      hataMesaji = "Ofisinde daha fazla Scout için yer yok!";
    } else if (yeniPersonel is FinansDanismani && ajans.mevcutFinansDanismaniSayisi >= ajans.maxFinansDanismaniSlotlari) {
      hataMesaji = "Ofisinde daha fazla Finans Danişmani için yer yok!";
    } else if (yeniPersonel is HalklaIliskilerUzmani && ajans.mevcutHalklaIliskilerSayisi >= ajans.maxHalklaIliskilerSlotlari) {
      hataMesaji = "Ofisinde daha fazla Halkla İlişkiler Uzmani için yer yok!";
    } else if (yeniPersonel is Avukat && ajans.mevcutAvukatSayisi >= ajans.maxAvukatSlotlari) {
      hataMesaji = "Ofisinde daha fazla Avukat için yer yok!";
    } else if (yeniPersonel is SosyalMedyaMenajeri && ajans.mevcutSosyalMedyaSayisi >= ajans.maxSosyalMedyaSlotlari) {
      hataMesaji = "Ofisinde daha fazla Sosyal Medya Menajeri için yer yok!";
    }

    if (hataMesaji != null) {
      return {"success": false, "message": "$hataMesaji Ofisini yükseltmelisin."};
    }
    
    aksiyonPuani--;
    ajans.personelIseAl(yeniPersonel);
    return {"success": true, "message": "${yeniPersonel.isim} işe alindi. (-1 AP)"};
  }
  
  Map<String, dynamic> kulisFaaliyetiBaslat(Oyuncu oyuncu, Kulup hedefKulup) {
    if (oyuncu.kulup == hedefKulup.isim) { return {"success": false, "message": "${oyuncu.isim} zaten ${hedefKulup.isim} Takiminda oynuyor!"}; }
    if (aktifKulisFaaliyetleri.any((f) => f.oyuncu == oyuncu && f.hedefKulup == hedefKulup)) { return {"success": false, "message": "${hedefKulup.isim} ile ${oyuncu.isim} hakkinda zaten görüşülüyor."}; }
    final yeniFaaliyet = KulisFaaliyeti(oyuncu: oyuncu, hedefKulup: hedefKulup, basladigiToplamHafta: toplamGecenHafta);
    aktifKulisFaaliyetleri.add(yeniFaaliyet);
    ajans.iliskiGelistir(hedefKulup.isim, 1);
    return {"success": true, "message": "${hedefKulup.isim} kulübüne ${oyuncu.isim} hakkinda bir fisilti gönderildi. Gelişmeler için beklemede kal. (İlişki +1)"};
  }
  
  Map<String, dynamic> kulupPazarliginiYurut(KulupPazarligi pazarlik) {
    if (aksiyonPuani < 1) { return {"sonuc": "basarisiz", "message": "Yeterli Aksiyon Puani (AP) yok!"}; }
    aksiyonPuani--;

    pazarlik.sansiHesapla();
    double sans = pazarlik.kabulEtmeSansi;

    final oyuncu = pazarlik.oyuncu;
    
    double hirsEtkisi = (oyuncu.kisilik.hirs - 10) * -1.0; 
    double sadakatEtkisi = (oyuncu.kisilik.sadakat - 10) * 1.5; 

    sans += hirsEtkisi + sadakatEtkisi;

    final avukat = ajans.personelListesi.whereType<Avukat>().firstOrNull;
    if (avukat != null) {
      sans += avukat.sozlesmeHukuku / 10;
    }
    
    final finansDanismani = ajans.personelListesi.whereType<FinansDanismani>().firstOrNull;
    if (finansDanismani != null) {
        sans += finansDanismani.pazarlikGucu / 15;
    }

    sans = sans.clamp(5, 95);

    double zar = random.nextDouble() * 100;
    double cokmeSansi = (60 - sans - (oyuncu.kisilik.hirs / 2)).clamp(0, 50) / 2.5; 
    
    if (zar < sans) {
      pazarlik.pazarligiKabulEttir(); 
      ajans.iliskiGelistir(pazarlik.hedefKulup.isim, 3);
      return {"sonuc": "kabul", "message": "${pazarlik.hedefKulup.isim} karşi teklifini kabul etti! (İlişki +3)"};
    } else if (zar < sans + cokmeSansi) {
      ajans.iliskiGelistir(pazarlik.hedefKulup.isim, -10);
      ajans.gelenTransferTeklifleri.removeWhere((t) => t.oyuncu == pazarlik.oyuncu && t.teklifYapanKulup == pazarlik.hedefKulup.isim);
      if(oyuncu.kisilik.hirs > 15) {
        oyuncu.moral = (oyuncu.moral - 20).clamp(0, 100);
        return {"sonuc": "coktu", "message": "Teklifin çok agresif bulundu! ${pazarlik.hedefKulup.isim} masadan kalkti. Oyuncun bu duruma çok sinirlendi! (İlişki -10, Oyuncu Morali -20)"};
      }
      return {"sonuc": "coktu", "message": "Teklifin çok agresif bulundu! ${pazarlik.hedefKulup.isim} masadan kalkti. (İlişki -10)"};
    } else {
      ajans.iliskiGelistir(pazarlik.hedefKulup.isim, -1);
      return {"sonuc": "red", "message": "${pazarlik.hedefKulup.isim} karşi teklifini reddetti. Daha makul bir teklif dene. (İlişki -1)"};
    }
  }

  Map<String, dynamic> transferiTamamla(KulupPazarligi anlasma) {
    final oyuncu = anlasma.oyuncu;
    final hedefKulup = anlasma.hedefKulup;
    final eskiKulupAdi = oyuncu.kulup;
    final Kulup? eskiKulup = eskiKulupAdi != null ? tumKulupler[eskiKulupAdi] : null;

    int sayginlikArtisi = 0;
    int transferDegeri = anlasma.serbestOyuncuMu ? anlasma.anlasma_ImzaParasi : anlasma.anlasma_TransferBedeli;
    
    sayginlikArtisi += (1 + (transferDegeri / 10000000)).floor().clamp(1, 8);
    if (oyuncu.potansiyel > 80) sayginlikArtisi += 2;
    
    int hedefKulupIliskiDegisimi = 0;
    int eskiKulupIliskiDegisimi = 0;

    double degerFarkiOrani = transferDegeri > 0 ? transferDegeri / oyuncu.piyasaDegeri : 1.0;
    if (degerFarkiOrani < 0.9) {
      hedefKulupIliskiDegisimi = 10;
    } else if (degerFarkiOrani < 1.1) {
      hedefKulupIliskiDegisimi = 5;
    } else {
      hedefKulupIliskiDegisimi = -2;
    }

    if (eskiKulup != null) {
      if (degerFarkiOrani > 1.2) {
        eskiKulupIliskiDegisimi = 10;
      } else if (degerFarkiOrani > 1.0) {
        eskiKulupIliskiDegisimi = 5;
      } else {
        eskiKulupIliskiDegisimi = -5;
      }
    }

    if (hedefKulup.itibar > (eskiKulup?.itibar ?? 0)) {
      oyuncu.moral = (oyuncu.moral + 20).clamp(0, 100);
      oyuncu.sadakat = (oyuncu.sadakat + 5).clamp(0, 100);
    } else {
      oyuncu.moral = (oyuncu.moral - 10).clamp(0, 100);
      if(oyuncu.kisilik.hirs > 14) {
        oyuncu.sadakat = (oyuncu.sadakat - 15).clamp(0, 100);
        sayginlikArtisi -= 2;
      }
    }

    if(eskiKulupAdi != null) {
      oyuncu.kariyerGecmisi.add(KariyerGecmisi(sezon: mevcutSezon, kulupAdi: eskiKulupAdi, macSayisi: oyuncu.sezonlukMacSayisi, golSayisi: oyuncu.sezonlukGol, asistSayisi: oyuncu.sezonlukAsist));
    }
    
    oyuncu.kulup = hedefKulup.isim;
    oyuncu.maas = anlasma.anlasma_Maas;
    oyuncu.kalanSozlesmeSuresiHafta = anlasma.anlasma_KontratSuresi * 52;
    oyuncu.takimRolu = anlasma.anlasma_Rol;
    oyuncu.sezonlukIstatistikleriSifirla();
    
    int kazanilanKomisyon = (transferDegeri * (anlasma.anlasma_KomisyonYuzdesi / 100.0)).round();
    ajans.butce += kazanilanKomisyon;
    ajans.sayginlik = (ajans.sayginlik + sayginlikArtisi).clamp(0, 100);
    
    ajans.iliskiGelistir(hedefKulup.isim, hedefKulupIliskiDegisimi);
    if(eskiKulup != null) ajans.iliskiGelistir(eskiKulup.isim, eskiKulupIliskiDegisimi);

    ajans.gelenTransferTeklifleri.removeWhere((t) => t.oyuncu == oyuncu && t.teklifYapanKulup == hedefKulup.isim);
    
    String haberDetayi = anlasma.serbestOyuncuMu
      ? "${oyuncu.isim}, serbest oyuncu olarak ${formatCurrency(transferDegeri)} imza parasiyla ${hedefKulup.isim}'e katildi!"
      : "${oyuncu.isim}, ${formatCurrency(transferDegeri)} bedelle ${eskiKulupAdi}'dan ${hedefKulup.isim}'e transfer oldu!";

    tumHaberler.insert(0, Haber(
      tip: transferDegeri > 20000000 ? HaberTipi.buyukTransfer : HaberTipi.normalTransfer, 
      baslik: "TRANSFER TAMAMLANDI!", 
      detay: haberDetayi, 
      hafta: mevcutHafta, 
      sezon: mevcutSezon
    ));
    _yorumUret('TRANSFER_BASARILI', oyuncu: oyuncu);
    
    return {
      "success": true, 
      "message": "Anlaşma imzalandi! Komisyon: ${formatCurrency(kazanilanKomisyon)}. (Sayginlik +$sayginlikArtisi)"
    };
  }

  Future<void> _ligleriVeKulupleriBaslat() async {
    final String response = await rootBundle.loadString('assets/kulupler.json');
    final List<dynamic> data = json.decode(response);
    final kulupVeritabani = data.map((jsonKulup) => Kulup.fromJson(jsonKulup)).toList();

    for (var kulup in kulupVeritabani) {
      tumKulupler[kulup.isim] = kulup;
    }
    Map<String, List<Kulup>> gruplanmisKulupler = {};
    for (var kulup in tumKulupler.values) {
      if (!gruplanmisKulupler.containsKey(kulup.lig)) {
        gruplanmisKulupler[kulup.lig] = [];
      }
      gruplanmisKulupler[kulup.lig]!.add(kulup);
    }
    
    gruplanmisKulupler.forEach((ligAdi, kulupListesi) {
      final yeniLig = Lig(isim: ligAdi, kulupler: kulupListesi);
      ligler.add(yeniLig);
    });

    toplamHafta = 38;
  }
  
  Future<void> _oyunculariDagit() async {
    final String response = await rootBundle.loadString('assets/oyuncular.json');
    final List<dynamic> data = json.decode(response);
    final oyuncuVeritabani = data.map((jsonOyuncu) => Oyuncu.fromJson(jsonOyuncu)).toList();

    for (var oyuncu in oyuncuVeritabani) {
      _piyasaDegeriHesapla(oyuncu);
      
      if (oyuncu.kulup != null && tumKulupler.containsKey(oyuncu.kulup)) {
        tumKulupler[oyuncu.kulup!]!.oyuncular.add(oyuncu);
      }
    }
  }

  void _piyasaDegeriHesapla(Oyuncu oyuncu) {
    int yasFaktoru = (30 - oyuncu.yas).clamp(5, 15);
    int potansiyelFaktoru = (oyuncu.potansiyel - oyuncu.genelGuc).clamp(0, 20);
    int deger = (oyuncu.genelGuc * oyuncu.genelGuc * 1000) + (potansiyelFaktoru * 200000) + (yasFaktoru * 50000);
    oyuncu.piyasaDegeri = (deger / 1000).round() * 1000;
  }

  void _rakipAjanslariBaslat() {
    rakipAjanslar = [
      RakipAjans(ajansAdi: "Mendes Corporation", sayginlik: 85, butce: 5000000, profil: YapayZekaProfili.yildizOdakli),
      RakipAjans(ajansAdi: "Stellar Group", sayginlik: 70, butce: 2000000, profil: YapayZekaProfili.agresif),
      RakipAjans(ajansAdi: "Football Talents", sayginlik: 60, butce: 1000000, profil: YapayZekaProfili.gencAvcisi),
      RakipAjans(ajansAdi: "Pro-Sport Menajerlik", sayginlik: 50, butce: 750000, profil: YapayZekaProfili.dengeli),
    ];

    final tumOyuncuHavuzu = tumKulupler.values.expand((kulup) => kulup.oyuncular).toList();
    tumOyuncuHavuzu.shuffle(random);

    for (var rakip in rakipAjanslar) {
      ajans.rakipAjansIliskileri[rakip.ajansAdi] = 0;
      int oyuncuSayisi = 2 + random.nextInt(3);
      List<Oyuncu> secilecekOyuncular;

      switch (rakip.profil) {
        case YapayZekaProfili.yildizOdakli:
          secilecekOyuncular = tumOyuncuHavuzu.where((p) => p.genelGuc > 80).toList();
          break;
        case YapayZekaProfili.gencAvcisi:
          secilecekOyuncular = tumOyuncuHavuzu.where((p) => p.yas < 21 && p.potansiyel > 80).toList();
          break;
        default:
          secilecekOyuncular = tumOyuncuHavuzu;
      }
      
      secilecekOyuncular.shuffle(random);

      if (secilecekOyuncular.length < oyuncuSayisi) {
        var kalanOyuncular = tumOyuncuHavuzu.where((p) => !secilecekOyuncular.contains(p)).toList();
        kalanOyuncular.shuffle(random);
        secilecekOyuncular.addAll(kalanOyuncular.take(oyuncuSayisi - secilecekOyuncular.length));
      }

      var secilenler = secilecekOyuncular.take(oyuncuSayisi).toList();
      rakip.oyuncular.addAll(secilenler);
      tumOyuncuHavuzu.removeWhere((p) => secilenler.contains(p));
    }
  }

  void _milliTakimlariBaslat() {
    milliTakimlar = [
      MilliTakim(ulke: Bolge.brezilya, isim: "Brezilya Milli Takimi", itibar: 94, teknikDirektorProfili: TeknikDirektorProfili.dengeli),
      MilliTakim(ulke: Bolge.almanya, isim: "Almanya Milli Takimi", itibar: 92, teknikDirektorProfili: TeknikDirektorProfili.tecrubeOdakli),
      MilliTakim(ulke: Bolge.fransa, isim: "Fransa Milli Takimi", itibar: 93, teknikDirektorProfili: TeknikDirektorProfili.gencOdakli),
      MilliTakim(ulke: Bolge.ingiltere, isim: "İngiltere Milli Takimi", itibar: 89, teknikDirektorProfili: TeknikDirektorProfili.formaGore),
      MilliTakim(ulke: Bolge.ispanya, isim: "İspanya Milli Takimi", itibar: 88, teknikDirektorProfili: TeknikDirektorProfili.dengeli),
      MilliTakim(ulke: Bolge.italya, isim: "İtalya Milli Takimi", itibar: 87, teknikDirektorProfili: TeknikDirektorProfili.tecrubeOdakli),
      MilliTakim(ulke: Bolge.hollanda, isim: "Hollanda Milli Takimi", itibar: 85, teknikDirektorProfili: TeknikDirektorProfili.gencOdakli),
      MilliTakim(ulke: Bolge.turkiye, isim: "Türkiye Milli Takimi", itibar: 80, teknikDirektorProfili: TeknikDirektorProfili.formaGore),
      MilliTakim(ulke: Bolge.arjantin, isim: "Arjantin Milli Takimi", itibar: 90, teknikDirektorProfili: TeknikDirektorProfili.dengeli),
      MilliTakim(ulke: Bolge.nijerya, isim: "Nijerya Milli Takimi", itibar: 78, teknikDirektorProfili: TeknikDirektorProfili.dengeli),
    ];
  }

  void _milliTakimKadroGuncelle() {
    if ((toplamGecenHafta - 1) % 10 != 0 || toplamGecenHafta == 1) return;

    gorevBildirimleri.add("📣 Milli Takim kadrolari açiklaniyor!");

    final tumOyuncular = [...ajans.oyuncular, ...rakipAjanslar.expand((ajans) => ajans.oyuncular)];

    for (var milliTakim in milliTakimlar) {
      int minimumGucSarti = (milliTakim.itibar - 20).clamp(55, 100);

      var adayOyuncular = tumOyuncular.where((p) => 
          p.ulke == milliTakim.ulke && 
          !p.sakatMi && 
          p.genelGuc >= minimumGucSarti
      ).toList();
      
      if (adayOyuncular.isEmpty) continue;

      adayOyuncular.sort((a, b) {
        double puanA = a.genelGuc * 1.5 + a.populerite * 0.8 + (tumKulupler[a.kulup]?.itibar ?? 50) * 0.5;
        double puanB = b.genelGuc * 1.5 + b.populerite * 0.8 + (tumKulupler[b.kulup]?.itibar ?? 50) * 0.5;
        return puanB.compareTo(puanA); 
      });

      int kadroBuyuklugu = 23; 
      var secilenler = adayOyuncular.take(kadroBuyuklugu).toList();
      
      for (var oyuncu in secilenler) {
        oyuncu.milliMacSayisi++;
        if (random.nextDouble() < 0.15) { 
          oyuncu.milliGolSayisi++;
          oyuncu.populerite = (oyuncu.populerite + 5).clamp(0.0, 100.0);
          oyuncu.piyasaDegeri = (oyuncu.piyasaDegeri * 1.05).round();
        }
        
        if(ajans.oyuncular.contains(oyuncu)) {
          gorevBildirimleri.add("✅ ${oyuncu.isim}, ${milliTakim.isim}'ne seçildi! (Min. Güç: $minimumGucSarti)");
          _yorumUret('MILLI_TAKIMA_SECILDI', oyuncu: oyuncu);
        }
      }
    }
  }

  void _yorumUret(String sablonAnahtari, {Oyuncu? oyuncu, SponsorlukAnlasmasi? anlasma}) {
    if (!sosyalMedyaSablonlari.containsKey(sablonAnahtari) || sosyalMedyaSablonlari[sablonAnahtari]!.isEmpty) {
      return;
    }
    
    final sablonListesi = sosyalMedyaSablonlari[sablonAnahtari]!;
    final sablon = sablonListesi[random.nextInt(sablonListesi.length)];

    String metin = sablon.metin;

    if (oyuncu != null) {
      metin = metin
        .replaceAll('{OYUNCU_ISIM}', oyuncu.isim)
        .replaceAll('{KULUP_ISIM}', oyuncu.kulup ?? 'Kulüpsüz');
    }
    if (anlasma != null) {
      metin = metin.replaceAll('{MARKA_ISIM}', anlasma.markaAdi);
    }
    
    metin = metin.replaceAll('{AJANS_ISIM}', ajans.ajansAdi);

    final yeniYorum = SosyalMedyaYorumu(
      yazar: sablon.yazar,
      yazarHesap: sablon.yazarHesap,
      metin: metin,
      tip: sablon.tip,
      hafta: mevcutHafta,
      sezon: mevcutSezon,
    );

    sosyalMedyaYorumlari.insert(0, yeniYorum);
    if (sosyalMedyaYorumlari.length > 50) {
      sosyalMedyaYorumlari.removeLast();
    }
  }
  
  void _sosyalMedyayiGuncelle() {
    for (var lig in ligler) {
      final buHaftakiMaclar = lig.fikstur.where((m) => m.hafta == mevcutHafta && m.oynandiMi);
      for (var mac in buHaftakiMaclar) {
        final macKatilanlar = ajans.oyuncular.where((p) => p.kulup == mac.evSahibi.isim || p.kulup == mac.deplasmanTakimi.isim);
        for (var oyuncu in macKatilanlar) {
          if (oyuncu.sezonlukGol > 0 && random.nextInt(100) < 30) {
             _yorumUret('IYI_PERFORMANS', oyuncu: oyuncu);
             break; 
          } else if (random.nextInt(100) < 15) {
             _yorumUret('KOTU_PERFORMANS', oyuncu: oyuncu);
             break;
          }
        }
      }
    }
  }
  
  void haftayiIlerle() {
    if (mevcutHafta >= toplamHafta) {
      sezonuBitir();
      return;
    }
    
    tetiklenenDinamikOlay = null; 
    
    iyilesenlerRaporu.clear();
    sakatlananlarRaporu.clear();
    sponsorlukGelirRaporu.clear();
    bitenSozlesmeRaporu.clear();
    gelenScoutRaporlari.clear();
    gorevBildirimleri.clear();

    if (mevcutHafta == 1 || mevcutHafta == 19) {
      gorevBildirimleri.add("🗓️ Transfer dönemi başladi!");
    }
    if (mevcutHafta == 4 || mevcutHafta == 22) {
      gorevBildirimleri.add("🗓️ Transfer dönemi sona eriyor!");
    }

    _maclariSimuleEt(mevcutHafta);
    _milliTakimKadroGuncelle();
    _sosyalMedyayiGuncelle();
    _rakipAjanslariSimuleEt();
    _scoutGorevleriniGuncelle();
    _kulisFaaliyetleriniKontrolEt();
    _transferTeklifiOlustur();
    _yeniSponsorlukFirsatlariniKontrolEt();
    _oyuncuDurumlariniGuncelle();
    _sozlesmeleriYonet();
    _oyuncuTalepleriniKontrolEt();
    _medyaOlaylariniKontrolEt();

    if (random.nextDouble() < 0.35) {
      _dinamikOlayTetikle();
    }
    
    if (random.nextDouble() < 0.15) {
      _dunyaOlaylariniTetikle();
    }

    mevcutHafta++;
    toplamGecenHafta++;
    aksiyonPuani = maksAksiyonPuani;
  }

  Future<void> _krizleriYukle() async {
    final String response = await rootBundle.loadString('assets/krizler.json');
    final Map<String, dynamic> data = json.decode(response);

    _tumKrizler = {};
    data.forEach((seviye, krizListesi) {
      var olaylar = (krizListesi as List)
          .map((krizJson) => DinamikOlay.fromJson(krizJson))
          .toList();
      _tumKrizler[seviye] = olaylar;
    });
  }
  
  Future<void> _dunyaOlaylariniYukle() async {
    try {
      final String response = await rootBundle.loadString('assets/dunya_olaylari.json');
      final Map<String, dynamic> data = json.decode(response);

      _tumDunyaOlaylari = {};
      data.forEach((kategori, olayListesi) {
        var olaylar = (olayListesi as List)
            .map((olayJson) => DunyaOlayi.fromJson(olayJson))
            .toList();
        _tumDunyaOlaylari[kategori] = olaylar;
      });
    } catch (e) {
      print("Dunya olaylari yüklenirken hata oluştu: $e");
      _tumDunyaOlaylari = {};
    }
  }

  void _dunyaOlaylariniTetikle() {
    if (_tumDunyaOlaylari.isEmpty) return;

    final olayHavuzu = _tumDunyaOlaylari.values.expand((olaylar) => olaylar).toList();
    olayHavuzu.shuffle(random);

    for (var olay in olayHavuzu) {
      final sartlar = olay.sartlar;
      if (sartlar == null) continue;

      if (olay.id.startsWith("DUNYA_FIN_") || olay.id.startsWith("DUNYA_TD_")) {
        var adayKulupler = tumKulupler.values.where((kulup) {
          bool itibarSarti = (sartlar.minKulupItibar == null || kulup.itibar >= sartlar.minKulupItibar!) &&
                             (sartlar.maxKulupItibar == null || kulup.itibar <= sartlar.maxKulupItibar!);
          return itibarSarti;
        }).toList();

        if (adayKulupler.isNotEmpty) {
          final secilenKulup = adayKulupler[random.nextInt(adayKulupler.length)];
          final sonuclar = olay.sonuclar?.kulupEtkisi;
          if (sonuclar != null) {
            secilenKulup.butceKategorisi = (secilenKulup.butceKategorisi + (sonuclar.butceKategorisiArtis ?? 0)).clamp(1, 5);
            secilenKulup.itibar = (secilenKulup.itibar + (sonuclar.itibarArtis ?? 0)).clamp(0, 100);
            
            String haber = olay.haberMetni.replaceAll('{KULUP_ISIM}', secilenKulup.isim);
            tumHaberler.insert(0, Haber(tip: HaberTipi.dunyaGundemi, baslik: olay.baslik, detay: haber, hafta: mevcutHafta, sezon: mevcutSezon));
            return;
          }
        }
      }
    }
  }

  void _dinamikOlayTetikle() {
    if (tetiklenenDinamikOlay != null) return;

    List<DinamikOlay> uygunKrizHavuzu = [];
    if (ajans.sayginlik <= 25 && _tumKrizler.containsKey('caylak_krizleri')) {
      uygunKrizHavuzu.addAll(_tumKrizler['caylak_krizleri']!);
    } else if (ajans.sayginlik <= 60 && _tumKrizler.containsKey('profesyonel_krizleri')) {
      uygunKrizHavuzu.addAll(_tumKrizler['profesyonel_krizleri']!);
    } else if (_tumKrizler.containsKey('elit_krizleri')) {
      uygunKrizHavuzu.addAll(_tumKrizler['elit_krizleri']!);
    }

    if (uygunKrizHavuzu.isEmpty) return;
    uygunKrizHavuzu.shuffle(random);

    for (var kriz in uygunKrizHavuzu) {
      final sartlar = kriz.sartlar;
      if (sartlar == null) {
        tetiklenenDinamikOlay = kriz;
        return;
      }
      
      bool sayginlikSartiUygun = (sartlar.minSayginlik == null || ajans.sayginlik >= sartlar.minSayginlik!) &&
                                 (sartlar.maxSayginlik == null || ajans.sayginlik <= sartlar.maxSayginlik!);
      
      if (!sayginlikSartiUygun) continue;

      if (sartlar.oyuncuSartlari != null) {
        final oyuncuSartlari = sartlar.oyuncuSartlari!;
        List<Oyuncu> adayOyuncular = ajans.oyuncular.where((p) {
          bool yasSarti = oyuncuSartlari.maxYas == null || p.yas <= oyuncuSartlari.maxYas!;
          bool populeriteSarti = oyuncuSartlari.minPopulerite == null || p.populerite >= oyuncuSartlari.minPopulerite!;
          bool profesyonellikSarti = oyuncuSartlari.maxProfesyonellik == null || p.kisilik.profesyonellik <= oyuncuSartlari.maxProfesyonellik!;
          return yasSarti && populeriteSarti && profesyonellikSarti;
        }).toList();

        if (adayOyuncular.isNotEmpty) {
          adayOyuncular.shuffle(random);
          kriz.ilgiliOyuncu = adayOyuncular.firstOrNull;
          tetiklenenDinamikOlay = kriz;
          return;
        }
      } else {
        tetiklenenDinamikOlay = kriz;
        return;
      }
    }
  }

  String dinamikOlayaYanitVer(OlaySecenegi secenek) {
    final olay = tetiklenenDinamikOlay;
    tetiklenenDinamikOlay = null;

    if (olay == null) return "Hata: İşlenecek bir olay bulunamadi.";

    final sonuc = secenek.sonuclar;
    String sonucMesaji = "";
    int nihaiButceDegisimi = sonuc.butceDegisimi ?? 0;
    int nihaiSayginlikDegisimi = sonuc.sayginlikDegisimi ?? 0;

    if (sonuc.basariSansiTuru != null) {
      double basariSansi = 50.0;

      if (sonuc.basariSansiTuru!.startsWith('SABIT_')) {
        basariSansi = double.tryParse(sonuc.basariSansiTuru!.split('_').last) ?? 50.0;
      } 
      else if (sonuc.basariSansiTuru == 'PROFESYONELLIK_BAZLI' && olay.ilgiliOyuncu != null) {
        basariSansi = (olay.ilgiliOyuncu!.kisilik.profesyonellik * 4.5 + 5).toDouble();
      } 
      else if (sonuc.basariSansiTuru == 'BASKIYA_DAYANIKLILIK_BAZLI' && olay.ilgiliOyuncu != null) {
        basariSansi = (olay.ilgiliOyuncu!.kisilik.baskiyaDayaniklilik * 4.5 + 5).toDouble();
      }

      if (random.nextDouble() * 100 < basariSansi.clamp(5, 95)) {
        if (sonuc.basarili != null) {
          sonucMesaji = sonuc.basarili!.mesaj;
          nihaiButceDegisimi = sonuc.basarili!.butceDegisimi ?? 0;
          nihaiSayginlikDegisimi = sonuc.basarili!.sayginlikDegisimi ?? 0;
        } else {
          sonucMesaji = "Beklenmedik bir başari!";
        }
      } else {
        if (sonuc.basarisiz != null) {
          sonucMesaji = sonuc.basarisiz!.mesaj;
          nihaiButceDegisimi = sonuc.basarisiz!.butceDegisimi ?? 0;
          nihaiSayginlikDegisimi = sonuc.basarisiz!.sayginlikDegisimi ?? 0;
        } else {
          sonucMesaji = "Beklenmedik bir başarisizlik!";
        }
      }
    } else {
      sonucMesaji = sonuc.mesaj ?? "Bir şeyler oldu.";
    }

    if (nihaiSayginlikDegisimi < 0) {
      final prUzmani = ajans.personelListesi.whereType<HalklaIliskilerUzmani>().firstOrNull;
      if (prUzmani != null) {
        double azaltmaYuzdesi = (prUzmani.krizYonetimi * 0.5).clamp(0, 50);
        double azaltmaMiktari = (nihaiSayginlikDegisimi.abs() * (azaltmaYuzdesi / 100.0));
        nihaiSayginlikDegisimi += azaltmaMiktari.round();
      }
    }

    if (nihaiButceDegisimi != 0) {
      ajans.butce += nihaiButceDegisimi;
    }
    if (nihaiSayginlikDegisimi != 0) {
      ajans.sayginlik = (ajans.sayginlik + nihaiSayginlikDegisimi).clamp(0, 100);
    }
    
    return sonucMesaji;
  }

  void _maclariSimuleEt(int hafta) {
    for (var lig in ligler) {
      final oHaftaninMaclari = lig.fikstur.where((m) => m.hafta == hafta && !m.oynandiMi).toList();
      for (var mac in oHaftaninMaclari) {
        int evGucu = mac.evSahibi.kadroGucu + random.nextInt(20) + 5;
        int deplasmanGucu = mac.deplasmanTakimi.kadroGucu + random.nextInt(20);
        int evGol = (evGucu / 30).floor() + (random.nextDouble() < (evGucu / 400) ? 1 : 0);
        int deplasmanGol = (deplasmanGucu / 35).floor() + (random.nextDouble() < (deplasmanGucu / 450) ? 1 : 0);
        mac.evSahibiGol = evGol;
        mac.deplasmanTakimiGol = deplasmanGol;
        mac.oynandiMi = true;
        final evSahibiOyuncumuz = ajans.oyuncular.firstWhereOrNull((p) => p.kulup == mac.evSahibi.isim && !p.sakatMi);
        final deplasmanOyuncumuz = ajans.oyuncular.firstWhereOrNull((p) => p.kulup == mac.deplasmanTakimi.isim && !p.sakatMi);
        
        void oyuncuPerformansiniGuncelle(Oyuncu oyuncu, int atilanGol, int yenilenGol) {
          oyuncu.sezonlukMacSayisi++;
          double populeriteArtisi = 0.5;
          if (oyuncu.gorunurKarakter.contains(KarakterOzelligi.medyaDostu)) { populeriteArtisi *= 1.5; }
          oyuncu.populerite = (oyuncu.populerite + populeriteArtisi).clamp(0.0, 100.0);
          switch (oyuncu.mevki) {
            case 'Forvet':
              for (int i = 0; i < atilanGol; i++) { if (random.nextDouble() < 0.4) { oyuncu.sezonlukGol++; oyuncu.populerite = (oyuncu.populerite + 2).clamp(0.0, 100.0); }}
              for (int i = 0; i < atilanGol; i++) { if (random.nextDouble() < 0.15) { oyuncu.sezonlukAsist++; oyuncu.populerite = (oyuncu.populerite + 1).clamp(0.0, 100.0); }}
              break;
            case 'Orta Saha':
              for (int i = 0; i < atilanGol; i++) { if (random.nextDouble() < 0.2) { oyuncu.sezonlukGol++; oyuncu.populerite = (oyuncu.populerite + 2).clamp(0.0, 100.0); }}
              for (int i = 0; i < atilanGol; i++) { if (random.nextDouble() < 0.3) { oyuncu.sezonlukAsist++; oyuncu.populerite = (oyuncu.populerite + 1).clamp(0.0, 100.0); }}
              break;
            case 'Defans':
              for (int i = 0; i < atilanGol; i++) { if (random.nextDouble() < 0.05) { oyuncu.sezonlukGol++; oyuncu.populerite = (oyuncu.populerite + 2).clamp(0.0, 100.0); }}
              if (random.nextDouble() < 0.7) {oyuncu.basariliMudahale += random.nextInt(4);}
              if (yenilenGol == 0) {oyuncu.populerite = (oyuncu.populerite + 0.5).clamp(0.0, 100.0);}
              break;
            case 'Kaleci':
              if (yenilenGol == 0) { oyuncu.cleanSheets++; oyuncu.populerite = (oyuncu.populerite + 1.5).clamp(0.0, 100.0); }
              break;
          }
        }

        if (evSahibiOyuncumuz != null) { oyuncuPerformansiniGuncelle(evSahibiOyuncumuz, evGol, deplasmanGol); }
        if (deplasmanOyuncumuz != null) { oyuncuPerformansiniGuncelle(deplasmanOyuncumuz, deplasmanGol, evGol); }
        
        var evStats = lig.puanDurumu[mac.evSahibi.isim]!;
        var depStats = lig.puanDurumu[mac.deplasmanTakimi.isim]!;
        evStats.oynananMac++; depStats.oynananMac++;
        evStats.atilanGol += evGol; evStats.yenilenGol += deplasmanGol;
        depStats.atilanGol += deplasmanGol; depStats.yenilenGol += evGol;
        bool evSahibiKazandi = evGol > deplasmanGol;
        bool deplasmanKazandi = deplasmanGol > evGol;
        if (evSahibiKazandi) {
          evStats.galibiyet++; depStats.maglubiyet++;
          if (mac.deplasmanTakimi.itibar > mac.evSahibi.itibar + 10) { tumHaberler.insert(0, Haber(tip: HaberTipi.surprizSonuc, baslik: "ŞOK SONUÇ!", detay: "${mac.evSahibi.isim}, güçlü rakibi ${mac.deplasmanTakimi.isim}'i $evGol-$deplasmanGol mağlup ederek haftanin sürprizine imza atti!", hafta: mevcutHafta, sezon: mevcutSezon)); }
        } else if (deplasmanKazandi) {
          depStats.galibiyet++; evStats.maglubiyet++;
           if (mac.evSahibi.itibar > mac.deplasmanTakimi.itibar + 10) { tumHaberler.insert(0, Haber(tip: HaberTipi.surprizSonuc, baslik: "BÜYÜK SÜRPRİZ!", detay: "${mac.deplasmanTakimi.isim}, deplasmanda ${mac.evSahibi.isim}'i $deplasmanGol-$evGol yenerek herkesi şaşirtti!", hafta: mevcutHafta, sezon: mevcutSezon)); }
        } else {
          evStats.beraberlik++; depStats.beraberlik++;
        }
        
        int? liderEtkisi;
        List<Oyuncu> takimdakiOyuncular = ajans.oyuncular.where((o) => o.kulup == mac.evSahibi.isim || o.kulup == mac.deplasmanTakimi.isim).toList();
        if (takimdakiOyuncular.any((p) => p.gorunurKarakter.contains(KarakterOzelligi.lider))) {
          liderEtkisi = 5;
        }

        if (evSahibiOyuncumuz != null) {
          if (deplasmanKazandi) {
            int moralKaybi = -10 - (liderEtkisi ?? 0);
            if (evSahibiOyuncumuz.gorunurKarakter.contains(KarakterOzelligi.hirsli)) { moralKaybi = -15 - (liderEtkisi ?? 0); }
            evSahibiOyuncumuz.moral = (evSahibiOyuncumuz.moral + moralKaybi).clamp(0, 100);
          } else if (evSahibiKazandi) {
             evSahibiOyuncumuz.moral = (evSahibiOyuncumuz.moral + 5).clamp(0, 100);
          }
        }
        if (deplasmanOyuncumuz != null) {
           if (evSahibiKazandi) {
            int moralKaybi = -10 - (liderEtkisi ?? 0);
            if (deplasmanOyuncumuz.gorunurKarakter.contains(KarakterOzelligi.hirsli)) { moralKaybi = -15 - (liderEtkisi ?? 0); }
            deplasmanOyuncumuz.moral = (deplasmanOyuncumuz.moral + moralKaybi).clamp(0, 100);
          } else if (deplasmanKazandi) {
             deplasmanOyuncumuz.moral = (deplasmanOyuncumuz.moral + 5).clamp(0, 100);
          }
        }
      }
    }
  }

  void _rakipAjanslariSimuleEt() {
    for (var rakip in rakipAjanslar) {
      double hamleSansi = 0;
      switch (rakip.profil) {
        case YapayZekaProfili.agresif: hamleSansi = 50.0; break;
        case YapayZekaProfili.dengeli: hamleSansi = 25.0; break;
        case YapayZekaProfili.yildizOdakli: hamleSansi = 15.0; break;
        case YapayZekaProfili.gencAvcisi: hamleSansi = 35.0; break;
        case YapayZekaProfili.pasif: hamleSansi = 5.0; break;
      }
      if (random.nextDouble() * 100 > hamleSansi) continue;
      if (rakip.oyuncular.isEmpty) continue;
      final satilacakOyuncu = rakip.oyuncular[random.nextInt(rakip.oyuncular.length)];
      final potansiyelAlicilar = tumKulupler.values.where((kulup) {
        if (kulup.isim == satilacakOyuncu.kulup) return false;
        if ((kulup.butceKategorisi * 2000000) < satilacakOyuncu.piyasaDegeri / 2) return false;
        int itibarFarki = (kulup.itibar - (satilacakOyuncu.genelGuc + satilacakOyuncu.potansiyel) / 2).abs().round();
        return itibarFarki < 20;
      }).toList();
      if (potansiyelAlicilar.isEmpty) continue;
      final aliciKulup = potansiyelAlicilar[random.nextInt(potansiyelAlicilar.length)];
      double transferGerceklesmeSansi = 60.0 + (rakip.sayginlik / 5) - ((satilacakOyuncu.piyasaDegeri / aliciKulup.itibar) / 1000);
      if (random.nextDouble() * 100 < transferGerceklesmeSansi.clamp(20, 95)) {
        final transferBedeli = (satilacakOyuncu.piyasaDegeri * (0.8 + random.nextDouble() * 0.4)).round();
        satilacakOyuncu.kulup = aliciKulup.isim;
        rakip.butce += (transferBedeli * 0.85).round();
        tumHaberler.insert(0, Haber(tip: transferBedeli > 50000000 ? HaberTipi.buyukTransfer : HaberTipi.normalTransfer, baslik: transferBedeli > 50000000 ? "BOMBA TRANSFER!" : "Transfer Gerçekleşti", detay: "${rakip.ajansAdi}, ${satilacakOyuncu.isim}'i ${aliciKulup.isim}'e ${formatCurrency(transferBedeli)} bedelle transfer etti.", hafta: mevcutHafta, sezon: mevcutSezon));
      }
    }
    for (var rakip in rakipAjanslar) {
      if (ajans.oyuncular.isEmpty) continue;
      double denemeSansi = (rakip.profil == YapayZekaProfili.agresif) ? 40.0 : 15.0;
      if (random.nextDouble() * 100 > denemeSansi) continue;
      List<Oyuncu> potansiyelHedefler = ajans.oyuncular.where((p) => !p.akliCelindi).toList();
      if (potansiyelHedefler.isEmpty) continue;
      potansiyelHedefler.sort((a, b) => (a.moral + a.sadakat).compareTo(b.moral + b.sadakat));
      final hedefOyuncu = potansiyelHedefler.firstOrNull;
      if (hedefOyuncu != null && hedefOyuncu.sadakat > 70 && hedefOyuncu.moral > 70) continue;
      double basariSansi = 10.0;
      basariSansi += (rakip.sayginlik - ajans.sayginlik) / 2.0;
      basariSansi += (50 - (hedefOyuncu?.moral ?? 50));
      basariSansi += (60 - hedefOyuncu.sadakat) * 1.5;
      if (hedefOyuncu?.gorunurKarakter.contains(KarakterOzelligi.sadik) == true) { basariSansi /= 3; }
      if (random.nextDouble() * 100 < basariSansi.clamp(5, 90)) {
        hedefOyuncu.akliCelindi = true;
        gorevBildirimleri.add("🚨 KRİZ! Rakip ajans ${rakip.ajansAdi}, oyuncun ${hedefOyuncu.isim}'in aklini çeldi! Oyuncu, seninle olan sözleşmesini feshetmeyi düşünüyor. Acilen onunla konuşmalisin.");
         _yorumUret('RAKIP_AKIL_CELME', oyuncu: hedefOyuncu);
      }
    }
  }

  Map<String, dynamic> krizYonet(Oyuncu oyuncu, String secim) {
    if (!oyuncu.akliCelindi) { return {"success": false, "message": "Ortada bir kriz yok.", "oyuncuGitti": false}; }
    switch (secim) {
      case 'ikna_et':
        if (aksiyonPuani < 1) return {"success": false, "message": "Yeterli Aksiyon Puani (AP) yok!", "oyuncuGitti": false};
        aksiyonPuani--;
        double iknaSansi = 50.0;
        iknaSansi += ajans.sayginlik / 2;
        iknaSansi += oyuncu.sadakat / 1.5;
        if (oyuncu.gorunurKarakter.contains(KarakterOzelligi.sadik)) { iknaSansi += 25; }
        if (oyuncu.motivasyon == Motivasyon.sadakat) iknaSansi += 25;
        if (random.nextDouble() * 100 < iknaSansi.clamp(10, 95)) {
          oyuncu.akliCelindi = false;
          oyuncu.moral = (oyuncu.moral + 20).clamp(0, 100);
          oyuncu.sadakat = (oyuncu.sadakat + 15).clamp(0, 100);
          return {"success": true, "message": "${oyuncu.isim}'i kalmaya ikna ettin! Sana olan güveni artti.", "oyuncuGitti": false};
        } else {
          ajans.oyuncular.remove(oyuncu);
          ajans.sayginlik = (ajans.sayginlik - 10).clamp(0, 100);
          return {"success": false, "message": "Tüm çabalarina rağmen ${oyuncu.isim} ajansindan ayrilmaya karar verdi!", "oyuncuGitti": true};
        }
      case 'yeni_sozlesme':
        if (aksiyonPuani < 2) return {"success": false, "message": "Yeterli Aksiyon Puani (AP) yok! (2 AP gerekli)", "oyuncuGitti": false};
        int imzaParasi = (oyuncu.piyasaDegeri * 0.1).round();
        if(ajans.butce < imzaParasi) {
          return {"success": false, "message": "Yeni sözleşme için ${formatCurrency(imzaParasi)} imza parasi ödemeye bütçen yetmiyor!", "oyuncuGitti": false};
        }
        aksiyonPuani -= 2;
        ajans.butce -= imzaParasi;
        oyuncu.akliCelindi = false;
        oyuncu.sadakat = (oyuncu.sadakat + 40).clamp(0, 100);
        oyuncu.moral = 80;
        oyuncu.kalanSozlesmeSuresiHafta += 104;
        return {"success": true, "message": "${oyuncu.isim}'e yeni bir sözleşme teklif ettin ve onu elinde tuttun! (Maliyet: ${formatCurrency(imzaParasi)})", "oyuncuGitti": false};
      case 'izin_ver':
        ajans.oyuncular.remove(oyuncu);
        ajans.sayginlik = (ajans.sayginlik - 5).clamp(0, 100);
        return {"success": true, "message": "${oyuncu.isim}'in gitmesine izin verdin. Rakip bir ajansa katildi. (Sayginlik -5)", "oyuncuGitti": true};
      default:
        return {"success": false, "message": "Geçersiz seçim.", "oyuncuGitti": false};
    }
  }
  
  void _scoutGorevleriniGuncelle() {
    if (ajans.aktifScoutGorevleri.isEmpty) return;
    List<ScoutGorevi> bitenGorevler = [];
    for (var gorev in ajans.aktifScoutGorevleri) {
      gorev.kalanSureHafta--;
      if (gorev.kalanSureHafta <= 0) {
        bitenGorevler.add(gorev);
        gorev.gorevliScout.musaitMi = true;
        int kazanilanHakimiyet = (1 + (gorev.sureHafta ~/ 4) + (gorev.gorevliScout.agYetenegi ~/ 20)).toInt();
        ajans.bolgeHakimiyeti[gorev.hedefUlke] = (ajans.bolgeHakimiyeti[gorev.hedefUlke]! + kazanilanHakimiyet).clamp(0, 100);
        List<Oyuncu> bulunanOyuncular = _scoutRaporuOlustur(gorev);
        if (bulunanOyuncular.isEmpty) {
          gorevBildirimleri.add("🔎 ${gorev.gorevliScout.isim}, ${gorev.hedefUlke.displayName} bölgesindeki görevinden eli boş döndü. (Bölge Hakimiyeti +$kazanilanHakimiyet)");
        } else {
          gorevBildirimleri.add("Müjde! ${gorev.gorevliScout.isim}, ${gorev.hedefUlke.displayName} bölgesinden ${bulunanOyuncular.length} potansiyel yetenek raporuyla döndü! (Bölge Hakimiyeti +$kazanilanHakimiyet)");
          gelenScoutRaporlari.add({"scoutAdi": gorev.gorevliScout.isim, "bolge": gorev.hedefUlke.displayName, "oyuncular": bulunanOyuncular});
           for (var yeniYetenek in bulunanOyuncular) {
            if(yeniYetenek.potansiyel > 75) {
              _yorumUret('SCOUT_KESFI', oyuncu: yeniYetenek);
            }
          }
        }
      }
    }
    ajans.aktifScoutGorevleri.removeWhere((g) => bitenGorevler.contains(g));
  }
  

  /// Lig adına karşılık gelen bölgeyi, o ligdeki ilk kulübün ülkesinden bulur.
  Bolge? getBolgeFromLig(String ligAdi) {
    final lig = ligler.firstWhereOrNull((l) => l.isim == ligAdi);
    if (lig == null || lig.kulupler.isEmpty) return null;
    return lig.kulupler.first.ulke;
  }

  void _kulisFaaliyetleriniKontrolEt() {
    if (aktifKulisFaaliyetleri.isEmpty) return;
    List<KulisFaaliyeti> tamamlananFaaliyetler = [];
    for (var faaliyet in aktifKulisFaaliyetleri) {
      if (toplamGecenHafta >= faaliyet.basladigiToplamHafta + random.nextInt(3) + 2) {
        tamamlananFaaliyetler.add(faaliyet);
        double teklifSansi = 15.0;
        int iliskiPuani = ajans.kulupIliskileri[faaliyet.hedefKulup.isim] ?? 0;
        teklifSansi += iliskiPuani * 0.4;
        Bolge? kulupUlkesi = getBolgeFromLig(faaliyet.hedefKulup.lig);
        if (kulupUlkesi != null) {
          int hakimiyetPuani = ajans.bolgeHakimiyeti[kulupUlkesi] ?? 0;
          teklifSansi += hakimiyetPuani * 0.2;
        }
        int itibarFarki = faaliyet.hedefKulup.itibar - faaliyet.oyuncu.genelGuc;
        if (itibarFarki < -10) { teklifSansi -= 20; } else if (itibarFarki > 15) { teklifSansi -= 30; }
        teklifSansi += ajans.sayginlik * 0.2;
        if (random.nextDouble() * 100 < teklifSansi.clamp(5, 95)) {
          if(ajans.gelenTransferTeklifleri.length >= 3) {
            gorevBildirimleri.add("📞 ${faaliyet.hedefKulup.isim}, ${faaliyet.oyuncu.isim} ile ilgileniyor ancak masaniz yoğun.");
            continue;
          }
          if (!ajans.gelenTransferTeklifleri.any((t) => t.oyuncu == faaliyet.oyuncu && t.teklifYapanKulup == faaliyet.hedefKulup.isim)) {
            final yeniTeklif = _detayliTeklifOlustur(faaliyet.oyuncu, faaliyet.hedefKulup);
            ajans.gelenTransferTeklifleri.add(yeniTeklif);
            gorevBildirimleri.add("✅ Kulisler sonuç verdi! ${faaliyet.hedefKulup.isim}, ${faaliyet.oyuncu.isim} için bir teklif sundu.");
            ajans.iliskiGelistir(faaliyet.hedefKulup.isim, 5);
          }
        } else {
          gorevBildirimleri.add("💬 ${faaliyet.hedefKulup.isim}, ${faaliyet.oyuncu.isim} ile şu an için ilgilenmediklerini belirtti.");
           ajans.iliskiGelistir(faaliyet.hedefKulup.isim, -2);
        }
      }
    }
    aktifKulisFaaliyetleri.removeWhere((f) => tamamlananFaaliyetler.contains(f));
  }

  void _transferTeklifiOlustur() {
    if (!transferDonemiAktifMi || ajans.oyuncular.isEmpty || ajans.gelenTransferTeklifleri.length > 2) {
      return;
    }
    for (var oyuncu in ajans.oyuncular) {
      if (oyuncu.sakatMi) continue;
      double teklifSansi = (oyuncu.piyasaDegeri / 500000) + (ajans.sayginlik / 10);
      if (random.nextDouble() * 100 < teklifSansi) {
        final kulupListesi = tumKulupler.values.where((k) => k.isim != oyuncu.kulup).toList();
        if(kulupListesi.isEmpty) continue;
        final teklifYapanKulup = kulupListesi[random.nextInt(kulupListesi.length)];
        if (!ajans.gelenTransferTeklifleri.any((t) => t.oyuncu == oyuncu && t.teklifYapanKulup == teklifYapanKulup.isim)) {
          final yeniTeklif = _detayliTeklifOlustur(oyuncu, teklifYapanKulup);
          ajans.gelenTransferTeklifleri.add(yeniTeklif);
        }
      }
    }
  }

  TransferTeklifi _detayliTeklifOlustur(Oyuncu oyuncu, Kulup teklifYapanKulup) {
    return TransferTeklifi(
      oyuncu: oyuncu, teklifYapanKulup: teklifYapanKulup.isim, 
      transferBedeli: (oyuncu.piyasaDegeri * (0.8 + random.nextDouble() * 0.4)).round(),
      teklifEdilenMaas: ((oyuncu.piyasaDegeri / 150) + (teklifYapanKulup.itibar * 100)).round(),
      kontratSuresiYil: random.nextInt(4) + 2,
      teklifEdilenRol: _belirleTakimRolu(oyuncu, teklifYapanKulup),
      serbestKalmaBedeli: random.nextBool() ? (oyuncu.piyasaDegeri * 2.5).round() : null,
      sonrakiSatistanPay: 0.0,
    );
  }

  TakimRolu _belirleTakimRolu(Oyuncu oyuncu, Kulup kulup) {
    int itibarFarki = kulup.itibar - oyuncu.genelGuc;
    if (itibarFarki < 2) return TakimRolu.kilitOyuncu;
    if (itibarFarki < 8) return TakimRolu.rotasyon;
    if (oyuncu.yas < 22 && oyuncu.potansiyel > 80) return TakimRolu.gelecekVadeden;
    return TakimRolu.yedek;
  }

  List<Oyuncu> _scoutRaporuOlustur(ScoutGorevi gorev) {
    List<Oyuncu> bulunanlar = [];
    
    int scoutYetenegi = (gorev.gorevliScout.gozlemYetenegi + gorev.gorevliScout.agYetenegi) ~/ 2;
    double basariSansi = (scoutYetenegi * 0.4 + (ajans.bolgeHakimiyeti[gorev.hedefUlke] ?? 0) * 0.3).clamp(10.0, 95.0);
    
    if (gorev.gorevliScout.uzmanlikAlanlari.contains(gorev.arananMevki)) {
      basariSansi *= 1.20;
    }
    
    int maxOyuncuSayisi = (basariSansi / 25).ceil().clamp(0, 4);
    int bulunanOyuncuSayisi = 0;

    if (!ilkScoutGoreviTamamlandiMi) {
      bulunanOyuncuSayisi = 1;
      ilkScoutGoreviTamamlandiMi = true; 
    } else {
      for (int i = 0; i < maxOyuncuSayisi; i++) {
          if (random.nextDouble() * 100 < basariSansi / (i+1)) {
              bulunanOyuncuSayisi++;
          }
      }
    }
    
    if (bulunanOyuncuSayisi == 0) return [];

    final adListesi = adHavuzlari[gorev.hedefUlke];
    final soyadListesi = soyadHavuzlari[gorev.hedefUlke];

    if (adListesi == null || soyadListesi == null) {
      print("HATA: ${gorev.hedefUlke.displayName} için ad veya soyad listesi bulunamadi!");
      return [];
    }

    for (int i = 0; i < bulunanOyuncuSayisi; i++) {
      int minPotansiyel = (20 + (ajans.sayginlik * 0.2)).round();
      int maxPotansiyel = (30 + (ajans.sayginlik * 0.6) + (gorev.gorevliScout.seviye * 2) + ((ajans.bolgeHakimiyeti[gorev.hedefUlke] ?? 0) / 5)).round();

      if (minPotansiyel >= maxPotansiyel) maxPotansiyel = minPotansiyel + 5;

      int nihaiPotansiyel = minPotansiyel + random.nextInt(maxPotansiyel - minPotansiyel + 1);
      nihaiPotansiyel = nihaiPotansiyel.clamp(1, 99);

      int yas = random.nextInt(4) + 16;
      double minOran, maxOran;

      if (yas <= 16) { minOran = 0.35; maxOran = 0.50; } 
      else if (yas <= 18) { minOran = 0.50; maxOran = 0.65; } 
      else { minOran = 0.60; maxOran = 0.75; }

      int minGuc = (nihaiPotansiyel * minOran).round();
      int maxGuc = (nihaiPotansiyel * maxOran).round();
      
      if (minGuc >= maxGuc) maxGuc = minGuc + 1;
      
      int hedefGenelGuc = minGuc + random.nextInt(maxGuc - minGuc + 1);
      hedefGenelGuc = hedefGenelGuc.clamp(1, 99);

      Map<String, List<String>> mevkiYetenekleri = { 'Forvet': ['Bitiricilik', 'Hiz', 'Güç'], 'Orta Saha': ['Pas', 'Dribbling', 'Teknik'], 'Defans': ['Müdahale', 'Pozisyon Alma', 'Güç'], 'Kaleci': ['Kurtariş', 'Refleks', 'Pozisyon Alma'], 'Kanat': ['Hiz', 'Dribbling', 'Orta Yapma'] };
      Map<String, int> olusturulanYetenekler = {};
      var yetenekler = mevkiYetenekleri[gorev.arananMevki.name] ?? mevkiYetenekleri['Orta Saha']!;
      
      for (var yetenek in yetenekler) {
        olusturulanYetenekler[yetenek] = (hedefGenelGuc + random.nextInt(11) - 5).clamp(1, 99);
      }

      List<KarakterOzelligi> ozellikler = [];
      if (random.nextInt(100) < 30) {
        ozellikler.add(KarakterOzelligi.values[random.nextInt(KarakterOzelligi.values.length)]);
      }
      
      final rastgeleAd = adListesi[random.nextInt(adListesi.length)];
      final rastgeleSoyad = soyadListesi[random.nextInt(soyadListesi.length)];

      var yeniYetenek = Oyuncu(
        isim: "$rastgeleAd $rastgeleSoyad", 
        yas: yas, 
        mevki: gorev.arananMevki.name, 
        ulke: gorev.hedefUlke,
        yetenekSkorlari: olusturulanYetenekler, 
        potansiyel: nihaiPotansiyel, 
        piyasaDegeri: 0,
        maas: 0,
        takipciSayisi: (nihaiPotansiyel * 10) + random.nextInt(1000), 
        gorunurKarakter: ozellikler, 
        motivasyon: Motivasyon.values[random.nextInt(Motivasyon.values.length)]
      );
      
      _piyasaDegeriHesapla(yeniYetenek);
      yeniYetenek.maas = (yeniYetenek.piyasaDegeri / 200).round() + 500;
      yeniYetenek.populerite = (yeniYetenek.genelGuc / 4).toDouble();
      bulunanlar.add(yeniYetenek);
    }
    }
    return bulunanlar;
  }

  
  void _sozlesmeleriYonet() {
    List<Oyuncu> feshedilecekOyuncular = [];
    List<String> krizRaporu = [];
    for (var oyuncu in ajans.oyuncular) {
      oyuncu.kalanSozlesmeSuresiHafta--;
      if (oyuncu.kalanSozlesmeSuresiHafta <= 0) {
        feshedilecekOyuncular.add(oyuncu);
        continue;
      }
      if (oyuncu.sozlesmeSarti != SozlesmeSartiTipi.yok && oyuncu.sartinSonHaftasi != null) {
        if (mevcutHafta >= oyuncu.sartinSonHaftasi!) {
          bool sartYerineGeldiMi = false;
          if (oyuncu.sozlesmeSarti == SozlesmeSartiTipi.avrupayaTransfer) {
            final avrupaLigleri = ["La Liga", "Premier League", "Bundesliga", "Serie A", "Ligue 1"];
            final oyuncununKulubu = tumKulupler[oyuncu.kulup];
            if (oyuncununKulubu != null && avrupaLigleri.contains(oyuncununKulubu.lig)) {
              sartYerineGeldiMi = true;
            }
          }
          if (!sartYerineGeldiMi) {
            oyuncu.moral = (oyuncu.moral * 0.5).round();
            oyuncu.sadakat = (oyuncu.sadakat * 0.2).round();
            krizRaporu.add("KRİZ: ${oyuncu.isim}, sözleşmesindeki özel şarti yerine getirmediğin için büyük hayal kirikliği yaşiyor! (Moral ve Sadakat düştü)");
            oyuncu.sozlesmeSarti = SozlesmeSartiTipi.yok;
            oyuncu.sartinSonHaftasi = null;
          }
        }
      }
    }
    for (var oyuncu in feshedilecekOyuncular) {
      ajans.oyuncular.remove(oyuncu);
      bitenSozlesmeRaporu.add("${oyuncu.isim} ile temsilcilik sözleşmen sona erdi.");
    }
    if (krizRaporu.isNotEmpty) {
      gorevBildirimleri.addAll(krizRaporu);
    }
  }

  void _oyuncuTalepleriniKontrolEt() {
    for (var oyuncu in ajans.oyuncular) {
      if (oyuncu.aktifTalep != null || oyuncu.akliCelindi) continue;

      double krizSansi = (oyuncu.kisilik.tartismacilik - oyuncu.kisilik.profesyonellik) * 0.5;
      
      if (random.nextDouble() * 100 < krizSansi.clamp(0, 15)) {
        oyuncu.aktifTalep = OyuncuTalebi(tip: TalepTipi.mutsuz, olustuguHafta: mevcutHafta);
        gorevBildirimleri.add("❗️ KRİZ! ${oyuncu.isim}, genel bir mutsuzluk yaşadiğini belirtti ve seninle konuşmak istiyor!");
        continue;
      }

      bool iyiPerformans = (oyuncu.sezonlukGol + oyuncu.sezonlukAsist) > (oyuncu.sezonlukMacSayisi * 1.1);
      if (mevcutHafta > 10 && iyiPerformans) {
        double zamIstemeSansi = 5.0 + (oyuncu.kisilik.hirs * 1.5) - (oyuncu.kisilik.sadakat * 1.0);
        if (random.nextDouble() * 100 < zamIstemeSansi.clamp(1, 40)) {
          oyuncu.aktifTalep = OyuncuTalebi(tip: TalepTipi.maasZammi, olustuguHafta: mevcutHafta);
          gorevBildirimleri.add("❗️ ${oyuncu.isim}, gösterdiği harika performanstan sonra maaşina zam istiyor! (Hirs: ${oyuncu.kisilik.hirs})");
          continue;
        }
      }

      bool azOynuyor = mevcutHafta > 8 && !oyuncu.sakatMi && oyuncu.sezonlukMacSayisi < (toplamGecenHafta / 4);
      if (azOynuyor) {
        double oynamaSuresiTalebiSansi = 10.0 + (oyuncu.kisilik.hirs * 1.0) - (oyuncu.kisilik.sadakat * 0.5);
        if (random.nextDouble() * 100 < oynamaSuresiTalebiSansi.clamp(1, 50)) {
          TalepTipi talepTipi = (oyuncu.kisilik.hirs > 15) ? TalepTipi.baskaKulubeTransfer : TalepTipi.dahaCokOynamak;
          oyuncu.aktifTalep = OyuncuTalebi(tip: talepTipi, olustuguHafta: mevcutHafta);
          gorevBildirimleri.add("❗️ ${oyuncu.isim}, yedek kulübesinde beklemekten sikildi ve ${talepTipi == TalepTipi.baskaKulubeTransfer ? 'transfer olmak' : 'daha fazla oynamak'} istiyor!");
          continue;
        }
      }

      if (oyuncu.kulup != null) {
        final kulup = tumKulupler[oyuncu.kulup];
        if (kulup != null) {
          final lig = ligler.firstWhereOrNull((l) => l.isim == kulup.lig);
          if (lig != null) {
            final siraliPuanDurumu = lig.siraliPuanDurumu;
            final kulupSira = siraliPuanDurumu.indexWhere((stats) => stats.kulup.isim == kulup.isim);
            if (kulupSira != -1 && kulupSira >= (siraliPuanDurumu.length * 0.80) && mevcutHafta > 15) {
              double gemiyiTerkEtmeSansi = (oyuncu.kisilik.hirs - oyuncu.kisilik.sadakat) * 1.5;
              if (random.nextDouble() * 100 < gemiyiTerkEtmeSansi.clamp(1, 60)) {
                oyuncu.aktifTalep = OyuncuTalebi(tip: TalepTipi.dahaBuyukKulup, olustuguHafta: mevcutHafta);
                gorevBildirimleri.add("❗️ ${oyuncu.isim}, kulübünün ligdeki kötü gidişatindan endişeli ve kariyeri için daha iyi bir takima transfer olmak istiyor!");
                continue;
              }
            }
          }
        }
      }
    }
  }

  void _oyuncuDurumlariniGuncelle(){
    for (var oyuncu in ajans.oyuncular) {
      if (oyuncu.sakatMi) {
        oyuncu.sakatlikSuresi--;
        if (oyuncu.sakatlikSuresi <= 0) {
          oyuncu.sakatMi = false;
          iyilesenlerRaporu.add(oyuncu.isim);
        }
      } 
      else {
        double sakatlikSansi = 1.0;
        if (oyuncu.gorunurKarakter.contains(KarakterOzelligi.hirsli)) { sakatlikSansi += 2.0; }
        if (oyuncu.gorunurKarakter.contains(KarakterOzelligi.sakatligaMeyilli)) { sakatlikSansi *= 5; }
        if (random.nextDouble() * 100 < sakatlikSansi) {  
          oyuncu.sakatMi = true;
          oyuncu.sakatlikSuresi = random.nextInt(6) + 2;
          sakatlananlarRaporu.add("${oyuncu.isim} (${oyuncu.sakatlikSuresi} hafta)");
          if(oyuncu.piyasaDegeri > 10000000) {
            tumHaberler.insert(0, Haber(tip: HaberTipi.sakatlik, baslik: "KÖTÜ HABER!", detay: "${oyuncu.kulup ?? 'Bir oyuncu'}'nun yildizi ${oyuncu.isim}, ${oyuncu.sakatlikSuresi} hafta sahalardan uzak kalacak.", hafta: mevcutHafta, sezon: mevcutSezon));
             _yorumUret('SAKATLIK_HABERI', oyuncu: oyuncu);
          }
        }
      }
      oyuncu.ilgiPuani = (oyuncu.ilgiPuani - 2).clamp(0, 100);
      
      double populeriteDususu = 0.1;
      final sosyalMedyaMng = ajans.personelListesi.whereType<SosyalMedyaMenajeri>().firstOrNull;
      if (sosyalMedyaMng != null) {
        populeriteDususu *= (1 - (sosyalMedyaMng.etkilesimYetenegi / 200));
      }
      oyuncu.populerite = (oyuncu.populerite - populeriteDususu).clamp(0, 100);
    }
  }

  String? upgradeOffice() {
    final OfisOzellikleri? nextOffice = ajans.currentOffice.sonrakiOfis != null 
        ? OfisOzellikleri.getOzellikler(ajans.currentOffice.sonrakiOfis!) 
        : null;
    if (nextOffice == null) return "Zaten en yüksek ofis seviyesindesin!";
    if (ajans.butce < nextOffice.maliyet) return "Ofisi yükseltmek için yeterli bütçen yok. (${formatCurrency(nextOffice.maliyet)} gerekli)";
    if (ajans.sayginlik < nextOffice.sayginlikGereksinimi) return "Ofisi yükseltmek için yeterli sayginliğa sahip değilsin. (${nextOffice.sayginlikGereksinimi} sayginlik gerekli)";
    ajans.butce -= nextOffice.maliyet;
    ajans.currentOfficeLevel = nextOffice.seviye;
    return "Tebrikler! Ofisini '${nextOffice.isim}' seviyesine yükselttin. Yeni kapasitelerini kullanabilirsin!";
  }

  Map<String, dynamic> satinAlLuksEsya(Oyuncu oyuncu, LuksEsyaOzellikleri esya) {
    if (ajans.butce < esya.maliyet) return {"success": false, "message": "Ajans bütçen bu eşyayi almaya yetmez. (${formatCurrency(esya.maliyet)} gerekli)"};
    if (oyuncu.sahipOlunanLuksEsyalar.contains(esya.tip)) return {"success": false, "message": "${oyuncu.isim} zaten bu eşyaya sahip."};
    ajans.butce -= esya.maliyet;
    oyuncu.sahipOlunanLuksEsyalar.add(esya.tip);
    String etkiSonucu = esya.etkiUygula(oyuncu, this);
    return {"success": true, "message": etkiSonucu};
  }
  
  Map<String, dynamic> ozelTedaviUygula(Oyuncu oyuncu) {
    if (!oyuncu.sakatMi) return {"success": false, "message": "${oyuncu.isim} zaten sakat değil."};
    int tedaviMaliyeti = oyuncu.sakatlikSuresi * 2000;
    if (ajans.butce < tedaviMaliyeti) return {"success": false, "message": "Özel tedavi için yeterli bütçen yok! (${formatCurrency(tedaviMaliyeti)} gerekli)"};
    if (aksiyonPuani < 1) return {"success": false, "message": "Yeterli Aksiyon Puani (AP) yok!"};
    aksiyonPuani--;
    ajans.butce -= tedaviMaliyeti;
    int azaltilanSure = (oyuncu.sakatlikSuresi / 2).ceil();
    oyuncu.sakatlikSuresi -= azaltilanSure;
    if (oyuncu.sakatlikSuresi <= 0) {
      oyuncu.sakatMi = false;
      iyilesenlerRaporu.add("${oyuncu.isim} (Özel Tedavi ile)");
    }
    oyuncu.moral = (oyuncu.moral + 15).clamp(0, 100);
    oyuncu.sadakat = (oyuncu.sadakat + 10).clamp(0, 100);
    return {"success": true, "message": "${oyuncu.isim} için özel tedavi ayarlandi. Sakatlik süresi $azaltilanSure hafta kisaldi! (Maliyet: -${formatCurrency(tedaviMaliyeti)}, Moral +15, Sadakat +10)"};
  }
  
  Map<String, dynamic> pazarlikYap(TransferTeklifi orijinalTeklif, int yeniTeklifMiktari) {
    final teklifYapanKulupAdi = orijinalTeklif.teklifYapanKulup;
    final Kulup? teklifYapanKulup = tumKulupler[teklifYapanKulupAdi];
    if (teklifYapanKulup == null) { return {"success": false, "message": "HATA: Kulüp bulunamadi."}; }
    if (yeniTeklifMiktari <= orijinalTeklif.transferBedeli) { return {"success": false, "message": "Karşi teklif, orijinal tekliften daha yüksek olmali!"}; }
    if (aksiyonPuani < 1) { return {"success": false, "message": "Pazarlik yapmak için yeterli Aksiyon Puani (AP) yok!"}; }
    
    aksiyonPuani--;

    final oyuncu = orijinalTeklif.oyuncu;
    double kabulSansi = 90.0; 

    double artisOrani = yeniTeklifMiktari / orijinalTeklif.transferBedeli;
    kabulSansi -= (artisOrani * 35.0); 

    kabulSansi -= (oyuncu.kisilik.hirs - 10) * 0.75; 
    kabulSansi += (oyuncu.kisilik.sadakat - 10) * 0.75;

    int iliskiPuani = ajans.kulupIliskileri[teklifYapanKulupAdi] ?? 0;
    kabulSansi += iliskiPuani * 0.25;
    Bolge? kulupUlkesi = getBolgeFromLig(teklifYapanKulup.lig);
    if (kulupUlkesi != null) {
      int hakimiyetPuani = ajans.bolgeHakimiyeti[kulupUlkesi] ?? 0;
      kabulSansi += hakimiyetPuani * 0.10;
    }
    kabulSansi += ajans.sayginlik * 0.05;

    final finansDanismani = ajans.personelListesi.whereType<FinansDanismani>().firstOrNull;
    if (finansDanismani != null) {
       kabulSansi += finansDanismani.pazarlikGucu / 10;
    }
    
    kabulSansi = kabulSansi.clamp(5.0, 95.0); 
    
    double masadanKalkmaSansi = (artisOrani - 1.0) * 50.0;
    double zar = random.nextDouble() * 100;
    
    ajans.gelenTransferTeklifleri.remove(orijinalTeklif); 
    
    String message = "";

    if (zar < kabulSansi) {
      final yeniTeklif = orijinalTeklif.kopyalaVeGuncelle(yeniTransferBedeli: yeniTeklifMiktari);
      ajans.gelenTransferTeklifleri.add(yeniTeklif);
      message = "$teklifYapanKulupAdi, ${formatCurrency(yeniTeklifMiktari)} olan karşi teklifini kabul etti! Harika iş!";
      gorevBildirimleri.add("✅ Başarili Pazarlik! $message");
      return {"success": true, "pazarlikSonucu": "kabul", "message": message};
    } else if (zar < kabulSansi + masadanKalkmaSansi) {
      ajans.iliskiGelistir(teklifYapanKulupAdi, -5);
      message = "$teklifYapanKulupAdi, istediğin rakami çok yüksek buldu ve pazarlik masasindan kalkti! Teklifi kaybettin. (İlişki -5)";
      
      final mevcutKulupItibari = tumKulupler[oyuncu.kulup]?.itibar ?? 0;
      if (oyuncu.kisilik.hirs > 15 && teklifYapanKulup.itibar > (mevcutKulupItibari + 5)) {
        oyuncu.moral = (oyuncu.moral - 15).clamp(0, 100);
        message += " Oyuncun, büyük bir kulübe gitme şansini kaçirdiği için hayal kirikliğina uğradi! (Moral -15)";
      }
      gorevBildirimleri.add("❌ Pazarlik Çöktü! $teklifYapanKulupAdi masadan kalkti!");
      return {"success": true, "pazarlikSonucu": "kalkti", "message": message};
    } else {
      ajans.gelenTransferTeklifleri.add(orijinalTeklif);
      message = "$teklifYapanKulupAdi karşi teklifini reddetti ancak eski teklifleri hala masada.";
      gorevBildirimleri.add("⚠️ $message");
      return {"success": true, "pazarlikSonucu": "red", "message": message};
    }
  }

  List<Personel> personelAdaylariOlustur() {
    List<Personel> adaylar = [];
    final tumPersonelTurleri = PersonelTuru.values;
    
    late int minSeviye, maxSeviye;
    if (ajans.sayginlik < 25) { minSeviye = 1; maxSeviye = 2; } 
    else if (ajans.sayginlik < 60) { minSeviye = 2; maxSeviye = 4; } 
    else { minSeviye = 3; maxSeviye = 5; }

    for (int i = 0; i < 4; i++) {
      int seviye = minSeviye + random.nextInt(maxSeviye - minSeviye + 1);
      final secilenTur = tumPersonelTurleri[random.nextInt(tumPersonelTurleri.length)];

      final ulkeListesi = Bolge.values.toList();
      final secilenUlke = ulkeListesi[random.nextInt(ulkeListesi.length)];
      final secilenAdListesi = adHavuzlari[secilenUlke];
      final secilenSoyadListesi = soyadHavuzlari[secilenUlke];

      if (secilenAdListesi == null || secilenSoyadListesi == null) continue;

      final rastgeleAd = secilenAdListesi[random.nextInt(secilenAdListesi.length)];
      final rastgeleSoyad = secilenSoyadListesi[random.nextInt(secilenSoyadListesi.length)];
      final isim = "$rastgeleAd $rastgeleSoyad";
      
      int toplamYetenekPuani = seviye * 30 + random.nextInt(20);
      int yetenek1 = (toplamYetenekPuani * (0.4 + random.nextDouble() * 0.2)).round();
      int yetenek2 = toplamYetenekPuani - yetenek1;

      switch(secilenTur) {
        case PersonelTuru.scout:
          final tumMevkiler = Mevki.values.toList()..shuffle();
          adaylar.add(Scout(isim: isim, seviye: seviye, gozlemYetenegi: yetenek1, agYetenegi: yetenek2, uzmanlikAlanlari: tumMevkiler.take(random.nextInt(2)+1).toList()));
          break;
        case PersonelTuru.finansDanismani:
          adaylar.add(FinansDanismani(isim: isim, seviye: seviye, pazarlikGucu: yetenek1, yatirimBilgisi: yetenek2));
          break;
        case PersonelTuru.halklaIliskilerUzmani:
          adaylar.add(HalklaIliskilerUzmani(isim: isim, seviye: seviye, medyaIliskileri: yetenek1, krizYonetimi: yetenek2));
          break;
        case PersonelTuru.avukat:
          adaylar.add(Avukat(isim: isim, seviye: seviye, sozlesmeHukuku: yetenek1, cezaHukuku: yetenek2));
          break;
        case PersonelTuru.sosyalMedyaMenajeri:
          adaylar.add(SosyalMedyaMenajeri(isim: isim, seviye: seviye, etkilesimYetenegi: yetenek1, trendTakibi: yetenek2));
          break;
      }
    }
    return adaylar;
  }
  
  void sezonuBitir() {
  for (var lig in ligler) {
    if (lig.kulupler.isEmpty) continue;
    final siraliPuanDurumu = lig.siraliPuanDurumu;
    final sampiyonKulup = siraliPuanDurumu.first.kulup;
    final sonuncuKulup = siraliPuanDurumu.last.kulup;
    sampiyonKulup.itibar = (sampiyonKulup.itibar + 3).clamp(0, 100);
    sampiyonKulup.kadroGucu = (sampiyonKulup.kadroGucu + 5).clamp(0, 100);
    tumHaberler.insert(0, Haber(tip: HaberTipi.odul, baslik: "ŞAMPİYON!", detay: "🏆 ${lig.isim} ligini ${sampiyonKulup.isim} şampiyon olarak tamamladi!", hafta: mevcutHafta, sezon: mevcutSezon));
    for (var oyuncu in ajans.oyuncular.where((o) => o.kulup == sampiyonKulup.isim)) {
      oyuncu.moral = (oyuncu.moral + 20).clamp(0, 100);
      oyuncu.sadakat = (oyuncu.sadakat + 10).clamp(0, 100);
      gorevBildirimleri.add("🎉 Oyuncun ${oyuncu.isim}, ${sampiyonKulup.isim} ile şampiyonluk yaşadi! (Moral+20, Sadakat+10)");
    }
    sonuncuKulup.itibar = (sonuncuKulup.itibar - 4).clamp(0, 100);
    sonuncuKulup.kadroGucu = (sonuncuKulup.kadroGucu - 6).clamp(0, 100);
    for (var oyuncu in ajans.oyuncular.where((o) => o.kulup == sonuncuKulup.isim)) {
      oyuncu.moral = (oyuncu.moral - 30).clamp(0, 100);
      gorevBildirimleri.add("😞 Oyuncun ${oyuncu.isim}, ${sonuncuKulup.isim} ile küme düştü! (Moral -30)");
    }
    Oyuncu? golKrali; int maxGol = 0;
    Oyuncu? asistKrali; int maxAsist = 0;
    final ligdekiOyuncularimiz = ajans.oyuncular.where((o) => o.kulup != null && tumKulupler[o.kulup]?.lig == lig.isim);
    for (var oyuncu in ligdekiOyuncularimiz) {
      if (oyuncu.sezonlukGol > maxGol) { maxGol = oyuncu.sezonlukGol; golKrali = oyuncu; }
      if (oyuncu.sezonlukAsist > maxAsist) { maxAsist = oyuncu.sezonlukAsist; asistKrali = oyuncu; }
    }
    if (golKrali != null && maxGol > 0) {
      tumHaberler.insert(0, Haber(tip: HaberTipi.odul, baslik: "GOL KRALI!", detay: "👑 ${lig.isim} Gol Krali: ${golKrali.isim} ($maxGol Gol)!", hafta: mevcutHafta, sezon: mevcutSezon));
      golKrali.piyasaDegeri = (golKrali.piyasaDegeri * 1.25).round();
      golKrali.takipciSayisi += 250000;
      golKrali.moral = 100;
      golKrali.populerite = (golKrali.populerite + 20).clamp(0, 100);
    }
    if (asistKrali != null && maxAsist > 0) {
      tumHaberler.insert(0, Haber(tip: HaberTipi.odul, baslik: "ASİST KRALI!", detay: "🎯 ${lig.isim} Asist Krali: ${asistKrali.isim} ($maxAsist Asist)!", hafta: mevcutHafta, sezon: mevcutSezon));
      asistKrali.piyasaDegeri = (asistKrali.piyasaDegeri * 1.15).round();
      asistKrali.takipciSayisi += 100000;
      asistKrali.populerite = (asistKrali.populerite + 15).clamp(0, 100);
    }
  }
  _yeniSponsorlukOdemeleriniYap();

  _oyuncuGorevleriniKontrolEt();

  final tumOyuncular = [...ajans.oyuncular, ...rakipAjanslar.expand((ajans) => ajans.oyuncular)];
  for (var oyuncu in tumOyuncular) {
    if (oyuncu.kulup != null && oyuncu.sezonlukMacSayisi > 0) {
      oyuncu.kariyerGecmisi.add(KariyerGecmisi(sezon: mevcutSezon, kulupAdi: oyuncu.kulup!, macSayisi: oyuncu.sezonlukMacSayisi, golSayisi: oyuncu.sezonlukGol, asistSayisi: oyuncu.sezonlukAsist));
    }
    oyuncu.sezonlukIstatistikleriSifirla();
    oyuncu.akliCelindi = false;
  }
  
  oyuncuGelisiminiUygula();
  ajans.butce -= ajans.toplamPersonelMaasi;
  for (var lig in ligler) {
    lig.puanDurumunuSifirla();
    lig.fiksturOlustur();
  }
  mevcutSezon++;
  mevcutHafta = 1;
}
  
void _oyuncuGorevleriniKontrolEt() {
  for (var oyuncu in ajans.oyuncular) {
    if (oyuncu.aktifGorev == null) continue;

    if (oyuncu.aktifGorev!.sonTarihHafta <= toplamGecenHafta) {
      final gorev = oyuncu.aktifGorev!;
      
      if (gorev is GolHedefiGorevi) {
        if (oyuncu.sezonlukGol >= gorev.hedefGolSayisi) {
          oyuncu.moral = 100;
          oyuncu.sadakat = (oyuncu.sadakat + 15).clamp(0, 100);
          oyuncu.ilgiPuani = (oyuncu.ilgiPuani + 20).clamp(0, 100);
          gorevBildirimleri.add("✅ ${oyuncu.isim}, koyduğun ${gorev.hedefGolSayisi} gol hedefini aşti! (Moral Tavan, Sadakat+15)");
        } else {
          oyuncu.moral = (oyuncu.moral - 20).clamp(0, 100);
          oyuncu.sadakat = (oyuncu.sadakat - 5).clamp(0, 100);
          gorevBildirimleri.add("❌ ${oyuncu.isim}, koyduğun ${gorev.hedefGolSayisi} gol hedefine ulaşamadi. (Moral -20, Sadakat -5)");
        }
      }
      
      oyuncu.aktifGorev = null;
    }
  }
}

  void oyuncuGelisiminiUygula() {
  if (ajans.oyuncular.isEmpty) return;

  final Map<String, List<Oyuncu>> liderlerByKulup = {};
  final liderler = ajans.oyuncular.where((p) => p.yas > 28 && p.gorunurKarakter.contains(KarakterOzelligi.lider));
  for (var lider in liderler) {
    if (lider.kulup != null) {
      if (!liderlerByKulup.containsKey(lider.kulup!)) {
        liderlerByKulup[lider.kulup!] = [];
      }
      liderlerByKulup[lider.kulup!]!.add(lider);
    }
  }

  for (var oyuncu in ajans.oyuncular) {
    oyuncu.yas++;
    int eskiGuc = oyuncu.genelGuc;

    if (oyuncu.yas < 22 && oyuncu.kulup != null && liderlerByKulup.containsKey(oyuncu.kulup!)) {
      final takimdakiLiderler = liderlerByKulup[oyuncu.kulup!]!;
      takimdakiLiderler.sort((a, b) => b.kisilik.profesyonellik.compareTo(a.kisilik.profesyonellik));
      final mentor = takimdakiLiderler.first;

      if (mentor.kisilik.profesyonellik > oyuncu.kisilik.profesyonellik && random.nextDouble() < 0.20) {
        oyuncu.kisilik = OyuncuKarakteri(
          hirs: oyuncu.kisilik.hirs,
          sadakat: oyuncu.kisilik.sadakat,
          profesyonellik: (oyuncu.kisilik.profesyonellik + 1).clamp(1, 20),
          baskiyaDayaniklilik: oyuncu.kisilik.baskiyaDayaniklilik,
          tartismacilik: oyuncu.kisilik.tartismacilik
        );
        gorevBildirimleri.add("✨ ${oyuncu.isim}, ${mentor.isim}'in mentorluğunda daha profesyonel hale geldi!");
      }
    }

    oyuncu.yetenekSkorlari.forEach((yetenekAdi, eskiDeger) {
      int yeniDeger = eskiDeger;
      double gelisimSansi = 0;

      if (oyuncu.yas < 24) {
        int gelisimPotansiyeli = oyuncu.potansiyel - oyuncu.genelGuc;
        if (gelisimPotansiyeli <= 0) {
          gelisimSansi = 0;
        } else {
          gelisimSansi = 15.0 + (gelisimPotansiyeli * 1.5);
        }
      } 
      else if (oyuncu.yas >= 30) {
        double dususSansi = (oyuncu.yas - 29) * 3.0; 
        if (yetenekAdi == 'Hiz' || yetenekAdi == 'Güç') {
          dususSansi *= 1.5;
        }
        dususSansi *= (1.5 - (oyuncu.kisilik.profesyonellik / 20.0));
        if (random.nextDouble() * 100 < dususSansi) {
          yeniDeger--;
        }
      }

      if (oyuncu.yas < 28 && gelisimSansi > 0) { 
        double profesyonellikBonusu = (oyuncu.kisilik.profesyonellik - 10) * 1.5;
        double hirsBonusu = (oyuncu.kisilik.hirs - 10) * 1.0;
        double ilgiBonusu = oyuncu.ilgiPuani / 10.0;
        double gorunurKarakterBonusu = 0;
        if(oyuncu.gorunurKarakter.contains(KarakterOzelligi.caliskan)) gorunurKarakterBonusu += 15.0;
        if(oyuncu.gorunurKarakter.contains(KarakterOzelligi.tembel)) gorunurKarakterBonusu -= 25.0;
        gelisimSansi += profesyonellikBonusu + hirsBonusu + ilgiBonusu + gorunurKarakterBonusu;
        if (random.nextDouble() * 100 < gelisimSansi.clamp(1, 75)) {
           yeniDeger++;
        }
      }
      oyuncu.yetenekSkorlari[yetenekAdi] = yeniDeger.clamp(1, 99);
    });

    int yeniGuc = oyuncu.genelGuc;
    int gelisimFarki = yeniGuc - eskiGuc;
    if(gelisimFarki > 0) {
      double populeriteBonusu = gelisimFarki * 2.0;
      final prUzmani = ajans.personelListesi.whereType<HalklaIliskilerUzmani>().firstOrNull;
      if (prUzmani != null) {
        populeriteBonusu *= (1 + (prUzmani.medyaIliskileri / 200));
      }
      oyuncu.takipciSayisi += (gelisimFarki * 5000) + random.nextInt(10000);
      oyuncu.populerite = (oyuncu.populerite + populeriteBonusu).clamp(0, 100);
      ajans.takipciSayisi += (gelisimFarki * 100) + random.nextInt(500);
    }
     _piyasaDegeriHesapla(oyuncu);
  }
} 