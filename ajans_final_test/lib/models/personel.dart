// lib/models/personel.dart (DÜZELTİLMİŞ)
import 'enums.dart';

// Ana Personel Sınıfı
abstract class Personel {
  final String isim;
  final int seviye;
  final int maas;
  final PersonelRolu rol; // DÜZELTİLDİ: 'tur' -> 'rol', 'PersonelTuru' -> 'PersonelRolu'

  Personel({required this.isim, required this.seviye, required this.maas, required this.rol});
}

//--- UZMAN PERSONEL SINIFLARI (MERKEZİ ENUM'A GÜNCELLENDİ) ---

class Scout extends Personel {
  int gozlemYetenegi;
  int agYetenegi;
  List<Mevki> uzmanlikAlanlari;
  bool musaitMi;

  Scout({
    required super.isim,
    required super.seviye,
    required this.gozlemYetenegi,
    required this.agYetenegi,
    this.uzmanlikAlanlari = const [],
    this.musaitMi = true,
  }) : super(maas: (seviye * 1000 + (gozlemYetenegi + agYetenegi) * 50).round(), rol: PersonelRolu.scout);
}

class FinansDanismani extends Personel {
  int pazarlikGucu;
  int yatirimBilgisi;

  FinansDanismani({
    required super.isim,
    required super.seviye,
    required this.pazarlikGucu,
    required this.yatirimBilgisi,
  }) : super(maas: (seviye * 1200 + (pazarlikGucu + yatirimBilgisi) * 60).round(), rol: PersonelRolu.finansDanismani);
}

class HalklaIliskilerUzmani extends Personel {
  int medyaIliskileri;
  int krizYonetimi;

  HalklaIliskilerUzmani({
    required super.isim,
    required super.seviye,
    required this.medyaIliskileri,
    required this.krizYonetimi,
  }) : super(maas: (seviye * 900 + (medyaIliskileri + krizYonetimi) * 45).round(), rol: PersonelRolu.halklaIliskilerUzmani);
}

class Avukat extends Personel {
  int sozlesmeHukuku;
  int cezaHukuku;

  Avukat({
    required super.isim,
    required super.seviye,
    required this.sozlesmeHukuku,
    required this.cezaHukuku,
  }) : super(maas: (seviye * 1500 + (sozlesmeHukuku + cezaHukuku) * 70).round(), rol: PersonelRolu.avukat);
}

class SosyalMedyaMenajeri extends Personel {
  int etkilesimYetenegi;
  int trendTakibi;

  SosyalMedyaMenajeri({
    required super.isim,
    required super.seviye,
    required this.etkilesimYetenegi,
    required this.trendTakibi,
  }) : super(maas: (seviye * 800 + (etkilesimYetenegi + trendTakibi) * 40).round(), rol: PersonelRolu.sosyalMedyaMenajeri);
}