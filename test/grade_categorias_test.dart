import 'package:app_dinix/models/categoria_model.dart';
import 'package:app_dinix/widgets/grade_categorias.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final categorias = [
    CategoriaModel(id: '1', nome: 'Hobbies'),
    CategoriaModel(id: '2', nome: 'Casa'),
    CategoriaModel(id: '3', nome: 'Aluguel', idCategoriaPai: '2'),
  ];

  Future<List<CategoriaModel>> montar(
    WidgetTester tester, {
    String? idSelecionado,
  }) async {
    final escolhidas = <CategoriaModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: GradeCategorias(
              categorias: categorias,
              idSelecionado: idSelecionado,
              onEscolher: escolhidas.add,
            ),
          ),
        ),
      ),
    );
    return escolhidas;
  }

  testWidgets('categoria sem subcategorias é escolhida no toque', (
    tester,
  ) async {
    final escolhidas = await montar(tester);

    await tester.tap(find.text('Hobbies'));
    await tester.pumpAndSettle();

    expect(escolhidas.single.id, '1');
  });

  testWidgets('categoria com subcategorias abre o grupo e pode voltar', (
    tester,
  ) async {
    final escolhidas = await montar(tester);
    expect(find.text('Aluguel'), findsNothing);

    await tester.tap(find.text('Casa'));
    await tester.pumpAndSettle();
    expect(escolhidas, isEmpty);

    await tester.tap(find.text('Aluguel'));
    await tester.pumpAndSettle();
    expect(escolhidas.single.id, '3');

    await tester.tap(find.text('Casa'));
    await tester.pumpAndSettle();
    expect(find.text('Hobbies'), findsOneWidget);
  });

  testWidgets('reabre o grupo da subcategoria já escolhida', (tester) async {
    await montar(tester, idSelecionado: '3');

    expect(find.text('Aluguel'), findsOneWidget);
    expect(find.text('Hobbies'), findsNothing);
  });
}
