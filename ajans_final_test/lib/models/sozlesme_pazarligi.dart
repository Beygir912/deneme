// lib/models/sozlesme_pazarligi.dart (DÜZELTİLMİŞ)
import 'oyuncu.dart';
import 'enums.dart';

class SozlesmePazarligi {
  final Oyuncu oyuncu;
  final int ajansSayginligi;
  final int bolgeHakimiyeti;
  final double oyuncuPazarlikGucu;
  
  late final double idealMaasKomisyonu;
  late final double idealTransferKomisyonu;
  late final int idealImzaBonusu;
  late final int idealTazminat;
  
  late final double enKotuMaasKomisyonu;
  late final double enKotuTransferKomisyonu;
  late final int enKotuTazminat;

  late double teklifMaasKomisyonu;
  late double teklifTransferKomisyonu;
  late int teklifImzaBonusu;
  late int teklifTazminat;

  double kabulEtmeSansi = 50.0;
  
  double maasPuani = 0;
  double transferPuani = 0;
  double bonusPuani = 0;
  double tazminatPuani = 0;

  SozlesmePazarligi({
    required this.oyuncu,
    required this.ajansSayginligi,
    required this.bolgeHakimiyeti,
  }) : oyuncuPazarlikGucu = (1.0 - ((ajansSayginligi * 0.7) + (bolgeHakimiyeti * 0.3)) / 100.0).clamp(0.2, 1.0) {
    idealMaasKomisyonu = (12.0 - (oyuncu.potansiyel - 70) / 10).clamp(5, 12);
    idealTransferKomisyonu = (18.0 - (oyuncu.potansiyel - 70) / 8).clamp(8, 18);
    // DÜZELTİLDİ: Motivasyon.Saygi -> Motivasyon.saygi
    idealImzaBonusu = (oyuncu.motivasyon == Motivasyon.saygi || oyuncu.potansiyel > 85) ? (oyuncu.piyasaDegeri * 0.1).round() : 0;
    idealTazminat = (oyuncu.piyasaDegeri * 0.2).round();
    
    enKotuMaasKomisyonu = 25.0;
    enKotuTransferKomisyonu = 30.0;
    enKotuTazminat = (idealTazminat * 2.5).round();

    teklifMaasKomisyonu = (idealMaasKomisyonu + (5 * oyuncuPazarlikGucu)).clamp(5, 25);
    teklifTransferKomisyonu = (idealTransferKomisyonu + (7 * oyuncuPazarlikGucu)).clamp(5, 30);
    teklifImzaBonusu = 0;
    teklifTazminat = (idealTazminat * (1.0 + oyuncuPazarlikGucu)).round();
  }
  
  double _hesaplaPuan(double mevcutDeger, double idealDeger, double enKotuDeger, double enIyiDeger) {
    if (mevcutDeger <= idealDeger) {
      if (mevcutDeger <= enIyiDeger) return 120.0;
      double pozitifAralik = idealDeger - enIyiDeger;
      if (pozitifAralik <= 0) return 100.0;
      double pozitifFark = idealDeger - mevcutDeger;
      return 100.0 + (pozitifFark / pozitifAralik) * 20.0;
    } else {
      if (mevcutDeger >= enKotuDeger) return 0.0;
      double negatifAralik = enKotuDeger - idealDeger;
      double negatifFark = mevcutDeger - idealDeger;
      return 100.0 * (1 - (negatifFark / negatifAralik));
    }
  }

  void puaniHesapla() {
    maasPuani = _hesaplaPuan(teklifMaasKomisyonu, idealMaasKomisyonu, enKotuMaasKomisyonu, 5.0);
    transferPuani = _hesaplaPuan(teklifTransferKomisyonu, idealTransferKomisyonu, enKotuTransferKomisyonu, 5.0);
    
    double maxBonus = idealImzaBonusu > 0 ? idealImzaBonusu * 2.0 : 100000.0;
    bonusPuani = (teklifImzaBonusu / maxBonus) * 120.0;
        
    if (teklifTazminat <= idealTazminat) {
      tazminatPuani = 100.0 + ((idealTazminat - teklifTazminat) / (idealTazminat > 0 ? idealTazminat : 1)) * 20.0;
    } else {
      tazminatPuani = _hesaplaPuan(teklifTazminat.toDouble(), idealTazminat.toDouble(), enKotuTazminat.toDouble(), 0.0);
    }
    
    maasPuani = maasPuani.clamp(0.0, 120.0);
    transferPuani = transferPuani.clamp(0.0, 120.0);
    bonusPuani = bonusPuani.clamp(0.0, 120.0);
    tazminatPuani = tazminatPuani.clamp(0.0, 120.0);

    // DÜZELTİLDİ: Motivasyon.Para -> Motivasyon.para
    double maasAgirligi = (oyuncu.motivasyon == Motivasyon.para) ? 3.0 : 1.5;
    double transferAgirligi = 1.5;
    double bonusAgirligi = (oyuncu.motivasyon == Motivasyon.para) ? 2.5 : 1.0;
    double tazminatAgirligi = 1.0;

    double toplamPuan = (maasPuani * maasAgirligi) + 
                        (transferPuani * transferAgirligi) +
                        (bonusPuani * bonusAgirligi) +
                        (tazminatPuani * tazminatAgirligi);
                        
    double toplamAgirlik = maasAgirligi + transferAgirligi + bonusAgirligi + tazminatAgirligi;
    double temelKabulSansi = toplamPuan / toplamAgirlik;
    
    double gucFaktoru = 0.7 + (1.0 - oyuncuPazarlikGucu) * 0.3;
    kabulEtmeSansi = (temelKabulSansi * gucFaktoru).clamp(5.0, 95.0);
  }
}