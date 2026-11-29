import 'package:app_dinix/widgets/seletor_data_nativo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final primeira = DateTime(2020);
  final ultima = DateTime(2030);

  test('mantém a data dentro do intervalo', () {
    final data = DateTime(2026, 11, 7);
    expect(dataNoIntervalo(data, primeira, ultima), data);
  });

  test('traz uma data antiga para o início do intervalo', () {
    expect(dataNoIntervalo(DateTime(2019), primeira, ultima), primeira);
  });

  test('traz uma data futura para o fim do intervalo', () {
    expect(dataNoIntervalo(DateTime(2031), primeira, ultima), ultima);
  });
}
