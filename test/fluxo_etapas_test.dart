import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late String nome;
  late bool credito;
  late int salvou;
  final fluxo = GlobalKey<FluxoEtapasState>();

  List<EtapaFluxo> etapas() => [
        EtapaFluxo(
          chave: 'nome',
          titulo: 'Qual é o nome?',
          explicacao: 'Explicação do nome',
          conteudo: () => const Text('Campo do nome'),
          revisao: {'Nome': nome},
          validar: () => nome.isEmpty ? 'Informe o nome' : null,
        ),
        EtapaFluxo(
          chave: 'pagamento',
          titulo: 'Como pagou?',
          explicacao: 'Explicação do pagamento',
          conteudo: () => const Text('Campo do pagamento'),
          revisao: {'Pagamento': credito ? 'Crédito' : 'Pix'},
        ),
        if (credito)
          EtapaFluxo(
            chave: 'cartao',
            titulo: 'Em qual cartão?',
            explicacao: 'Explicação do cartão',
            conteudo: () => const Text('Campo do cartão'),
            revisao: const {'Cartão': 'Não informado'},
            validar: () => 'Selecione um cartão',
          ),
      ];

  Future<void> montar(WidgetTester tester, {bool edicao = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FluxoEtapas(
          key: fluxo,
          titulo: 'Novo teste',
          etapas: etapas,
          edicao: edicao,
          tituloRevisao: 'Está tudo certo?',
          tituloSalvar: 'Cadastrar',
          onSalvar: () => salvou++,
          tituloExcluir: 'Remover',
          onExcluir: edicao ? () {} : null,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.tap(find.text(texto));
    await tester.pumpAndSettle();
  }

  setUp(() {
    nome = 'Ana';
    credito = false;
    salvou = 0;
  });

  testWidgets('segue etapa a etapa até a revisão e salva', (tester) async {
    await montar(tester);
    expect(find.text('Etapa 1 de 3'), findsOneWidget);

    await tocar(tester, 'Continuar');
    expect(find.text('Como pagou?'), findsOneWidget);

    await tocar(tester, 'Continuar');
    expect(find.text('Está tudo certo?'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);

    await tocar(tester, 'Cadastrar');
    expect(salvou, 1);
  });

  testWidgets('a revisão mostra o que mudou sem reconstruir a tela', (
    tester,
  ) async {
    await montar(tester);
    nome = 'Bia';

    await tocar(tester, 'Continuar');
    await tocar(tester, 'Continuar');

    expect(find.text('Bia'), findsOneWidget);
  });

  testWidgets('a edição abre na revisão, sem progresso', (tester) async {
    await montar(tester, edicao: true);

    expect(find.text('Está tudo certo?'), findsOneWidget);
    expect(find.text('Remover'), findsOneWidget);
    expect(find.textContaining('Etapa'), findsNothing);
  });

  testWidgets('uma etapa aberta da revisão volta para ela', (tester) async {
    await montar(tester, edicao: true);

    await tocar(tester, 'Pagamento');
    expect(find.text('Como pagou?'), findsOneWidget);

    await tocar(tester, 'Concluir');
    expect(find.text('Está tudo certo?'), findsOneWidget);
  });

  testWidgets('a pergunta que uma resposta abre vem antes da revisão', (
    tester,
  ) async {
    await montar(tester, edicao: true);
    await tocar(tester, 'Pagamento');

    credito = true;
    await tocar(tester, 'Concluir');

    expect(find.text('Em qual cartão?'), findsOneWidget);
  });

  testWidgets('a seta volta uma etapa', (tester) async {
    await montar(tester);
    await tocar(tester, 'Continuar');

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text('Qual é o nome?'), findsOneWidget);
  });

  testWidgets('a escolha avança sozinha depois de aparecer marcada', (
    tester,
  ) async {
    await montar(tester);

    fluxo.currentState!.avancarAposEscolha();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Como pagou?'), findsOneWidget);
  });
}
