import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/models/banco_resumo_model.dart';
import 'package:app_dinix/models/emprestimo_model.dart';
import 'package:app_dinix/models/investimento_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lê o resumo do banco com os nomes de campo da API', () {
    final resumo = BancoResumoModel.fromMap({
      'nome_banco': 'Nubank',
      'cor': '#820AD1',
      'saldo_contas': '150.00',
      'limite': 5450,
      'limite_usado': 2329.57,
      'limite_disponivel': 3120.43,
      'valor_investimentos': 2500,
      'total_emprestimos': 1200,
      'contas': [
        {'id': 'c1', 'nome': 'Nubank', 'saldo_atual': 150},
      ],
      'cartoes_credito': [
        {'id': 'k1', 'nome': 'Cartão Nubank', 'limite': 5450},
      ],
      'investimentos': [
        {
          'id': 'i1',
          'nome': 'CDB',
          'tipo': 'renda_fixa',
          'valor_atual': 2500,
          'total_investido': 2000,
          'percentual_rentabilidade': 25,
        },
      ],
      'emprestimos': [
        {
          'id': 'e1',
          'id_conta': 'c1',
          'nome': 'Pessoal',
          'valor_parcela': 100,
          'total_parcelas': 24,
          'parcelas_pagas': 12,
          'parcelas_restantes': 12,
          'valor_restante': 1200,
          'dia_vencimento': 5,
        },
      ],
    });

    expect(resumo.nomeBanco, 'Nubank');
    expect(resumo.saldoContas, 150);
    expect(resumo.limiteDisponivel, 3120.43);
    expect(resumo.contas.single.id, 'c1');
    expect(resumo.cartoes.single.limite, 5450);
    expect(resumo.investimentos.single.rotuloTipo, 'Renda fixa');
    expect(resumo.emprestimos.single.progresso, 0.5);
  });

  test('banco sem nada cadastrado vem com listas vazias', () {
    final resumo = BancoResumoModel.fromMap({'nome_banco': 'Inter'});

    expect(resumo.totalEmprestimos, 0);
    expect(resumo.cartoes, isEmpty);
    expect(resumo.investimentos, isEmpty);
    expect(resumo.emprestimos, isEmpty);
  });

  test('cadastro de investimento envia o valor como inicial', () {
    final json = InvestimentoModel(
      nome: 'CDB',
      instituicao: 'Nubank',
      tipo: TipoInvestimento.rendaFixa,
      valorAtual: 2500,
    ).toJsonCadastro();

    expect(json['valor_inicial'], '2500.00');
    expect(json['instituicao'], 'Nubank');
  });

  test('edição de investimento envia o valor atual', () {
    final json = InvestimentoModel(nome: 'CDB', valorAtual: 2600.5)
        .toJsonAlterar();

    expect(json['valor_atual'], '2600.50');
    expect(json.containsKey('instituicao'), isFalse);
  });

  test('progresso do empréstimo sem parcelas é zero', () {
    expect(EmprestimoModel().progresso, 0);
  });
}
