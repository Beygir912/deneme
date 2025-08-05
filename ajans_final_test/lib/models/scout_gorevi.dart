import 'personel.dart';
import 'enums.dart';

class ScoutGorevi {
  final Scout gorevliScout;
  final Bolge hedefUlke;
  final Mevki arananMevki;
  final int sureHafta;
  int kalanSureHafta;

  ScoutGorevi({
    required this.gorevliScout,
    required this.hedefUlke,
    required this.arananMevki,
    required this.sureHafta,
  }) : kalanSureHafta = sureHafta;
}