import 'package:app_dinix/widgets/fluxo_etapas_opcoes.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a data oferece hoje ou outro dia e mostra o dia escolhido', (
    tester,
  ) async {
    DateTime? escolhida;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: opcoesData(
            data: DateTime(2020, 3, 15),
            onEscolher: (d) => escolhida = d,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('15/03/2020'), findsOneWidget);
    expect(find.text('Ontem'), findsNothing);
    expect(find.text('Amanhã'), findsNothing);

    await tester.tap(find.text('Hoje'));
    await tester.pumpAndSettle();

    final agora = DateTime.now();
    expect(escolhida, DateTime(agora.year, agora.month, agora.day));
  });

  group('ValorEtapa', () {
    late TextEditingController controller;

    Future<void> montar(WidgetTester tester) async {
      controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (_, setState) => ValorEtapa(
                controller: controller,
                onChanged: () => setState(() {}),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('os atalhos somam a partir de zero', (tester) async {
      await montar(tester);

      await tester.tap(find.text('+50'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+100'));
      await tester.pumpAndSettle();

      expect(controller.text, '150,00');
    });

    testWidgets('limpar só aparece com valor', (tester) async {
      await montar(tester);
      expect(find.bySemanticsLabel('Limpar valor'), findsNothing);

      await tester.tap(find.text('+10'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Limpar valor'));
      await tester.pumpAndSettle();

      expect(controller.text, isEmpty);
    });
  });

  testWidgets('a opção avisa o toque e marca a escolhida', (tester) async {
    var tocou = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OpcaoEtapa(
            titulo: 'Hoje',
            selecionada: true,
            onTap: () => tocou = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hoje'));
    await tester.pumpAndSettle();

    expect(tocou, isTrue);
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale).last).scale, 1);
  });
}
