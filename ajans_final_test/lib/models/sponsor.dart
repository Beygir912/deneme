import 'enums.dart'; // Bolge enum'unu kullanabilmek için

/// Bir sponsorluk teklifini veya aktif bir anlaşmayı temsil eden sınıf.
class SponsorlukAnlasmasi {
  final String markaAdi;
  final String sektor;
  final Bolge ulke;
  final int seviye; // Markanın prestij seviyesi (1: Yerel, 2: Ulusal, 3: Global)
  
  // Pazarlık edilebilir ve değişebilen alanlar
  double yillikUcret;
  int sure; // Yıl olarak
  double ajansKomisyonu; // Yüzde olarak (örn: 15.0 = %15)

  // Sadece imzalanmış anlaşmalar için kullanılır
  int? baslangicSezonu;

  SponsorlukAnlasmasi({
    required this.markaAdi,
    required this.sektor,
    required this.ulke,
    required this.seviye,
    required this.yillikUcret,
    required this.sure,
    required this.ajansKomisyonu,
    this.baslangicSezonu,
  });
}