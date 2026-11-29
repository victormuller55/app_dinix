import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/models/emprestimo_model.dart';
import 'package:app_dinix/models/investimento_model.dart';

/// Tudo que o usuário tem em um banco: contas, cartões, investimentos e
/// empréstimos, com os totais já somados pela API.
class BancoResumoModel {
  final String? nomeBanco;
  final String? cor;
  final double saldoContas;
  final double limite;
  final double limiteUsado;
  final double limiteDisponivel;
  final double valorInvestimentos;
  final double totalEmprestimos;
  final List<ContaModel> contas;
  final List<CartaoCreditoModel> cartoes;
  final List<InvestimentoModel> investimentos;
  final List<EmprestimoModel> emprestimos;

  const BancoResumoModel({
    this.nomeBanco,
    this.cor,
    this.saldoContas = 0,
    this.limite = 0,
    this.limiteUsado = 0,
    this.limiteDisponivel = 0,
    this.valorInvestimentos = 0,
    this.totalEmprestimos = 0,
    this.contas = const [],
    this.cartoes = const [],
    this.investimentos = const [],
    this.emprestimos = const [],
  });

  factory BancoResumoModel.fromMap(Map<String, dynamic> json) {
    return BancoResumoModel(
      nomeBanco: json['nome_banco']?.toString(),
      cor: json['cor']?.toString(),
      saldoContas: parseDecimal(json['saldo_contas']) ?? 0,
      limite: parseDecimal(json['limite']) ?? 0,
      limiteUsado: parseDecimal(json['limite_usado']) ?? 0,
      limiteDisponivel: parseDecimal(json['limite_disponivel']) ?? 0,
      valorInvestimentos: parseDecimal(json['valor_investimentos']) ?? 0,
      totalEmprestimos: parseDecimal(json['total_emprestimos']) ?? 0,
      contas: _lista(json['contas'], ContaModel.fromMap),
      cartoes: _lista(json['cartoes_credito'], CartaoCreditoModel.fromMap),
      investimentos: _lista(json['investimentos'], InvestimentoModel.fromMap),
      emprestimos: _lista(json['emprestimos'], EmprestimoModel.fromMap),
    );
  }

  static List<T> _lista<T>(
    dynamic valor,
    T Function(Map<String, dynamic>) fromMap,
  ) {
    if (valor is! List) return const [];
    return valor
        .whereType<Map>()
        .map((item) => fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }
}
