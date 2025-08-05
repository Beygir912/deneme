import 'oyuncu.dart';
import 'enums.dart';

class TransferTeklifi {
  final Oyuncu oyuncu;
  final String teklifYapanKulup;
  
  final int transferBedeli;
  final int teklifEdilenMaas;
  final int kontratSuresiYil;
  final TakimRolu teklifEdilenRol;
  final int? serbestKalmaBedeli;
  final double sonrakiSatistanPay;
  
  final bool pazarligaKapali;

  TransferTeklifi({
    required this.oyuncu,
    required this.teklifYapanKulup,
    required this.transferBedeli,
    required this.teklifEdilenMaas,
    required this.kontratSuresiYil,
    required this.teklifEdilenRol,
    this.serbestKalmaBedeli,
    this.sonrakiSatistanPay = 0.0,
    this.pazarligaKapali = false,
  });

  // ----- YENİ EKLENEN METOT -----
  // Bu metot, mevcut teklifin bir kopyasını oluşturur ama
  // transfer bedelini yeni bir değerle günceller.
  TransferTeklifi kopyalaVeGuncelle({int? yeniTransferBedeli}) {
    return TransferTeklifi(
      oyuncu: this.oyuncu,
      teklifYapanKulup: this.teklifYapanKulup,
      transferBedeli: yeniTransferBedeli ?? this.transferBedeli, // Eğer yeni bedel verilirse onu kullan, yoksa eskisini.
      teklifEdilenMaas: this.teklifEdilenMaas,
      kontratSuresiYil: this.kontratSuresiYil,
      teklifEdilenRol: this.teklifEdilenRol,
      serbestKalmaBedeli: this.serbestKalmaBedeli,
      sonrakiSatistanPay: this.sonrakiSatistanPay,
      pazarligaKapali: this.pazarligaKapali,
    );
  }
}