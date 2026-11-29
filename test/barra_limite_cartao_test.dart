import 'package:app_dinix/app_config/const/dinix_colors.dart';
import 'package:app_dinix/models/fatura_cartao_model.dart';
import 'package:app_dinix/pages/carteiras/cartoes/detalhe_cartao/barra_limite_cartao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

FaturaCartaoModel _fatura(int ano, int mes, double valor, String status) =>
    FaturaCartaoModel(ano: ano, mes: mes, valor: valor, status: status);

Future<List<double>> _largurasDosMeses(
  WidgetTester tester, {
  required double limite,
  required List<FaturaCartaoModel> faturas,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: 300,
          child: BarraLimiteCartao(limite: limite, faturas: faturas),
        ),
      ),
    ),
  );
  return tester
      .widgetList<ColoredBox>(find.byType(ColoredBox))
      .where((box) => DinixColors.series.contains(box.color))
      .map((box) => tester.getSize(find.byWidget(box)).width + 2)
      .toList();
}

void main() {
  test('cada mês consecutivo recebe uma cor diferente', () {
    final cores = [
      for (var mes = 1; mes <= 8; mes++)
        corDaFatura(_fatura(2026, mes, 10, 'proxima')),
    ];
    expect(cores.toSet(), hasLength(DinixColors.series.length));
  });

  test('a cor do mês não depende do status da fatura', () {
    expect(
      corDaFatura(_fatura(2026, 12, 10, 'atual')),
      corDaFatura(_fatura(2026, 12, 10, 'proxima')),
    );
  });

  test('a virada do ano mantém meses vizinhos com cores diferentes', () {
    expect(
      corDaFatura(_fatura(2026, 12, 10, 'proxima')),
      isNot(corDaFatura(_fatura(2027, 1, 10, 'proxima'))),
    );
  });

  test('formata o percentual do limite em pt-BR', () {
    expect(formataPercentualLimite(20.9, 500), '4,2%');
    expect(formataPercentualLimite(250, 500), '50%');
    expect(formataPercentualLimite(10, 0), isNull);
  });

  test('só mostra 100% com o limite realmente esgotado', () {
    expect(formataPercentualLimite(699.96, 700), '99,9%');
    expect(formataPercentualLimite(700, 700), '100%');
    expect(formataPercentualLimite(800, 700), '114,3%');
  });

  test('não exibe casa decimal zerada', () {
    expect(formataPercentualLimite(49.99, 100), '50%');
  });

  testWidgets('cada mês ocupa sua parte do limite', (tester) async {
    final larguras = await _largurasDosMeses(
      tester,
      limite: 500,
      faturas: [
        _fatura(2026, 11, 100, 'atual'),
        _fatura(2026, 12, 50, 'proxima'),
      ],
    );
    expect(larguras, [60, 30]);
  });

  testWidgets('os meses preenchem a altura da barra', (tester) async {
    await _largurasDosMeses(
      tester,
      limite: 500,
      faturas: [_fatura(2026, 11, 100, 'atual')],
    );
    final mes = tester
        .widgetList<ColoredBox>(find.byType(ColoredBox))
        .firstWhere((box) => DinixColors.series.contains(box.color));
    expect(tester.getSize(find.byWidget(mes)).height, 12);
  });

  testWidgets('faturas pagas e zeradas ficam fora da barra', (tester) async {
    final larguras = await _largurasDosMeses(
      tester,
      limite: 500,
      faturas: [
        _fatura(2026, 10, 200, 'paga'),
        _fatura(2026, 11, 0, 'atual'),
        _fatura(2026, 12, 50, 'proxima'),
      ],
    );
    expect(larguras, [30]);
  });

  testWidgets('acima do limite a barra não transborda', (tester) async {
    final larguras = await _largurasDosMeses(
      tester,
      limite: 100,
      faturas: [
        _fatura(2026, 11, 150, 'atual'),
        _fatura(2026, 12, 50, 'proxima'),
      ],
    );
    expect(larguras, [225, 75]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem limite e sem faturas desenha só o trilho', (tester) async {
    final larguras =
        await _largurasDosMeses(tester, limite: 0, faturas: const []);
    expect(larguras, isEmpty);
  });

  group('cor do banco', () {
    const fundoEscuro = Color(0xFF1C1C1C);
    const fundoClaro = Color(0xFFF0F0F0);

    test('mantém a cor que já aparece no fundo', () {
      const nubank = Color(0xFF820AD1);
      expect(corVisivelSobre(nubank, fundoEscuro), nubank);
    });

    test('clareia banco quase preto no tema escuro', () {
      final cor = corVisivelSobre(const Color(0xFF1A1A1A), fundoEscuro);
      expect(cor.computeLuminance(), greaterThan(0.2));
    });

    test('escurece banco muito claro no tema claro', () {
      const next = Color(0xFF00FF5F);
      final cor = corVisivelSobre(next, fundoClaro);
      expect(cor.computeLuminance(), lessThan(next.computeLuminance()));
    });
  });

  testWidgets('cada banco ocupa sua parte do limite', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 300,
            child: BarraLimiteBancos(
              limite: 1000,
              usos: [
                (banco: 'Nubank', usado: 500),
                (banco: 'Bradesco', usado: 100),
              ],
            ),
          ),
        ),
      ),
    );

    final trilho = DinixColors.textMuted.withValues(alpha: 0.2);
    final larguras = tester
        .widgetList<ColoredBox>(find.byType(ColoredBox))
        .where(
          (box) =>
              box.color != trilho && box.color != DinixColors.surfaceElevated,
        )
        .map((box) => tester.getSize(find.byWidget(box)).width + 2)
        .toList();
    expect(larguras, [150, 30]);
  });
}
