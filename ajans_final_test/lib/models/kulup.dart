import 'oyuncu.dart';

class Kulup {
  String isim;
  String lig;
  int itibar;
  int butceKategorisi;
  List<Oyuncu> oyuncular;
  int? _kadroGucu; // Dahili olarak kadro gücünü saklamak için

  Kulup({
    required this.isim,
    required this.lig,
    required this.itibar,
    this.butceKategorisi = 1,
  }) : oyuncular = [];

  // Kadro gücü için hem getter hem de setter oluşturuyoruz
  int get kadroGucu {
    if (_kadroGucu != null) return _kadroGucu!; // Eğer manuel ayarlandıysa onu kullan

    // Değilse, oyunculara göre hesapla
    if (oyuncular.isEmpty) return (itibar * 0.7).round();
    
    var siraliOyuncular = List<Oyuncu>.from(oyuncular);
    siraliOyuncular.sort((a, b) => b.genelGuc.compareTo(a.genelGuc));
    var enIyi11 = siraliOyuncular.take(11);
    
    if (enIyi11.isEmpty) return (itibar * 0.7).round();
    
    var toplamGuc = enIyi11.map((p) => p.genelGuc).reduce((a, b) => a + b);
    return (toplamGuc / enIyi11.length).round();
  }

  set kadroGucu(int guc) {
    _kadroGucu = guc; // Dışarıdan kadro gücünü ayarlamak için
  }

  factory Kulup.fromJson(Map<String, dynamic> json) {
    return Kulup(
      isim: json['isim'],
      lig: json['lig'],
      itibar: json['itibar'],
      butceKategorisi: json['butceKategorisi'] ?? 1,
    );
  }
}