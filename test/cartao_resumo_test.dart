import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/fatura_cartao_model.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartao_resumo.dart';
import 'package:flutter_test/flutter_test.dart';

FaturaCartaoModel _fatura(int mes, double valor, String status) =>
    FaturaCartaoModel(ano: 2026, mes: mes, valor: valor, status: status);

void main() {
  group('diasAteDia', () {
    final hoje = DateTime(2026, 11, 6, 15, 30);

    test('conta o dia de hoje como zero', () {
      expect(diasAteDia(6, hoje), 0);
    });

    test('dia ainda neste mês', () {
      expect(diasAteDia(17, hoje), 11);
    });

    test('dia já passado vai para o mês seguinte', () {
      expect(diasAteDia(5, hoje), 29);
    });

    test('atravessa a virada do ano', () {
      expect(diasAteDia(2, DateTime(2026, 12, 20)), 13);
    });

    test('dia 31 cai no último dia de um mês curto', () {
      expect(diasAteDia(31, DateTime(2026, 2, 10)), 18);
    });

    test('o último dia do mês curto vale como hoje para o dia 31', () {
      expect(diasAteDia(31, DateTime(2026, 2, 28)), 0);
    });
  });

  test('rótulo do prazo', () {
    expect(rotuloPrazo(0), 'Hoje');
    expect(rotuloPrazo(1), 'Amanhã');
    expect(rotuloPrazo(11), 'Em 11 dias');
  });

  test('melhor dia de compra é o dia após o fechamento', () {
    expect(melhorDiaCompra(10), 11);
    expect(melhorDiaCompra(31), 1);
  });

  test('alerta conforme o uso do limite', () {
    expect(alertaLimite(usado: 273.73, limite: 500), AlertaLimite.nenhum);
    expect(alertaLimite(usado: 699.96, limite: 700), AlertaLimite.quaseNoFim);
    expect(alertaLimite(usado: 700, limite: 700), AlertaLimite.esgotado);
    expect(alertaLimite(usado: 10, limite: 0), AlertaLimite.nenhum);
  });

  test('separa os valores por status da fatura', () {
    final faturas = [
      _fatura(10, 300, 'paga'),
      _fatura(11, 80, 'fechada'),
      _fatura(12, 20, 'atual'),
      _fatura(3, 40, 'proxima'),
      _fatura(2, 30, 'proxima'),
    ];
    expect(totalFaturaAtual(faturas), 20);
    expect(totalFaturasFechadas(faturas), 80);
    expect(proximaFatura(faturas)?.mes, 2);
  });

  test('o total das faturas fica nulo enquanto faltar um cartão', () {
    final cartoes = [CartaoCreditoModel(id: 'a'), CartaoCreditoModel(id: 'b')];
    final faturaA = [_fatura(11, 20, 'atual')];

    expect(totalFaturasAtuais(cartoes, {'a': faturaA}), isNull);
    expect(totalFaturasAtuais(cartoes, {'a': faturaA, 'b': const []}), 20);
  });

  test('próximo vencimento ignora cartão sem limite em uso', () {
    final hoje = DateTime(2026, 11, 6);
    final resultado = proximoVencimento([
      CartaoCreditoModel(id: 'a', diaVencimento: 7, limiteUsado: 0),
      CartaoCreditoModel(id: 'b', diaVencimento: 20, limiteUsado: 10),
      CartaoCreditoModel(id: 'c', diaVencimento: 9, limiteUsado: 10),
    ], hoje);

    expect(resultado?.cartao.id, 'c');
    expect(resultado?.dias, 3);
  });

  group('usoPorBanco', () {
    test('soma os cartões do mesmo banco e ordena pelo maior uso', () {
      final usos = usoPorBanco([
        CartaoCreditoModel(banco: 'Bradesco', limiteUsado: 100),
        CartaoCreditoModel(banco: 'Nubank', limiteUsado: 80),
        CartaoCreditoModel(banco: 'nubank ', limiteUsado: 70),
      ]);

      expect(usos, [
        (banco: 'Nubank', usado: 150.0),
        (banco: 'Bradesco', usado: 100.0),
      ]);
    });

    test('deixa de fora banco sem limite em uso', () {
      final usos = usoPorBanco([
        CartaoCreditoModel(banco: 'Nubank', limiteUsado: 0),
        CartaoCreditoModel(banco: 'Inter'),
      ]);

      expect(usos, isEmpty);
    });

    test('sem banco, usa o nome do cartão', () {
      final usos = usoPorBanco([
        CartaoCreditoModel(nome: 'Cartão Nubank', limiteUsado: 10),
      ]);

      expect(usos.single.banco, 'Cartão Nubank');
    });
  });
}
