import 'package:app_dinix/models/banco_resumo_model.dart';
import 'package:app_dinix/models/conta_model.dart';

/// Contas do mesmo banco compartilham o mesmo resumo.
String chaveBanco(ContaModel conta) {
  return (conta.nomeBanco ?? conta.nome ?? conta.id ?? '').trim().toLowerCase();
}

/// Uma conta de cada banco, para buscar cada resumo uma única vez.
List<ContaModel> contasPorBanco(List<ContaModel> contas) {
  final porBanco = <String, ContaModel>{};
  for (final conta in contas) {
    porBanco.putIfAbsent(chaveBanco(conta), () => conta);
  }
  return porBanco.values.toList();
}

class TotaisBancos {
  final double limiteDisponivel;
  final double limiteUsado;
  final double investimentos;
  final double emprestimos;

  const TotaisBancos({
    required this.limiteDisponivel,
    required this.limiteUsado,
    required this.investimentos,
    required this.emprestimos,
  });
}

/// Soma os bancos sem repetir os que têm mais de uma conta. Nulo enquanto faltar
/// o resumo de algum banco, para não exibir um total parcial.
TotaisBancos? totaisBancos(
  List<ContaModel> contas,
  Map<String, BancoResumoModel> resumos,
) {
  var limiteDisponivel = 0.0;
  var limiteUsado = 0.0;
  var investimentos = 0.0;
  var emprestimos = 0.0;
  for (final conta in contasPorBanco(contas)) {
    final resumo = resumos[chaveBanco(conta)];
    if (resumo == null) return null;
    limiteDisponivel += resumo.limiteDisponivel;
    limiteUsado += resumo.limiteUsado;
    investimentos += resumo.valorInvestimentos;
    emprestimos += resumo.totalEmprestimos;
  }
  return TotaisBancos(
    limiteDisponivel: limiteDisponivel,
    limiteUsado: limiteUsado,
    investimentos: investimentos,
    emprestimos: emprestimos,
  );
}
