// lib/models/lig.dart

import 'kulup.dart';
import 'lig_stats.dart';
import 'mac.dart';

class Lig {
  final String isim;
  final List<Kulup> kulupler;
  late Map<String, LeagueStats> puanDurumu; // Kulüp ismini key olarak kullanacağız
  late List<Mac> fikstur;

  Lig({required this.isim, required this.kulupler}) {
    puanDurumu = {for (var kulup in kulupler) kulup.isim: LeagueStats(kulup: kulup)};
    fikstur = [];
    fiksturOlustur();
  }

  // Sezon başında fikstürü oluşturacak metod
  void fiksturOlustur() {
    fikstur.clear();
    // Eğer kulüp sayısı tek ise, bir "bay" takımı ekle
    List<Kulup?> geciciKulupler = List.from(kulupler);
    if (geciciKulupler.length % 2 != 0) {
      geciciKulupler.add(null); // 'null' bay geçmeyi temsil eder
    }

    int turSayisi = geciciKulupler.length - 1;
    int macPerTur = geciciKulupler.length ~/ 2;

    for (int i = 0; i < turSayisi; i++) {
      for (int j = 0; j < macPerTur; j++) {
        Kulup? evSahibi = geciciKulupler[j];
        Kulup? deplasman = geciciKulupler[geciciKulupler.length - 1 - j];

        if (evSahibi != null && deplasman != null) {
          // 1. Yarı Fikstürü
          fikstur.add(Mac(evSahibi: evSahibi, deplasmanTakimi: deplasman, hafta: i + 1));
          // 2. Yarı Fikstürü (Rövanş)
          fikstur.add(Mac(evSahibi: deplasman, deplasmanTakimi: evSahibi, hafta: i + 1 + turSayisi));
        }
      }

      // Takımları döndür (ilk takım sabit kalır)
      Kulup? sonKulup = geciciKulupler.removeLast();
      geciciKulupler.insert(1, sonKulup);
    }
  }

  // Puan durumunu sıralı getiren yardımcı getter
  List<LeagueStats> get siraliPuanDurumu {
    var siraliListe = puanDurumu.values.toList();
    siraliListe.sort((a, b) {
      if (b.puan.compareTo(a.puan) != 0) {
        return b.puan.compareTo(a.puan); // Puana göre
      } else if (b.averaj.compareTo(a.averaj) != 0) {
        return b.averaj.compareTo(a.averaj); // Averaja göre
      } else {
        return b.atilanGol.compareTo(a.atilanGol); // Atılan gole göre
      }
    });
    return siraliListe;
  }
  
  // Sezon sonunda puan durumunu sıfırlama
  void puanDurumunuSifirla() {
     puanDurumu = {for (var kulup in kulupler) kulup.isim: LeagueStats(kulup: kulup)};
  }
}