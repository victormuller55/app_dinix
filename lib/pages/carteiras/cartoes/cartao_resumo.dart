import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/fatura_cartao_model.dart';

/// Percentual do limite a partir do qual o cartão recebe alerta.
const double percentualLimiteAlerta = 0.9;

enum AlertaLimite { nenhum, quaseNoFim, esgotado }

AlertaLimite alertaLimite({required double usado, required double limite}) {
  if (limite <= 0) return AlertaLimite.nenhum;
  if (usado >= limite) return AlertaLimite.esgotado;
  if (usado / limite >= percentualLimiteAlerta) return AlertaLimite.quaseNoFim;
  return AlertaLimite.nenhum;
}

/// Dias até a próxima ocorrência de [dia], contando hoje como zero. Em meses
/// mais curtos o dia é ajustado para o último do mês (ex.: 31 vira 28/02).
int diasAteDia(int dia, DateTime hoje) {
  final inicio = DateTime(hoje.year, hoje.month, hoje.day);

  DateTime noMes(int deslocamento) {
    final ultimoDia = DateTime(hoje.year, hoje.month + deslocamento + 1, 0).day;
    return DateTime(
      hoje.year,
      hoje.month + deslocamento,
      dia > ultimoDia ? ultimoDia : dia,
    );
  }

  final esteMes = noMes(0);
  final data = esteMes.isBefore(inicio) ? noMes(1) : esteMes;
  // Dias de calendário em UTC: o horário de verão não altera a contagem.
  return DateTime.utc(
    data.year,
    data.month,
    data.day,
  ).difference(DateTime.utc(inicio.year, inicio.month, inicio.day)).inDays;
}

String rotuloPrazo(int dias) {
  return switch (dias) {
    0 => 'Hoje',
    1 => 'Amanhã',
    _ => 'Em $dias dias',
  };
}

/// Compras feitas logo após o fechamento só entram na fatura seguinte.
int melhorDiaCompra(int diaFechamento) {
  return diaFechamento >= 31 ? 1 : diaFechamento + 1;
}

double totalFaturaAtual(List<FaturaCartaoModel> faturas) {
  return faturas
      .where((f) => f.isAtual)
      .fold(0, (total, f) => total + (f.valor ?? 0));
}

/// Total das faturas já fechadas que ainda não foram pagas.
double totalFaturasFechadas(List<FaturaCartaoModel> faturas) {
  return faturas
      .where((f) => f.isFechada)
      .fold(0, (total, f) => total + (f.valor ?? 0));
}

FaturaCartaoModel? proximaFatura(List<FaturaCartaoModel> faturas) {
  final proximas = faturas.where((f) => f.isProxima).toList()
    ..sort((a, b) => a.indiceMes.compareTo(b.indiceMes));
  return proximas.isEmpty ? null : proximas.first;
}

/// Soma das faturas atuais. Nulo enquanto faltar a fatura de algum cartão, para
/// não exibir um total parcial como se fosse o valor real.
double? totalFaturasAtuais(
  List<CartaoCreditoModel> cartoes,
  Map<String, List<FaturaCartaoModel>> faturas,
) {
  var total = 0.0;
  for (final cartao in cartoes) {
    final doCartao = faturas[cartao.id];
    if (doCartao == null) return null;
    total += totalFaturaAtual(doCartao);
  }
  return total;
}

/// Cartão com limite em uso cujo vencimento chega primeiro.
({CartaoCreditoModel cartao, int dias})? proximoVencimento(
  List<CartaoCreditoModel> cartoes,
  DateTime hoje,
) {
  ({CartaoCreditoModel cartao, int dias})? maisProximo;
  for (final cartao in cartoes) {
    final dia = cartao.diaVencimento;
    if (dia == null || (cartao.limiteUsado ?? 0) <= 0) continue;
    final dias = diasAteDia(dia, hoje);
    if (maisProximo == null || dias < maisProximo.dias) {
      maisProximo = (cartao: cartao, dias: dias);
    }
  }
  return maisProximo;
}

/// Limite usado por um banco, somando todos os cartões dele.
typedef UsoBanco = ({String banco, double usado});

/// Bancos com limite em uso, do que mais usa para o que menos usa.
List<UsoBanco> usoPorBanco(List<CartaoCreditoModel> cartoes) {
  final usos = <String, UsoBanco>{};
  for (final cartao in cartoes) {
    final usado = cartao.limiteUsado ?? 0;
    final banco = (cartao.banco ?? cartao.nome ?? '').trim();
    if (usado <= 0 || banco.isEmpty) continue;
    final chave = banco.toLowerCase();
    final atual = usos[chave];
    usos[chave] = (
      banco: atual?.banco ?? banco,
      usado: (atual?.usado ?? 0) + usado,
    );
  }
  return usos.values.toList()..sort((a, b) {
    final porValor = b.usado.compareTo(a.usado);
    return porValor != 0 ? porValor : a.banco.compareTo(b.banco);
  });
}
