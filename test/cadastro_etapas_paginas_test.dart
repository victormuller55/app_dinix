import 'package:app_dinix/models/emprestimo_model.dart';
import 'package:app_dinix/pages/carteiras/banco/cadastro_emprestimo_page.dart';
import 'package:app_dinix/pages/carteiras/banco/cadastro_investimento_page.dart';
import 'package:app_dinix/pages/carteiras/cartoes/detalhe_cartao/cadastro_fatura_cartao_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _abrir(WidgetTester tester, Widget tela) async {
  await tester.pumpWidget(MaterialApp(home: tela));
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('investimento chega à revisão com o nome digitado', (
    tester,
  ) async {
    await _abrir(tester, const CadastroInvestimentoPage(instituicao: 'Nubank'));

    await _tocar(tester, '+100');
    await _tocar(tester, 'Continuar');
    await tester.enterText(find.byType(TextFormField), 'Tesouro Selic');
    await tester.pumpAndSettle();
    await _tocar(tester, 'Continuar');
    await _tocar(tester, 'Continuar');

    expect(find.text('Está tudo certo?'), findsOneWidget);
    expect(find.text('Tesouro Selic'), findsOneWidget);
    expect(find.text('R\$ 100,00'), findsOneWidget);
  });

  testWidgets('fatura nova começa pelo mês e aceita valor zerado', (
    tester,
  ) async {
    await _abrir(
      tester,
      const CadastroFaturaCartaoPage(
        idCartao: '1',
        anoSugerido: 2026,
        mesSugerido: 11,
      ),
    );

    expect(find.text('Novembro'), findsOneWidget);
    await _tocar(tester, 'Continuar');
    await _tocar(tester, 'Continuar');

    expect(find.text('Novembro de 2026'), findsOneWidget);
  });

  testWidgets('empréstimo salvo abre na revisão com a opção de remover', (
    tester,
  ) async {
    await _abrir(
      tester,
      CadastroEmprestimoPage(
        idConta: '1',
        emprestimo: EmprestimoModel(
          id: '1',
          nome: 'Pessoal',
          valorParcela: 200,
          totalParcelas: 24,
          parcelasPagas: 3,
          diaVencimento: 10,
        ),
      ),
    );

    expect(find.text('Dados do empréstimo'), findsOneWidget);
    expect(find.text('3 de 24'), findsOneWidget);
    expect(find.text('Remover'), findsOneWidget);
  });
}
