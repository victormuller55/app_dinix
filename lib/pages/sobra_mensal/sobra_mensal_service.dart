import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/models/assinatura_model.dart';
import 'package:app_dinix/models/fatura_cartao_model.dart';
import 'package:app_dinix/models/gasto_mensal_model.dart';
import 'package:app_dinix/models/recebimento_mensal_model.dart';
import 'package:app_dinix/pages/assinaturas/assinaturas_service.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartoes_service.dart';
import 'package:app_dinix/pages/gastos_mensais/gastos_mensais_service.dart';
import 'package:app_dinix/pages/recebimentos_mensais/recebimentos_mensais_service.dart';
import 'package:app_dinix/services/fatura_cartao_service.dart';

/// Um lançamento previsto que compõe o total de um mês da projeção.
class ItemSobraProjecao {
  final String nome;
  final double valor;
  final int? dia;
  final String? detalhe;

  const ItemSobraProjecao({
    required this.nome,
    required this.valor,
    this.dia,
    this.detalhe,
  });
}

class MesSobraProjecao {
  final int mes;
  final int ano;
  final double receitas;
  final double gastosMensais;
  final double assinaturas;
  final double faturasCartoes;
  final double totalSaidas;
  final double sobra;
  final List<ItemSobraProjecao> itensReceitas;
  final List<ItemSobraProjecao> itensGastos;
  final List<ItemSobraProjecao> itensAssinaturas;
  final List<ItemSobraProjecao> itensFaturas;

  const MesSobraProjecao({
    required this.mes,
    required this.ano,
    required this.receitas,
    required this.gastosMensais,
    required this.assinaturas,
    required this.faturasCartoes,
    required this.totalSaidas,
    required this.sobra,
    this.itensReceitas = const [],
    this.itensGastos = const [],
    this.itensAssinaturas = const [],
    this.itensFaturas = const [],
  });
}

class SobraMensalResumo {
  final List<MesSobraProjecao> meses;
  final double mediaReceitas;
  final double mediaSaidas;
  final double mediaSobra;

  const SobraMensalResumo({
    required this.meses,
    required this.mediaReceitas,
    required this.mediaSaidas,
    required this.mediaSobra,
  });
}

DateTime? _parseData(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw.length >= 10 ? raw.substring(0, 10) : raw);
}

double _valorMensalEquivalente(double valor, String? recorrencia) {
  switch (recorrencia) {
    case Recorrencia.anual:
      return valor / 12;
    case Recorrencia.semanal:
      return valor * 4;
    default:
      return valor;
  }
}

bool _pagoNoCartao(String? forma) => FormaPagamento.usaCartao(forma);

bool _gastoVigenteNoMes(GastoMensalModel gasto, int mes, int ano) {
  if (gasto.ativo == false) return false;
  if (_pagoNoCartao(gasto.formaPagamento)) return false;

  final inicio = _parseData(gasto.dataInicio);
  final fim = _parseData(gasto.dataFim);
  final dia = (gasto.diaVencimento ?? 1).clamp(1, 28);
  final ocorrencia = DateTime(ano, mes, dia);

  if (inicio != null &&
      ocorrencia.isBefore(DateTime(inicio.year, inicio.month, inicio.day))) {
    return false;
  }
  if (fim != null &&
      ocorrencia.isAfter(DateTime(fim.year, fim.month, fim.day))) {
    return false;
  }

  if (gasto.recorrencia == Recorrencia.anual && inicio != null) {
    return mes == inicio.month;
  }
  return true;
}

bool _assinaturaAtivaNoMes(AssinaturaModel assinatura, int mes, int ano) {
  if ((assinatura.canceladoEm ?? '').isNotEmpty) {
    final cancelado = _parseData(assinatura.canceladoEm);
    if (cancelado != null) {
      final inicioMes = DateTime(ano, mes, 1);
      if (!cancelado.isAfter(inicioMes)) return false;
    }
  }

  final inicio = _parseData(assinatura.dataInicio);
  final dia = (assinatura.diaCobranca ?? 1).clamp(1, 28);
  final ocorrencia = DateTime(ano, mes, dia);
  if (inicio != null &&
      ocorrencia.isBefore(DateTime(inicio.year, inicio.month, inicio.day))) {
    return false;
  }

  if (assinatura.recorrencia == Recorrencia.anual && inicio != null) {
    return mes == inicio.month;
  }
  return true;
}

bool _recebimentoVigenteNoMes(RecebimentoMensalModel item, int mes, int ano) {
  if (item.ativo == false) return false;
  final inicio = _parseData(item.dataInicio);
  final fim = _parseData(item.dataFim);
  final dia = (item.diaRecebimento ?? 1).clamp(1, 28);
  final ocorrencia = DateTime(ano, mes, dia);

  if (inicio != null &&
      ocorrencia.isBefore(DateTime(inicio.year, inicio.month, inicio.day))) {
    return false;
  }
  if (fim != null &&
      ocorrencia.isAfter(DateTime(fim.year, fim.month, fim.day))) {
    return false;
  }
  if (item.recorrencia == Recorrencia.anual && inicio != null) {
    return mes == inicio.month;
  }
  return true;
}

double _valorGastoNoMes(GastoMensalModel gasto, int mes, int ano) {
  if (!_gastoVigenteNoMes(gasto, mes, ano)) return 0;
  final valor = gasto.valor ?? 0;
  if (gasto.recorrencia == Recorrencia.anual) return valor;
  return _valorMensalEquivalente(valor, gasto.recorrencia);
}

double _valorAssinaturaNoMes(AssinaturaModel assinatura, int mes, int ano) {
  if (!_assinaturaAtivaNoMes(assinatura, mes, ano)) return 0;
  final valor = assinatura.valor ?? 0;
  if (assinatura.recorrencia == Recorrencia.anual) return valor;
  return _valorMensalEquivalente(valor, assinatura.recorrencia);
}

double _valorRecebimentoNoMes(RecebimentoMensalModel item, int mes, int ano) {
  if (!_recebimentoVigenteNoMes(item, mes, ano)) return 0;
  final valor = item.valor ?? 0;
  if (item.recorrencia == Recorrencia.anual) return valor;
  return _valorMensalEquivalente(valor, item.recorrencia);
}

String _nomeItem(String? nome, String? alternativo, String padrao) {
  final n = (nome ?? '').trim();
  if (n.isNotEmpty) return n;
  final a = (alternativo ?? '').trim();
  return a.isNotEmpty ? a : padrao;
}

String? _rotuloRecorrencia(String? recorrencia) {
  switch (recorrencia) {
    case Recorrencia.anual:
      return 'Anual';
    case Recorrencia.semanal:
      return 'Semanal (x4)';
    default:
      return null;
  }
}

List<ItemSobraProjecao> _ordenar(List<ItemSobraProjecao> itens) =>
    itens..sort((a, b) => b.valor.compareTo(a.valor));

double _somar(List<ItemSobraProjecao> itens) =>
    itens.fold<double>(0, (acc, i) => acc + i.valor);

SobraMensalResumo projetarSobraMensal({
  required List<RecebimentoMensalModel> recebimentos,
  required List<GastoMensalModel> gastos,
  required List<AssinaturaModel> assinaturas,
  required List<FaturaCartaoModel> faturas,
  Map<String, String> nomesCartoes = const {},
  Map<String, int> diasVencimentoCartoes = const {},
  int quantidadeMeses = 6,
  DateTime? aPartirDe,
}) {
  final agora = DateTime.now();
  final base = aPartirDe ?? DateTime(agora.year, agora.month + 1, 1);
  final meses = <MesSobraProjecao>[];

  for (var i = 0; i < quantidadeMeses; i++) {
    final ref = DateTime(base.year, base.month + i, 1);
    final mes = ref.month;
    final ano = ref.year;

    final itensReceitas = _ordenar([
      for (final r in recebimentos)
        if (_valorRecebimentoNoMes(r, mes, ano) != 0)
          ItemSobraProjecao(
            nome: _nomeItem(r.nome, r.descricao, 'Recebimento'),
            valor: _valorRecebimentoNoMes(r, mes, ano),
            dia: r.diaRecebimento,
            detalhe: _rotuloRecorrencia(r.recorrencia),
          ),
    ]);

    final itensGastos = _ordenar([
      for (final g in gastos)
        if (_valorGastoNoMes(g, mes, ano) != 0)
          ItemSobraProjecao(
            nome: _nomeItem(g.nome, g.descricao, 'Gasto mensal'),
            valor: _valorGastoNoMes(g, mes, ano),
            dia: g.diaVencimento,
            detalhe: _rotuloRecorrencia(g.recorrencia),
          ),
    ]);

    final itensAssinaturas = _ordenar([
      for (final a in assinaturas)
        if (_valorAssinaturaNoMes(a, mes, ano) != 0)
          ItemSobraProjecao(
            nome: _nomeItem(a.nome, a.descricao, 'Assinatura'),
            valor: _valorAssinaturaNoMes(a, mes, ano),
            dia: a.diaCobranca,
            detalhe: _rotuloRecorrencia(a.recorrencia),
          ),
    ]);

    final itensFaturas = _ordenar([
      for (final f in faturas)
        if (f.mes == mes && f.ano == ano && !f.isPaga && (f.valor ?? 0) != 0)
          ItemSobraProjecao(
            nome: nomesCartoes[f.idCartaoCredito] ?? 'Cartão de crédito',
            valor: f.valor ?? 0,
            dia: diasVencimentoCartoes[f.idCartaoCredito],
            detalhe: f.rotuloStatus,
          ),
    ]);

    final totalReceitas = _somar(itensReceitas);
    final totalGastos = _somar(itensGastos);
    final totalAssinaturas = _somar(itensAssinaturas);
    final totalFaturas = _somar(itensFaturas);
    final saidas = totalGastos + totalAssinaturas + totalFaturas;

    meses.add(
      MesSobraProjecao(
        mes: mes,
        ano: ano,
        receitas: totalReceitas,
        gastosMensais: totalGastos,
        assinaturas: totalAssinaturas,
        faturasCartoes: totalFaturas,
        totalSaidas: saidas,
        sobra: totalReceitas - saidas,
        itensReceitas: itensReceitas,
        itensGastos: itensGastos,
        itensAssinaturas: itensAssinaturas,
        itensFaturas: itensFaturas,
      ),
    );
  }

  final n = meses.isEmpty ? 1 : meses.length;
  final mediaReceitas = meses.fold<double>(0, (a, m) => a + m.receitas) / n;
  final mediaSaidas = meses.fold<double>(0, (a, m) => a + m.totalSaidas) / n;
  final mediaSobra = meses.fold<double>(0, (a, m) => a + m.sobra) / n;

  return SobraMensalResumo(
    meses: meses,
    mediaReceitas: mediaReceitas,
    mediaSaidas: mediaSaidas,
    mediaSobra: mediaSobra,
  );
}

class _FaturasCartoes {
  final List<FaturaCartaoModel> faturas;
  final Map<String, String> nomes;
  final Map<String, int> diasVencimento;

  const _FaturasCartoes(this.faturas, this.nomes, this.diasVencimento);
}

Future<_FaturasCartoes> _carregarTodasFaturas() async {
  final cartoes = await listarCartoes(forceRefresh: false);
  final todas = <FaturaCartaoModel>[];
  final nomes = <String, String>{};
  final dias = <String, int>{};
  for (final cartao in cartoes.itens) {
    final id = cartao.id;
    if (id == null || id.isEmpty) continue;
    nomes[id] = _nomeItem(cartao.nome, cartao.banco, 'Cartão de crédito');
    final vencimento = cartao.diaVencimento;
    if (vencimento != null) dias[id] = vencimento;
    try {
      final faturas = await listarFaturasCartao(id);
      todas.addAll(faturas);
    } catch (_) {
      // Cartão sem faturas ou falha pontual — segue com os demais.
    }
  }
  return _FaturasCartoes(todas, nomes, dias);
}

Future<SobraMensalResumo> carregarProjecaoSobra({
  bool forceRefresh = false,
  int quantidadeMeses = 6,
}) async {
  final recebimentosFuture = listarRecebimentosMensais(
    forceRefresh: forceRefresh,
  );
  final gastosFuture = listarGastosMensais(forceRefresh: forceRefresh);
  final assinaturasFuture = listarAssinaturas(forceRefresh: forceRefresh);
  final faturasFuture = _carregarTodasFaturas();

  final recebimentos = await recebimentosFuture;
  final gastos = await gastosFuture;
  final assinaturas = await assinaturasFuture;
  final faturas = await faturasFuture;

  return projetarSobraMensal(
    recebimentos: recebimentos.itens,
    gastos: gastos.itens,
    assinaturas: assinaturas.itens,
    faturas: faturas.faturas,
    nomesCartoes: faturas.nomes,
    diasVencimentoCartoes: faturas.diasVencimento,
    quantidadeMeses: quantidadeMeses,
  );
}
