// lib/models/ajans.dart (DÜZELTİLMİŞ)
import 'oyuncu.dart';
import 'personel.dart';
import 'sponsor.dart';
import 'ofis.dart';
import 'scout_gorevi.dart';
import 'transfer_teklifi.dart';
import '../utils/formatters.dart';
import 'enums.dart';

class Ajans {
  String ajansAdi;
  int butce;
  int sayginlik;
  List<Oyuncu> oyuncular;
  Map<String, int> kulupIliskileri;
  List<Personel> personelListesi;
  int takipciSayisi;
  List<SponsorlukAnlasmasi> ajansSponsorluklari;
  OfisSeviyesi currentOfficeLevel;
  List<ScoutGorevi> aktifScoutGorevleri;
  List<TransferTeklifi> gelenTransferTeklifleri;

  Map<Bolge, int> bolgeHakimiyeti;
  Map<String, int> rakipAjansIliskileri;

  Ajans({required this.ajansAdi, this.butce = 50000, this.sayginlik = 10})
      : oyuncular = [],
        kulupIliskileri = {},
        rakipAjansIliskileri = {},
        personelListesi = [],
        takipciSayisi = 100,
        ajansSponsorluklari = [],
        aktifScoutGorevleri = [],
        gelenTransferTeklifleri = [],
        currentOfficeLevel = OfisSeviyesi.kucukOfis, // DÜZELTİLDİ
        bolgeHakimiyeti = {
          for (var bolge in Bolge.values)
            bolge: (bolge == Bolge.turkiye) ? 5 : 0, // DÜZELTİLDİ
        };

  void personelIseAl(Personel yeniPersonel) {
    personelListesi.add(yeniPersonel);
    _personelListesiniSirala();
  }

  Map<String, dynamic> personelKov(Personel personel) {
    if (!personelListesi.contains(personel)) {
      return {"success": false, "message": "${personel.isim} zaten senin personelin değil."};
    }
    if (personel is Scout && !personel.musaitMi) {
      return {"success": false, "message": "${personel.isim} şu anda bir görevde, kovulamaz!"};
    }
    int tazminat = personel.maas * 12;
    if (butce < tazminat) {
      return {"success": false, "message": "Tazminat ödemek için yeterli bütçen yok! (${formatCurrency(tazminat)} gerekli)"};
    }
    int sayginlikDususu = 5;
    butce -= tazminat;
    sayginlik = (sayginlik - sayginlikDususu).clamp(0, 100);
    personelListesi.remove(personel);
    _personelListesiniSirala();
    return {
      "success": true,
      "message": "${personel.isim} işten çıkarıldı. Tazminat: -${formatCurrency(tazminat)}, Saygınlık: -$sayginlikDususu."
    };
  }

  void _personelListesiniSirala() {
    personelListesi.sort((a, b) {
      // personel.dart'taki tur->rol değişikliğine uyum sağlandı
      int rolKiyaslama = a.rol.index.compareTo(b.rol.index); // DÜZELTİLDİ
      if (rolKiyaslama != 0) return rolKiyaslama;
      return b.seviye.compareTo(a.seviye);
    });
  }

  OfisOzellikleri get currentOffice => OfisOzellikleri.getOzellikler(currentOfficeLevel);

  int get maxOyuncuKapasitesi => currentOffice.oyuncuKapasitesi;

  int get maxScoutSlotlari => currentOffice.scoutSlotlari;
  int get maxFinansDanismaniSlotlari => currentOffice.finansDanismaniSlotlari;
  int get maxHalklaIliskilerSlotlari => currentOffice.halklaIliskilerSlotlari;
  int get maxAvukatSlotlari => currentOffice.avukatSlotlari;
  int get maxSosyalMedyaSlotlari => currentOffice.sosyalMedyaSlotlari;

  int get mevcutScoutSayisi => personelListesi.whereType<Scout>().length;
  int get mevcutFinansDanismaniSayisi => personelListesi.whereType<FinansDanismani>().length;
  int get mevcutHalklaIliskilerSayisi => personelListesi.whereType<HalklaIliskilerUzmani>().length;
  int get mevcutAvukatSayisi => personelListesi.whereType<Avukat>().length;
  int get mevcutSosyalMedyaSayisi => personelListesi.whereType<SosyalMedyaMenajeri>().length;

  String? oyuncuImzala(Oyuncu yeniOyuncu) {
    if (oyuncular.length >= maxOyuncuKapasitesi) {
      return "Ajans kapasiten dolu! Daha fazla oyuncu temsil edemezsin. Ofisini yükselterek kapasiteni artır.";
    }
    oyuncular.add(yeniOyuncu);
    return null;
  }

  Map<String, dynamic> feshetSozlesme(Oyuncu oyuncu) {
    if (!oyuncular.contains(oyuncu)) {
      return {"success": false, "message": "${oyuncu.isim} zaten senin oyuncun değil."};
    }
    int tazminatMiktari = ((oyuncu.kalanSozlesmeSuresiHafta / 52) * (oyuncu.piyasaDegeri * 0.1)).round();
    if (tazminatMiktari < 10000) tazminatMiktari = 10000;
    int sayginlikDususu = 10;
    butce -= tazminatMiktari;
    sayginlik = (sayginlik - sayginlikDususu).clamp(0, 100);
    oyuncular.remove(oyuncu);
    return {"success": true, "message": "${oyuncu.isim} ile sözleşme feshedildi. Tazminat: -${formatCurrency(tazminatMiktari)}€, Saygınlık: -$sayginlikDususu. Oyuncunun moral ve sadakati ciddi şekilde etkilendi."};
  }

  void iliskiGelistir(String kulupAdi, int puan) {
    if (!kulupIliskileri.containsKey(kulupAdi)) {
      kulupIliskileri[kulupAdi] = 0;
    }
    kulupIliskileri[kulupAdi] = (kulupIliskileri[kulupAdi]! + puan).clamp(-100, 100);
  }

  int get enIyiScoutSeviyesi {
    final scoutlar = personelListesi.whereType<Scout>();
    if (scoutlar.isEmpty) return 0;
    return scoutlar.map((s) => s.seviye).reduce((a, b) => a > b ? a : b);
  }

  int get toplamPersonelMaasi {
    if (personelListesi.isEmpty) return 0;
    return personelListesi.map((p) => p.maas).reduce((a, b) => a + b);
  }
}