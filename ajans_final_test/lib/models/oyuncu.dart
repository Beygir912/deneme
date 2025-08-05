// lib/models/oyuncu.dart (SON VE DOĞRU HALİ)
import 'dart:math';
import 'enums.dart';
import 'sponsor.dart';
import 'olay.dart'; // <<<--- EKSİK OLAN VE HATAYI ÇÖZEN SATIR

abstract class OyuncuGorevi {
  final String aciklama;
  final int sonTarihHafta;
  OyuncuGorevi({required this.aciklama, required this.sonTarihHafta});
}

class GolHedefiGorevi extends OyuncuGorevi {
  final int hedefGolSayisi;
  GolHedefiGorevi({required this.hedefGolSayisi, required int bitisHaftasi})
      : super(aciklama: "$hedefGolSayisi gol hedefine ulaş!", sonTarihHafta: bitisHaftasi);
}

class KariyerGecmisi {
  final int sezon;
  final String kulupAdi;
  final int macSayisi;
  final int golSayisi;
  final int asistSayisi;

  KariyerGecmisi({
    required this.sezon,
    required this.kulupAdi,
    required this.macSayisi,
    required this.golSayisi,
    required this.asistSayisi,
  });
}

class OyuncuKarakteri {
  final int hirs;
  final int sadakat;
  final int profesyonellik;
  final int baskiyaDayaniklilik;
  final int tartismacilik;

  OyuncuKarakteri({
    this.hirs = 10,
    this.sadakat = 10,
    this.profesyonellik = 10,
    this.baskiyaDayaniklilik = 10,
    this.tartismacilik = 10,
  });

  factory OyuncuKarakteri.rastgeleOlustur() {
    final random = Random();
    return OyuncuKarakteri(
      hirs: random.nextInt(15) + 5,
      sadakat: random.nextInt(15) + 5,
      profesyonellik: random.nextInt(15) + 5,
      baskiyaDayaniklilik: random.nextInt(15) + 5,
      tartismacilik: random.nextInt(10) + 1,
    );
  }
}

class Oyuncu {
  final String isim;
  int yas;
  final String mevki;
  final Bolge ulke;
  String? kulup;
  
  Map<String, int> yetenekSkorlari;
  int potansiyel;
  int piyasaDegeri;
  int maas;
  int kalanSozlesmeSuresiHafta;
  
  OyuncuKarakteri kisilik;
  List<Karakter> gorunurKarakter;
  Motivasyon motivasyon;
  int moral;
  int sadakat;
  double populerite;
  int takipciSayisi;
  bool sakatMi;
  int sakatlikSuresi;
  
  int ilgiPuani;
  bool akliCelindi;
  List<SponsorlukAnlasmasi> aktifSponsorluklar;
  List<LuksEsyaTipi> sahipOlunanLuksEsyalar;

  List<KariyerGecmisi> kariyerGecmisi;
  int sezonlukMacSayisi = 0;
  int sezonlukGol = 0;
  int sezonlukAsist = 0;
  int basariliMudahale = 0;
  int cleanSheets = 0;
  double sezonlukMacPuaniOrtalamasi = 0.0;
  List<double> macPuanlariGecmisi = [];

  int milliMacSayisi = 0;
  int milliGolSayisi = 0;

  TakimRolu takimRolu;
  SozlesmeSartiTipi sozlesmeSarti;
  int? sartinSonHaftasi;
  OyuncuTalep? aktifTalep; // Bu satır artık doğru çalışacak
  OyuncuGorevi? aktifGorev;

  Oyuncu({
    required this.isim,
    required this.yas,
    required this.mevki,
    required this.ulke,
    this.kulup,
    required this.yetenekSkorlari,
    required this.potansiyel,
    this.piyasaDegeri = 100000,
    this.maas = 1000,
    this.kalanSozlesmeSuresiHafta = 156,
    OyuncuKarakteri? kisilik,
    this.gorunurKarakter = const [],
    this.motivasyon = Motivasyon.kisiselGelisim,
    this.moral = 80,
    this.sadakat = 60,
    this.populerite = 10.0,
    this.takipciSayisi = 1000,
    this.sakatMi = false,
    this.sakatlikSuresi = 0,
    this.ilgiPuani = 0,
    this.akliCelindi = false,
    List<SponsorlukAnlasmasi>? aktifSponsorluklar,
    List<LuksEsyaTipi>? sahipOlunanLuksEsyalar,
    List<KariyerGecmisi>? kariyerGecmisi,
    this.takimRolu = TakimRolu.yedek,
    this.sozlesmeSarti = SozlesmeSartiTipi.yok,
    this.sartinSonHaftasi,
    this.aktifTalep,
    this.aktifGorev
  }) : this.kisilik = kisilik ?? OyuncuKarakteri.rastgeleOlustur(),
       this.aktifSponsorluklar = aktifSponsorluklar ?? [],
       this.sahipOlunanLuksEsyalar = sahipOlunanLuksEsyalar ?? [],
       this.kariyerGecmisi = kariyerGecmisi ?? [];

  int get genelGuc {
    if (yetenekSkorlari.isEmpty) return 60;
    return yetenekSkorlari.values.reduce((a, b) => a + b) ~/ yetenekSkorlari.length;
  }

 // lib/models/oyuncu.dart'taki metodu bununla değiştir

  void sezonlukIstatistikleriSifirla(){
    sezonlukMacSayisi = 0;
    sezonlukGol = 0;
    sezonlukAsist = 0;
    basariliMudahale = 0;
    cleanSheets = 0;
    // YENİ EKLENEN SIFIRLAMA
    sezonlukMacPuaniOrtalamasi = 0.0;
    macPuanlariGecmisi = [];
  }

  factory Oyuncu.fromJson(Map<String, dynamic> json) {
    Bolge ulkeEnum = Bolge.values.firstWhere(
      (e) => e.name.toLowerCase() == json['ulke'].toString().toLowerCase(),
      orElse: () => Bolge.turkiye
    );

    List<Karakter> karakterListesi = [];
    if (json['gorunurKarakter'] != null) {
      var karakterStringListesi = json['gorunurKarakter'] as List;
      karakterListesi = karakterStringListesi.map((karakterStr) {
        return Karakter.values.firstWhere(
          (e) => e.name.toLowerCase() == karakterStr.toString().toLowerCase(),
          orElse: () => Karakter.profesyonel
        );
      }).toList();
    }

    Motivasyon motivasyonEnum = Motivasyon.values.firstWhere(
      (e) => e.name.toLowerCase() == (json['motivasyon'] ?? 'kisiselGelisim').toString().toLowerCase(),
      orElse: () => Motivasyon.kisiselGelisim
    );

    return Oyuncu(
      isim: json['isim'],
      yas: json['yas'],
      mevki: json['mevki'],
      ulke: ulkeEnum,
      kulup: json['kulup'],
      yetenekSkorlari: Map<String, int>.from(json['yetenekSkorlari']),
      potansiyel: json['potansiyel'],
      gorunurKarakter: karakterListesi,
      motivasyon: motivasyonEnum,
      kisilik: OyuncuKarakteri.rastgeleOlustur()
    );
  }
}