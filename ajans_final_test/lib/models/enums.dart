// lib/models/enums.dart (NİHAİ VE TAMAMEN MERKEZİLEŞTİRİLMİŞ HALİ)

// Genel Enums
enum Bolge {
  turkiye, avropa, guneyAmerika, asya, afrika, kuzeyAmerika, almanya, brezilya,
  arjantin, hollanda, fransa, ingiltere, nijerya, ispanya, italya, diger
}

extension BolgeExtension on Bolge {
  String get displayName {
    switch (this) {
      case Bolge.turkiye: return "Türkiye";
      case Bolge.avropa: return "Avrupa";
      case Bolge.guneyAmerika: return "Güney Amerika";
      case Bolge.asya: return "Asya";
      case Bolge.afrika: return "Afrika";
      case Bolge.kuzeyAmerika: return "Kuzey Amerika";
      default: return name[0].toUpperCase() + name.substring(1);
    }
  }
}

enum Mevki { forvet, ortasaha, defans, kaleci, kanat }
enum Ayak { sag, sol, cift }

// Oyuncu Odaklı Enums
enum Motivasyon { kupa, para, sadakat, aile, kisiselGelisim, medyaIlgi, gosteris, saygi }
enum Karakter {
  lider, caliskan, yaratici, bencil, tembel, uyumlu, gecimsiz, hirsli,
  sadik, medyaDostu, sakatligaMeyilli, profesyonel
}
enum Potansiyel { normal, gelecekVadeden, jenerasyonOyuncusu, siradan }
enum OyuncuDurumu {
  klubundeMutlu, ayrilmakIstiyor, sozlesmeGorusmesinde, takimAriyor,
  kiralik, sakat, mutsuz, emekliOlacak
}
enum TakimRolu { kilitOyuncu, rotasyon, gelecekVadeden, yedek }
enum SozlesmeSartiTipi { yok, avrupayaTransfer }

// Ajans ve Yönetim Odaklı Enums
enum OfisSeviyesi { kucukOfis, ortaOlcekliOfis, buyukPlaza, globalMerkez }
enum PersonelRolu {
  scout, finansDanismani, halklaIliskilerUzmani, avukat, sosyalMedyaMenajeri
}
enum FinansalDurum { iflasinEsiginde, zorDurumda, stabil, iyi, zengin }
enum SponsorTuru { forma, stadyum, kisisel, turnuva, yerel }

// Olay ve Kriz Odaklı Enums
enum OlayTipi { kisisel, takim, medya, finansal, global }
enum KrizTipi {
  performansDusus, sozlesmeAnlasmazligi, medyaSkandali, sakatlik,
  takimIciAnlasmazlik, finansalZorluk
}
enum TalepTipi { maasZammi, dahaCokOynamak, baskaKulubeTransfer, dahaBuyukKulup, mutsuz }
enum TalepDurumu { yeni, sozVerildi, cozuldu, reddedildi } // YENİ EKLENDİ

// İletişim ve Pazarlık Enumları
enum KonusmaTepkisi { olumlu, notr, olumsuz, agresif, motiveEdici }
enum PazarlikStratejisi { yumusak, dengeli, sert, blof, tavizkar } // DÜZELTİLDİ: blöf -> blof

// Diğer Enums
enum HaberTipi { normalTransfer, buyukTransfer, surprizSonuc, sakatlik, odul, dunyaGundemi }
enum YapayZekaProfili { yildizOdakli, agresif, gencAvcisi, dengeli, pasif }
enum TeknikDirektorProfili { gencOdakli, tecrubeOdakli, formaGore, dengeli } // YENİ EKLENDİ
enum LuksEsyaTipi { sporAraba, markaSaat, ozelVilla, ozelAntrenor } // YENİ EKLENDİ
// lib/models/enums.dart dosyasının en altına ekle
extension TakimRoluExtension on TakimRolu {
  String get displayName {
    switch (this) {
      case TakimRolu.kilitOyuncu: return "Kilit Oyuncu";
      case TakimRolu.rotasyon: return "Rotasyon";
      case TakimRolu.gelecekVadeden: return "Gelecek Vadeden";
      case TakimRolu.yedek: return "Yedek";
    }
  }
}