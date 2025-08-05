import 'oyuncu.dart';

import 'enums.dart';

class RakipAjans {
  final String ajansAdi;
  int sayginlik;
  int butce;
  List<Oyuncu> oyuncular;
  final YapayZekaProfili profil;

  RakipAjans({
    required this.ajansAdi,
    required this.sayginlik,
    required this.butce,
    required this.profil,
    List<Oyuncu>? oyuncular,
  }) : oyuncular = oyuncular ?? [];

  int get toplamPiyasaDegeri {
    if (oyuncular.isEmpty) return 0;
    return oyuncular.map((p) => p.piyasaDegeri).reduce((a, b) => a + b);
  }
}