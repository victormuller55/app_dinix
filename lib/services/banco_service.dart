import 'dart:convert';

import 'package:app_dinix/app_config/const/app_endpoints.dart';
import 'package:app_dinix/cache/cache_keys.dart';
import 'package:app_dinix/cache/page_data_cache.dart';
import 'package:app_dinix/function/service/http_helper.dart';
import 'package:app_dinix/models/banco_resumo_model.dart';
import 'package:app_dinix/models/emprestimo_model.dart';
import 'package:app_dinix/models/investimento_model.dart';

Future<BancoResumoModel> buscarResumoBanco(String idConta) async {
  final response = await getJson(
    endpoint: AppEndpoints.endpointContasBanco(idConta),
  );
  return BancoResumoModel.fromMap(
    Map<String, dynamic>.from(jsonDecode(response.body) as Map),
  );
}

Future<void> criarInvestimento(InvestimentoModel investimento) async {
  await postJson(
    endpoint: AppEndpoints.endpointInvestimentos,
    body: investimento.toJsonCadastro(),
  );
  await PageDataCache.invalidate(CacheKeys.painel);
}

Future<void> atualizarInvestimento(InvestimentoModel investimento) async {
  await putJson(
    endpoint: AppEndpoints.endpointInvestimentosPorId(investimento.id!),
    body: investimento.toJsonAlterar(),
  );
  await PageDataCache.invalidate(CacheKeys.painel);
}

Future<void> removerInvestimento(String id) async {
  await deleteJson(endpoint: AppEndpoints.endpointInvestimentosPorId(id));
  await PageDataCache.invalidate(CacheKeys.painel);
}

Future<void> criarEmprestimo(EmprestimoModel emprestimo) async {
  await postJson(
    endpoint: AppEndpoints.endpointEmprestimos,
    body: emprestimo.toJsonCadastro(),
  );
}

Future<void> atualizarEmprestimo(EmprestimoModel emprestimo) async {
  await putJson(
    endpoint: AppEndpoints.endpointEmprestimosPorId(emprestimo.id!),
    body: emprestimo.toJsonCadastro(),
  );
}

Future<void> removerEmprestimo(String id) async {
  await deleteJson(endpoint: AppEndpoints.endpointEmprestimosPorId(id));
}
