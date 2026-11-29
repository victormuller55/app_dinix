import 'package:app_dinix/models/banco_resumo_model.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/pages/carteiras/carteiras_resumo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final nubank = ContaModel(id: 'a', nomeBanco: 'Nubank');
  final nubankPoupanca = ContaModel(id: 'b', nomeBanco: 'nubank ');
  final bradesco = ContaModel(id: 'c', nomeBanco: 'Bradesco');

  test('busca cada banco uma vez, mesmo com mais de uma conta', () {
    final contas = contasPorBanco([nubank, nubankPoupanca, bradesco]);

    expect(contas.map((c) => c.id), ['a', 'c']);
  });

  test('não soma duas vezes o banco com mais de uma conta', () {
    final totais = totaisBancos([nubank, nubankPoupanca, bradesco], {
      'nubank': const BancoResumoModel(
        limiteDisponivel: 100,
        limiteUsado: 50,
        valorInvestimentos: 1000,
        totalEmprestimos: 300,
      ),
      'bradesco': const BancoResumoModel(limiteDisponivel: 20),
    });

    expect(totais?.limiteDisponivel, 120);
    expect(totais?.limiteUsado, 50);
    expect(totais?.investimentos, 1000);
    expect(totais?.emprestimos, 300);
  });

  test('os totais ficam nulos enquanto faltar um banco', () {
    final totais = totaisBancos(
      [nubank, bradesco],
      {'nubank': const BancoResumoModel()},
    );

    expect(totais, isNull);
  });
}
