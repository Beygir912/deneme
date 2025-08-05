enum YorumTipi { Olumlu, Olumsuz, Notr, Haber }

class SosyalMedyaYorumu {
  final String yazar; // Örn: "Spor Yorumcusu", "Taraftar", "Rakip Taraftar"
  final String yazarHesap; // Örn: "@gazeteci_ahmet", "@fanatik_taraftar123"
  final String metin;
  final YorumTipi tip;
  final int hafta;
  final int sezon;

  SosyalMedyaYorumu({
    required this.yazar,
    required this.yazarHesap,
    required this.metin,
    required this.tip,
    required this.hafta,
    required this.sezon,
  });
}