// lib/models/yasam_tarzi.dart (DÜZELTİLMİŞ)
import '../oyun.dart';
import 'oyuncu.dart';
import 'enums.dart';

class LuksEsyaOzellikleri {
  final LuksEsyaTipi tip;
  final String isim;
  final int maliyet;
  final String etkiAciklamasi;
  final String Function(Oyuncu, Oyun) etkiUygula;

  LuksEsyaOzellikleri({
    required this.tip,
    required this.isim,
    required this.maliyet,
    required this.etkiAciklamasi,
    required this.etkiUygula,
  });

  // DÜZELTİLDİ: Tüm LuksEsyaTipi ve Motivasyon enum'ları lowerCamelCase yapıldı.
  static final Map<LuksEsyaTipi, LuksEsyaOzellikleri> esyalar = {
    LuksEsyaTipi.sporAraba: LuksEsyaOzellikleri(
      tip: LuksEsyaTipi.sporAraba,
      isim: "Hızlı Spor Araba",
      maliyet: 200000,
      etkiAciklamasi: "Oyuncunun popülaritesini, moralini ve takipçi sayısını artırır.",
      etkiUygula: (oyuncu, oyun) {
        int moralBonusu = 10;
        double populeriteBonusu = 3.0;
        if (oyuncu.motivasyon == Motivasyon.gosteris) {
          moralBonusu *= 2;
          populeriteBonusu *= 2;
        }
        oyuncu.moral = (oyuncu.moral + moralBonusu).clamp(0, 100);
        oyuncu.populerite = (oyuncu.populerite + populeriteBonusu).clamp(0, 100);
        return "${oyuncu.isim} yeni arabasıyla ilgi odağı oldu! (Moral +$moralBonusu, Popülerite +${populeriteBonusu.toStringAsFixed(1)})";
      },
    ),
    LuksEsyaTipi.markaSaat: LuksEsyaOzellikleri(
      tip: LuksEsyaTipi.markaSaat,
      isim: "Prestijli Saat",
      maliyet: 50000,
      etkiAciklamasi: "Ajans saygınlığını artırır ve oyuncunun sadakatini pekiştirir.",
      etkiUygula: (oyuncu, oyun) {
        int sadakatBonusu = 5;
        int sayginlikBonusu = 1;
        if (oyuncu.gorunurKarakter.contains(Karakter.sadik) || oyuncu.motivasyon == Motivasyon.saygi) {
          sadakatBonusu = 10;
          sayginlikBonusu = 2;
        }
        oyuncu.sadakat = (oyuncu.sadakat + sadakatBonusu).clamp(0, 100);
        oyun.ajans.sayginlik = (oyun.ajans.sayginlik + sayginlikBonusu).clamp(0, 100);
        return "Bu şık hediye, ${oyuncu.isim}'in sana olan bağlılığını artırdı. (Sadakat +$sadakatBonusu, Ajans Saygınlığı +$sayginlikBonusu)";
      },
    ),
    LuksEsyaTipi.ozelVilla: LuksEsyaOzellikleri(
      tip: LuksEsyaTipi.ozelVilla,
      isim: "Geniş Aile Villası",
      maliyet: 800000,
      etkiAciklamasi: "Oyuncunun moralini tavan yaptırır ve uzun süreli sadakat sağlar.",
      etkiUygula: (oyuncu, oyun) {
        int moralBonusu = 20;
        int sadakatBonusu = 15;
        if (oyuncu.motivasyon == Motivasyon.aile) {
          moralBonusu = 35;
          sadakatBonusu = 25;
        }
        oyuncu.moral = (oyuncu.moral + moralBonusu).clamp(0, 100);
        oyuncu.sadakat = (oyuncu.sadakat + sadakatBonusu).clamp(0, 100);
        return "${oyuncu.isim} ve ailesi yeni villasına bayıldı! (Moral +$moralBonusu, Sadakat +$sadakatBonusu)";
      },
    ),
    LuksEsyaTipi.ozelAntrenor: LuksEsyaOzellikleri(
        tip: LuksEsyaTipi.ozelAntrenor,
        isim: "Kişisel Antrenör Tut",
        maliyet: 100000,
        etkiAciklamasi: "Oyuncunun gelişimini hızlandırır ve sakatlık riskini düşürür.",
        etkiUygula: (oyuncu, oyun) {
          oyuncu.ilgiPuani = (oyuncu.ilgiPuani + 20).clamp(0, 100);
          int moralBonusu = 5;
          if (oyuncu.gorunurKarakter.contains(Karakter.caliskan)) {
            moralBonusu = 15;
          }
          oyuncu.moral = (oyuncu.moral + moralBonusu).clamp(0, 100);
          return "${oyuncu.isim}, kariyerine yaptığın bu yatırımdan çok etkilendi. (İlgi +20, Moral +$moralBonusu)";
        }
    ),
  };
}