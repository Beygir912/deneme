// lib/models/kulup_pazarligi.dart (DÜZELTİLMİŞ)
import 'oyuncu.dart';
import 'kulup.dart';
import 'enums.dart';

class KulupPazarligi {
  final Oyuncu oyuncu;
  final Kulup hedefKulup;
  final int ajansSayginligi;
  final int kulupIliskisi;
  final int bolgeHakimiyeti;

  final bool serbestOyuncuMu;

  final int ilkTeklif_TransferBedeli;
  final int ilkTeklif_ImzaParasi;
  final int ilkTeklif_Maas;
  final TakimRolu ilkTeklif_Rol;

  late int bizimTeklif_ImzaParasi;
  late double bizimTeklif_KomisyonYuzdesi;
  late int bizimTeklif_Maas;
  late int bizimTeklif_KontratSuresi;
  late TakimRolu bizimTeklif_Rol;
  late double bizimTeklif_SonrakiSatisPayi;
  
  late int anlasma_TransferBedeli;
  late int anlasma_ImzaParasi;
  late int anlasma_Maas;
  late int anlasma_KontratSuresi;
  late TakimRolu anlasma_Rol;
  late double anlasma_SonrakiSatisPayi;
  late double anlasma_KomisyonYuzdesi;

  double kabulEtmeSansi = 50.0;

  KulupPazarligi.kulubuVar({
    required this.oyuncu,
    required this.hedefKulup,
    required this.ajansSayginligi,
    required this.kulupIliskisi,
    required this.bolgeHakimiyeti,
    required int ilkTransferBedeli,
    required int ilkMaas,
    required int ilkKontratSuresi,
    required TakimRolu ilkRol,
    double ilkSonrakiSatisPayi = 0.0,
  }) :
    serbestOyuncuMu = false,
    ilkTeklif_TransferBedeli = ilkTransferBedeli,
    ilkTeklif_ImzaParasi = 0,
    ilkTeklif_Maas = ilkMaas,
    ilkTeklif_Rol = ilkRol
  {
    bizimTeklif_ImzaParasi = 0;
    bizimTeklif_KomisyonYuzdesi = 10.0;
    bizimTeklif_Maas = ilkTeklif_Maas;
    bizimTeklif_KontratSuresi = ilkKontratSuresi;
    bizimTeklif_Rol = ilkTeklif_Rol;
    bizimTeklif_SonrakiSatisPayi = ilkSonrakiSatisPayi;
    
    anlasma_TransferBedeli = ilkTeklif_TransferBedeli;
    anlasma_ImzaParasi = bizimTeklif_ImzaParasi;
    anlasma_Maas = bizimTeklif_Maas;
    anlasma_KontratSuresi = bizimTeklif_KontratSuresi;
    anlasma_Rol = bizimTeklif_Rol;
    anlasma_SonrakiSatisPayi = bizimTeklif_SonrakiSatisPayi;
    anlasma_KomisyonYuzdesi = bizimTeklif_KomisyonYuzdesi;
  }
  
  KulupPazarligi.serbestOyuncuIcin({
    required this.oyuncu,
    required this.hedefKulup,
    required this.ajansSayginligi,
    required this.kulupIliskisi,
    required this.bolgeHakimiyeti,
  }) :
    serbestOyuncuMu = true,
    ilkTeklif_TransferBedeli = 0,
    ilkTeklif_ImzaParasi = (oyuncu.piyasaDegeri * 0.1).round().clamp(1000, 10000000),
    ilkTeklif_Maas = (oyuncu.piyasaDegeri / 150).round().clamp(500, 500000),
    // DÜZELTİLDİ: TakimRolu.Yedek -> TakimRolu.yedek
    ilkTeklif_Rol = TakimRolu.yedek
  {
      bizimTeklif_ImzaParasi = ilkTeklif_ImzaParasi;
      bizimTeklif_KomisyonYuzdesi = 15.0;
      bizimTeklif_Maas = ilkTeklif_Maas;
      bizimTeklif_KontratSuresi = 3;
      bizimTeklif_Rol = ilkTeklif_Rol;
      bizimTeklif_SonrakiSatisPayi = 0.0;

      anlasma_TransferBedeli = 0;
      anlasma_ImzaParasi = bizimTeklif_ImzaParasi;
      anlasma_Maas = bizimTeklif_Maas;
      anlasma_KontratSuresi = bizimTeklif_KontratSuresi;
      anlasma_Rol = bizimTeklif_Rol;
      anlasma_SonrakiSatisPayi = bizimTeklif_SonrakiSatisPayi;
      anlasma_KomisyonYuzdesi = bizimTeklif_KomisyonYuzdesi;
  }

  void pazarligiKabulEttir() {
    anlasma_ImzaParasi = bizimTeklif_ImzaParasi;
    anlasma_Maas = bizimTeklif_Maas;
    anlasma_KontratSuresi = bizimTeklif_KontratSuresi;
    anlasma_Rol = bizimTeklif_Rol;
    anlasma_SonrakiSatisPayi = bizimTeklif_SonrakiSatisPayi;
    anlasma_KomisyonYuzdesi = bizimTeklif_KomisyonYuzdesi;
  }
  
  void sansiHesapla() {
    double temelPuan = 60.0;

    if (serbestOyuncuMu) {
      double imzaParasiFarki = (bizimTeklif_ImzaParasi - ilkTeklif_ImzaParasi).toDouble();
      if (oyuncu.piyasaDegeri > 0) {
        temelPuan -= (imzaParasiFarki / (oyuncu.piyasaDegeri * 0.1)) * 10.0;
      }
    } else {
      double komisyonFarki = bizimTeklif_KomisyonYuzdesi - 10.0;
      temelPuan -= komisyonFarki * 2.0;

      double payFarki = bizimTeklif_SonrakiSatisPayi - 0.0;
      temelPuan -= payFarki * 1.5;
    }

    double maasFarki = (bizimTeklif_Maas - ilkTeklif_Maas).toDouble();
    if (ilkTeklif_Maas > 0) {
      temelPuan -= (maasFarki / (ilkTeklif_Maas * 0.1)) * 5.0;
    }
    
    int rolFarki = bizimTeklif_Rol.index - ilkTeklif_Rol.index; 
    temelPuan += rolFarki * 8.0;

    temelPuan += kulupIliskisi * 0.3;
    temelPuan += bolgeHakimiyeti * 0.1;
    temelPuan += ajansSayginligi * 0.1;

    kabulEtmeSansi = temelPuan.clamp(5.0, 95.0);
  }
}