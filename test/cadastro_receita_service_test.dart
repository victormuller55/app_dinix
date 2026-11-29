import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/models/receita_model.dart';
import 'package:app_dinix/pages/receitas/cadastro_receita/cadastro_receita_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('entradaNoProximoMes', () {
    test('mantém o dia no mês seguinte', () {
      expect(entradaNoProximoMes(DateTime(2026, 11, 7)), DateTime(2026, 12, 7));
    });

    test('vira o ano', () {
      expect(entradaNoProximoMes(DateTime(2026, 12, 15)), DateTime(2027, 1, 15));
    });

    test('usa o último dia quando o mês seguinte é mais curto', () {
      expect(entradaNoProximoMes(DateTime(2026, 1, 31)), DateTime(2026, 2, 28));
    });
  });

  group('recebimentoDoProximoMes', () {
    final hoje = DateTime(2026, 11, 7);

    test('agenda no mesmo dia e vale só para o mês seguinte', () {
      final item = recebimentoDoProximoMes(ReceitaModel(valor: 100), hoje);

      expect(item.diaRecebimento, 7);
      expect(item.dataInicio, dateTimeParaIso(DateTime(2026, 12, 1)));
      expect(item.dataFim, dateTimeParaIso(DateTime(2026, 12, 31)));
    });

    test('ganho recorrente não tem fim', () {
      final item = recebimentoDoProximoMes(
        ReceitaModel(valor: 100, recorrente: true),
        hoje,
      );

      expect(item.dataFim, isNull);
    });
  });
}
