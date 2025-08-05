// lib/models/dunya_olayi.dart

class DunyaOlayi {
  final String id;
  final String baslik;
  final String haberMetni;
  final DunyaOlayiSartlari? sartlar;
  final DunyaOlayiSonuclari? sonuclar;

  DunyaOlayi({
    required this.id,
    required this.baslik,
    required this.haberMetni,
    this.sartlar,
    this.sonuclar,
  });

  factory DunyaOlayi.fromJson(Map<String, dynamic> json) {
    return DunyaOlayi(
      id: json['id'],
      baslik: json['baslik'],
      haberMetni: json['haber_metni'],
      sartlar: json.containsKey('sartlar')
          ? DunyaOlayiSartlari.fromJson(json['sartlar'])
          : null,
      sonuclar: json.containsKey('sonuclar')
          ? DunyaOlayiSonuclari.fromJson(json['sonuclar'])
          : null,
    );
  }
}

class DunyaOlayiSartlari {
  final int? minKulupItibar;
  final int? maxKulupItibar;
  final String? kulupOzellikSarti;
  final String? kulupLigPozisyonSarti;
  final int? minRakipAjansSayginlik;

  DunyaOlayiSartlari({
    this.minKulupItibar,
    this.maxKulupItibar,
    this.kulupOzellikSarti,
    this.kulupLigPozisyonSarti,
    this.minRakipAjansSayginlik,
  });

  factory DunyaOlayiSartlari.fromJson(Map<String, dynamic> json) {
    return DunyaOlayiSartlari(
      minKulupItibar: json['min_kulup_itibar'],
      maxKulupItibar: json['max_kulup_itibar'],
      kulupOzellikSarti: json['kulup_ozellik_sarti'],
      kulupLigPozisyonSarti: json['kulup_lig_pozisyon_sarti'],
      minRakipAjansSayginlik: json['min_rakip_ajans_sayginlik'],
    );
  }
}

class DunyaOlayiSonuclari {
  final KulupEtkisi? kulupEtkisi;
  final KulupOyuncuEtkisi? kuluptekiOyuncularaEtki;
  final RakipAjansEtkisi? rakipAjansEtkisi;

  DunyaOlayiSonuclari({
    this.kulupEtkisi,
    this.kuluptekiOyuncularaEtki,
    this.rakipAjansEtkisi,
  });

  factory DunyaOlayiSonuclari.fromJson(Map<String, dynamic> json) {
    return DunyaOlayiSonuclari(
      kulupEtkisi: json.containsKey('kulup_etkisi')
          ? KulupEtkisi.fromJson(json['kulup_etkisi'])
          : null,
      kuluptekiOyuncularaEtki: json.containsKey('kulupteki_oyunculara_etki')
          ? KulupOyuncuEtkisi.fromJson(json['kulupteki_oyunculara_etki'])
          : null,
      rakipAjansEtkisi: json.containsKey('rakip_ajans_etkisi')
          ? RakipAjansEtkisi.fromJson(json['rakip_ajans_etkisi'])
          : null,
    );
  }
}

// Sonuçların alt kategorileri için yardımcı sınıflar
class KulupEtkisi {
  final int? butceKategorisiArtis;
  final int? itibarArtis;
  final String? yeniOzellikEkle;

  KulupEtkisi({this.butceKategorisiArtis, this.itibarArtis, this.yeniOzellikEkle});

  factory KulupEtkisi.fromJson(Map<String, dynamic> json) {
    return KulupEtkisi(
      butceKategorisiArtis: json['butce_kategorisi_artis'],
      itibarArtis: json['itibar_artis'],
      yeniOzellikEkle: json['yeni_ozellik_ekle'],
    );
  }
}

class KulupOyuncuEtkisi {
  final List<int>? moralDegisimAraligi;
  final String? statusDegisimi;

  KulupOyuncuEtkisi({this.moralDegisimAraligi, this.statusDegisimi});

  factory KulupOyuncuEtkisi.fromJson(Map<String, dynamic> json) {
    return KulupOyuncuEtkisi(
      moralDegisimAraligi: json.containsKey('moral_degisim_araligi') 
          ? List<int>.from(json['moral_degisim_araligi']) 
          : null,
      statusDegisimi: json['status_degisimi'],
    );
  }
}

class RakipAjansEtkisi {
  final int? sayginlikArtis;
  final List<int>? butceArtisAraligi;

  RakipAjansEtkisi({this.sayginlikArtis, this.butceArtisAraligi});

  factory RakipAjansEtkisi.fromJson(Map<String, dynamic> json) {
    return RakipAjansEtkisi(
      sayginlikArtis: json['sayginlik_artis'],
      butceArtisAraligi: json.containsKey('butce_artis_araligi') 
          ? List<int>.from(json['butce_artis_araligi']) 
          : null,
    );
  }
}