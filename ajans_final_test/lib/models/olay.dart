// lib/models/olay.dart (DÜZELTİLMİŞ)
import 'enums.dart';
import 'oyuncu.dart';

// --- OYUNCU TALEP SİSTEMİ ---
class OyuncuTalep {
  final TalepTipi tip;
  TalepDurumu durum;
  final int olustuguHafta;
  int? sonTarihHafta;

  OyuncuTalep({
    required this.tip,
    this.durum = TalepDurumu.yeni, // DÜZELTİLDİ
    required this.olustuguHafta,
    this.sonTarihHafta,
  });
}

// --- DİNAMİK OLAY/KRİZ SİSTEMİ MODELLERİ ---
class OlaySartlari {
  final int? minSayginlik;
  final int? maxSayginlik;
  final OyuncuSartlari? oyuncuSartlari;

  OlaySartlari({this.minSayginlik, this.maxSayginlik, this.oyuncuSartlari});

  factory OlaySartlari.fromJson(Map<String, dynamic> json) {
    return OlaySartlari(
      minSayginlik: json['min_sayginlik'],
      maxSayginlik: json['max_sayginlik'],
      oyuncuSartlari: json.containsKey('oyuncu_sartlari')
          ? OyuncuSartlari.fromJson(json['oyuncu_sartlari'])
          : null,
    );
  }
}

class OyuncuSartlari {
  final int? maxYas;
  final int? minPopulerite;
  final int? maxProfesyonellik;

  OyuncuSartlari({this.maxYas, this.minPopulerite, this.maxProfesyonellik});

  factory OyuncuSartlari.fromJson(Map<String, dynamic> json) {
    return OyuncuSartlari(
      maxYas: json['max_yas'],
      minPopulerite: json['min_populerite'],
      maxProfesyonellik: json['max_profesyonellik'],
    );
  }
}

class OlaySonucu {
  final String? mesaj;
  final int? butceDegisimi;
  final int? sayginlikDegisimi;
  final String? basariSansiTuru;
  final OlaySonucuDetay? basarili;
  final OlaySonucuDetay? basarisiz;

  OlaySonucu({
    this.mesaj,
    this.butceDegisimi,
    this.sayginlikDegisimi,
    this.basariSansiTuru,
    this.basarili,
    this.basarisiz,
  });

  factory OlaySonucu.fromJson(Map<String, dynamic> json) {
    return OlaySonucu(
      mesaj: json['mesaj'],
      butceDegisimi: json['butce_degisimi'],
      sayginlikDegisimi: json['sayginlik_degisimi'],
      basariSansiTuru: json['basari_sansi'],
      basarili: json.containsKey('basarili')
          ? OlaySonucuDetay.fromJson(json['basarili'])
          : null,
      basarisiz: json.containsKey('basarisiz')
          ? OlaySonucuDetay.fromJson(json['basarisiz'])
          : null,
    );
  }
}

class OlaySonucuDetay {
  final String mesaj;
  final int? butceDegisimi;
  final int? sayginlikDegisimi;

  OlaySonucuDetay({required this.mesaj, this.butceDegisimi, this.sayginlikDegisimi});

  factory OlaySonucuDetay.fromJson(Map<String, dynamic> json) {
    return OlaySonucuDetay(
      mesaj: json['mesaj'],
      butceDegisimi: json['butce_degisimi'],
      sayginlikDegisimi: json['sayginlik_degisimi'],
    );
  }
}

class OlaySecenegi {
  final String metin;
  final OlaySonucu sonuclar;

  OlaySecenegi({required this.metin, required this.sonuclar});

  factory OlaySecenegi.fromJson(Map<String, dynamic> json) {
    return OlaySecenegi(
      metin: json['metin'],
      sonuclar: OlaySonucu.fromJson(json['sonuclar']),
    );
  }
}

class DinamikOlay {
  final String id;
  final String baslik;
  final String aciklama;
  final OlaySartlari? sartlar;
  final List<OlaySecenegi> secenekler;
  
  Oyuncu? ilgiliOyuncu;
  String? ilgiliRakipAjans;

  DinamikOlay({
    required this.id,
    required this.baslik,
    required this.aciklama,
    this.sartlar,
    required this.secenekler,
  });

  factory DinamikOlay.fromJson(Map<String, dynamic> json) {
    var seceneklerListesi = json['secenekler'] as List;
    List<OlaySecenegi> secenekler = seceneklerListesi.map((i) => OlaySecenegi.fromJson(i)).toList();

    return DinamikOlay(
      id: json['id'],
      baslik: json['baslik'],
      aciklama: json['aciklama'],
      sartlar: json.containsKey('sartlar')
          ? OlaySartlari.fromJson(json['sartlar'])
          : null,
      secenekler: secenekler,
    );
  }
}