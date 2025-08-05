// lib/models/ofis.dart (DÜZELTİLMİŞ)
import 'enums.dart';

class OfisOzellikleri {
  final OfisSeviyesi seviye;
  final String isim;
  final int maliyet;
  final int sayginlikGereksinimi;
  final int oyuncuKapasitesi;

  // ----- YENİ PERSONEL SLOTLARI -----
  final int scoutSlotlari;
  final int finansDanismaniSlotlari;
  final int halklaIliskilerSlotlari;
  final int avukatSlotlari;
  final int sosyalMedyaSlotlari;

  final OfisSeviyesi? sonrakiOfis;

  const OfisOzellikleri({
    required this.seviye,
    required this.isim,
    required this.maliyet,
    required this.sayginlikGereksinimi,
    required this.oyuncuKapasitesi,
    required this.scoutSlotlari,
    required this.finansDanismaniSlotlari,
    required this.halklaIliskilerSlotlari,
    required this.avukatSlotlari,
    required this.sosyalMedyaSlotlari,
    this.sonrakiOfis,
  });

  static OfisOzellikleri getOzellikler(OfisSeviyesi seviye) {
    return ozellikler[seviye]!;
  }

  // ----- TÜM ENUM DEĞERLERİ DÜZELTİLDİ -----
  static final Map<OfisSeviyesi, OfisOzellikleri> ozellikler = {
    OfisSeviyesi.kucukOfis: const OfisOzellikleri(
        seviye: OfisSeviyesi.kucukOfis,
        isim: "Küçük Ofis",
        maliyet: 0,
        sayginlikGereksinimi: 0,
        oyuncuKapasitesi: 5,
        scoutSlotlari: 1,
        finansDanismaniSlotlari: 0,
        halklaIliskilerSlotlari: 0,
        avukatSlotlari: 0,
        sosyalMedyaSlotlari: 1,
        sonrakiOfis: OfisSeviyesi.ortaOlcekliOfis),
    OfisSeviyesi.ortaOlcekliOfis: const OfisOzellikleri(
        seviye: OfisSeviyesi.ortaOlcekliOfis,
        isim: "Orta Ölçekli Ofis",
        maliyet: 100000,
        sayginlikGereksinimi: 30,
        oyuncuKapasitesi: 10,
        scoutSlotlari: 2,
        finansDanismaniSlotlari: 1,
        halklaIliskilerSlotlari: 1,
        avukatSlotlari: 0,
        sosyalMedyaSlotlari: 1,
        sonrakiOfis: OfisSeviyesi.buyukPlaza),
    OfisSeviyesi.buyukPlaza: const OfisOzellikleri(
        seviye: OfisSeviyesi.buyukPlaza,
        isim: "Büyük Plaza",
        maliyet: 500000,
        sayginlikGereksinimi: 60,
        oyuncuKapasitesi: 20,
        scoutSlotlari: 3,
        finansDanismaniSlotlari: 1,
        halklaIliskilerSlotlari: 1,
        avukatSlotlari: 1,
        sosyalMedyaSlotlari: 2,
        sonrakiOfis: OfisSeviyesi.globalMerkez),
    OfisSeviyesi.globalMerkez: const OfisOzellikleri(
        seviye: OfisSeviyesi.globalMerkez,
        isim: "Global Merkez",
        maliyet: 2000000,
        sayginlikGereksinimi: 85,
        oyuncuKapasitesi: 40,
        scoutSlotlari: 5,
        finansDanismaniSlotlari: 2,
        halklaIliskilerSlotlari: 2,
        avukatSlotlari: 2,
        sosyalMedyaSlotlari: 3,
        sonrakiOfis: null),
  };
}