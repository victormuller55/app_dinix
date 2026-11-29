import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/await_bloc_refresh.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/painel_model.dart';
import 'package:app_dinix/pages/carteiras/cartoes/detalhe_cartao/detalhe_cartao_page.dart';
import 'package:app_dinix/pages/compras/compras_page.dart';
import 'package:app_dinix/pages/painel/painel_bloc.dart';
import 'package:app_dinix/pages/painel/painel_event.dart';
import 'package:app_dinix/pages/painel/painel_state.dart';
import 'package:app_dinix/pages/receitas/receitas_page.dart';
import 'package:app_dinix/widgets/app_error_state.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:app_dinix/widgets/banco_icon.dart';
import 'package:app_dinix/widgets/dinix_scaffold.dart';
import 'package:app_dinix/widgets/fade_slide_in.dart';
import 'package:app_dinix/widgets/lista_refresh.dart';
import 'package:app_dinix/widgets/login/auth_layout.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

const _meses = [
  '',
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

const _corReceita = Color(0xFF4CAF50);
const _corDespesa = Color(0xFFEF5350);
const _corAlerta = Color(0xFFFFB300);

/// Verde até metade do limite, amarelo até 80% e vermelho acima disso.
Color _corUsoLimite(double fracao) {
  if (fracao >= 0.8) return _corDespesa;
  if (fracao >= 0.5) return _corAlerta;
  return _corReceita;
}

String _percentual(double fracao) {
  final valor = (fracao * 100).clamp(0.0, 999.0);
  return valor == valor.roundToDouble()
      ? '${valor.toStringAsFixed(0)}%'
      : '${valor.toStringAsFixed(1).replaceAll('.', ',')}%';
}

class PainelPage extends StatefulWidget {
  const PainelPage({super.key});

  @override
  State<PainelPage> createState() => _PainelPageState();
}

class _PainelPageState extends State<PainelPage> {
  final PainelBloc bloc = PainelBloc();
  int _cardAnimIndex = 0;

  @override
  void initState() {
    super.initState();
    bloc.add(PainelLoadEvent());
  }

  String _rotuloMes(int mes, int ano) {
    if (mes >= 1 && mes <= 12) return '${_meses[mes]} $ano';
    return '$mes/$ano';
  }

  Widget _animado(Widget child) =>
      FadeSlideIn(index: _cardAnimIndex++, child: child);

  Widget _card({
    required Widget child,
    EdgeInsetsGeometry? padding,
    VoidCallback? onTap,
  }) {
    return _animado(
      Material(
        color: DinixColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _iconeRedondo(IconData icone, Color cor, {double size = 34}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icone, color: cor, size: size * 0.52),
    );
  }

  Widget _barraProgresso(double fracao, Color cor, {double altura = 6}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(altura),
      child: LinearProgressIndicator(
        value: fracao.clamp(0.0, 1.0),
        minHeight: altura,
        color: cor,
        backgroundColor: DinixColors.textMuted.withValues(alpha: 0.18),
      ),
    );
  }

  // ---------------------------------------------------------------- Patrimônio

  /// Card do patrimônio: preto com a grade e o brilho laranja discretos das
  /// telas de acesso, para ser o destaque da tela branca.
  Widget _patrimonio(double saldo, double investido) {
    final destaque = DinixColors.primary;
    return _animado(
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: AuthFundoGrade(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: destaque,
                          shape: BoxShape.circle,
                        ),
                      ),
                      appSizedBox(width: 8),
                      appText(
                        'Patrimônio total',
                        color: destaque,
                        bold: true,
                        fontSize: AppFontSizes.verySmall,
                      ),
                    ],
                  ),
                  appSizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: appText(
                      formataMoeda(saldo + investido),
                      bold: true,
                      color: Colors.white,
                      fontSize: 34,
                    ),
                  ),
                  appSizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _pilulaPatrimonio(
                          Phosphor.wallet,
                          'Em contas',
                          saldo,
                        ),
                      ),
                      appSizedBox(width: 10),
                      Expanded(
                        child: _pilulaPatrimonio(
                          Phosphor.trendUp,
                          'Investido',
                          investido,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pilulaPatrimonio(IconData icone, String titulo, double valor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          _iconeRedondo(icone, DinixColors.primary, size: 30),
          appSizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                appText(titulo, color: const Color(0xFF9CA3AF), fontSize: 11),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: appText(
                    formataMoeda(valor),
                    bold: true,
                    color: Colors.white,
                    fontSize: AppFontSizes.small,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- Resumo do mês

  Widget _resumoMes(PainelModel painel) {
    final receitas = painel.receitas.total;
    final despesas = painel.despesas.total;
    final resultado = receitas - despesas;
    final positivo = resultado >= 0;
    final fracaoGasta = receitas <= 0
        ? (despesas > 0 ? 1.0 : 0.0)
        : despesas / receitas;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: appText(
                  'Resumo de ${_rotuloMes(painel.mes, painel.ano)}',
                  bold: true,
                  color: DinixColors.textPrimary,
                  fontSize: AppFontSizes.small,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: (positivo ? _corReceita : _corDespesa).withValues(
                    alpha: 0.15,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: appText(
                  '${positivo ? '+' : '-'} ${formataMoeda(resultado.abs())}',
                  bold: true,
                  color: positivo ? _corReceita : _corDespesa,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          appSizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _metricaMes(
                  Phosphor.arrowCircleUp,
                  'Receitas',
                  receitas,
                  _corReceita,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: DinixColors.textMuted.withValues(alpha: 0.2),
              ),
              Expanded(
                child: _metricaMes(
                  Phosphor.arrowCircleDown,
                  'Despesas',
                  despesas,
                  _corDespesa,
                ),
              ),
            ],
          ),
          if (receitas > 0 || despesas > 0) ...[
            appSizedBox(height: 14),
            _barraProgresso(fracaoGasta, _corUsoLimite(fracaoGasta)),
            appSizedBox(height: 6),
            appText(
              receitas > 0
                  ? 'Você já gastou ${_percentual(fracaoGasta)} do que recebeu'
                  : 'Nenhuma receita registrada neste mês',
              color: DinixColors.textMuted,
              fontSize: 11,
            ),
          ],
        ],
      ),
    );
  }

  Widget _metricaMes(IconData icone, String titulo, double valor, Color cor) {
    return Row(
      children: [
        _iconeRedondo(icone, cor),
        appSizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              appText(titulo, color: DinixColors.textMuted, fontSize: 11),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: appText(
                  formataMoeda(valor),
                  bold: true,
                  color: cor,
                  fontSize: AppFontSizes.small,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------- Atalhos

  Widget _atalhos() {
    return Row(
      children: [
        Expanded(
          child: _atalho(
            Phosphor.arrowCircleUp,
            'Entradas',
            _corReceita,
            () => Navigator.of(
              context,
            ).push(CupertinoPageRoute(builder: (_) => const ReceitasPage())),
          ),
        ),
        appSizedBox(width: AppSpacing.normal),
        Expanded(
          child: _atalho(
            Phosphor.arrowCircleDown,
            'Saídas',
            _corDespesa,
            () => Navigator.of(
              context,
            ).push(CupertinoPageRoute(builder: (_) => const ComprasPage())),
          ),
        ),
      ],
    );
  }

  Widget _atalho(IconData icone, String titulo, Color cor, VoidCallback onTap) {
    return _card(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          _iconeRedondo(icone, cor, size: 30),
          appSizedBox(width: 10),
          Expanded(
            child: appText(
              titulo,
              bold: true,
              color: DinixColors.textPrimary,
              fontSize: AppFontSizes.verySmall,
            ),
          ),
          Icon(Phosphor.caretRight, color: DinixColors.textMuted, size: 16),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------- Cartões

  ({double sobrando, double usado, double total}) _totaisLimite(
    List<CartaoCreditoModel> cartoes,
  ) {
    var sobrando = 0.0;
    var usado = 0.0;
    var total = 0.0;
    for (final cartao in cartoes) {
      final limite = cartao.limite ?? 0;
      final usadoCartao = cartao.limiteUsado ?? 0;
      final disponivel =
          cartao.limiteDisponivel ?? (limite - usadoCartao).clamp(0.0, limite);
      sobrando += disponivel;
      usado += usadoCartao;
      total += limite;
    }
    return (sobrando: sobrando, usado: usado, total: total);
  }

  Widget _pilulaPercentual(double fracao) {
    final cor = _corUsoLimite(fracao);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: appText(
        '${_percentual(fracao)} usado',
        bold: true,
        color: cor,
        fontSize: 12,
      ),
    );
  }

  Widget _resumoLimite(List<CartaoCreditoModel> cartoes) {
    final totais = _totaisLimite(cartoes);
    final fracao = totais.total <= 0
        ? 0.0
        : (totais.usado / totais.total).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  appText(
                    'Limite disponível',
                    color: DinixColors.textMuted,
                    fontSize: AppFontSizes.verySmall,
                  ),
                  appSizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: appText(
                      formataMoeda(totais.sobrando),
                      bold: true,
                      color: DinixColors.textPrimary,
                      fontSize: 26,
                    ),
                  ),
                ],
              ),
            ),
            _pilulaPercentual(fracao),
          ],
        ),
        appSizedBox(height: 12),
        _barraProgresso(fracao, _corUsoLimite(fracao), altura: 8),
        appSizedBox(height: 8),
        appText(
          'Usado ${formataMoeda(totais.usado)} de '
          '${formataMoeda(totais.total)}',
          color: DinixColors.textMuted,
          fontSize: 11,
        ),
      ],
    );
  }

  Future<void> _abrirCartao(CartaoCreditoModel cartao) async {
    await Navigator.of(context).push(
      CupertinoPageRoute(builder: (_) => DetalheCartaoPage(cartao: cartao)),
    );
    if (mounted) bloc.add(PainelLoadEvent(forceRefresh: true));
  }

  Widget _linhaCartao(CartaoCreditoModel cartao) {
    final limite = cartao.limite ?? 0;
    final usado = cartao.limiteUsado ?? 0;
    final disponivel =
        cartao.limiteDisponivel ?? (limite - usado).clamp(0.0, limite);
    final fracao = limite <= 0 ? 0.0 : (usado / limite).clamp(0.0, 1.0);
    final cor = _corUsoLimite(fracao);
    final banco = cartao.banco ?? '';

    return InkWell(
      onTap: () => _abrirCartao(cartao),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            bancoIcon(banco: cartao.banco, fallback: cartao.nome, size: 36),
            appSizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: appText(
                          cartao.nome ?? '',
                          bold: true,
                          color: DinixColors.textPrimary,
                          fontSize: AppFontSizes.verySmall,
                          maxLines: 1,
                          overflow: true,
                        ),
                      ),
                      appSizedBox(width: 8),
                      appText(
                        formataMoeda(disponivel),
                        bold: true,
                        color: DinixColors.textPrimary,
                        fontSize: AppFontSizes.verySmall,
                      ),
                    ],
                  ),
                  appSizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: appText(
                          banco.isEmpty
                              ? 'Limite ${formataMoeda(limite)}'
                              : '$banco · limite ${formataMoeda(limite)}',
                          color: DinixColors.textMuted,
                          fontSize: 11,
                          maxLines: 1,
                          overflow: true,
                        ),
                      ),
                      appSizedBox(width: 8),
                      appText(
                        'disponível',
                        color: DinixColors.textMuted,
                        fontSize: 11,
                      ),
                    ],
                  ),
                  appSizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _barraProgresso(fracao, cor, altura: 4)),
                      appSizedBox(width: 8),
                      SizedBox(
                        width: 44,
                        child: appText(
                          _percentual(fracao),
                          bold: true,
                          color: cor,
                          fontSize: 11,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            appSizedBox(width: 4),
            Icon(Phosphor.caretRight, color: DinixColors.textMuted, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _cartoesCredito(List<CartaoCreditoModel> cartoes) {
    if (cartoes.isEmpty) return const SizedBox.shrink();

    final ordenados = [...cartoes]
      ..sort((a, b) {
        double fracao(CartaoCreditoModel c) {
          final limite = c.limite ?? 0;
          return limite <= 0 ? 0 : (c.limiteUsado ?? 0) / limite;
        }

        return fracao(b).compareTo(fracao(a));
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _secaoTitulo(
          'Cartões de crédito',
          trailing:
              '${cartoes.length} '
              '${cartoes.length == 1 ? 'cartão' : 'cartões'}',
        ),
        _card(
          padding: const EdgeInsets.fromLTRB(16, 16, 12, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: _resumoLimite(cartoes),
              ),
              appSizedBox(height: 10),
              for (var i = 0; i < ordenados.length; i++) ...[
                Divider(
                  height: 1,
                  color: DinixColors.textMuted.withValues(alpha: 0.15),
                ),
                _linhaCartao(ordenados[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _secaoTitulo(String titulo, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      child: Row(
        children: [
          Expanded(
            child: appText(
              titulo,
              bold: true,
              color: DinixColors.textPrimary,
              fontSize: AppFontSizes.small,
            ),
          ),
          if (trailing != null)
            appText(
              trailing,
              color: DinixColors.textMuted,
              fontSize: AppFontSizes.verySmall,
            ),
        ],
      ),
    );
  }

  Widget _categorias(List<DespesaPorCategoriaModel> itens) {
    if (itens.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _secaoTitulo('Despesas por categoria'),
        ...itens.take(5).map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _card(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: appText(
                      item.categoria,
                      color: DinixColors.textPrimary,
                      fontSize: AppFontSizes.small,
                    ),
                  ),
                  appText(
                    formataMoeda(item.valor),
                    bold: true,
                    color: DinixColors.textPrimary,
                    fontSize: AppFontSizes.small,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  String _rotuloTipoPagamento(String tipo) {
    switch (tipo) {
      case 'parcela':
        return 'Parcela';
      case 'assinatura':
        return 'Assinatura';
      case 'despesa_recorrente':
        return 'Recorrente';
      default:
        return tipo;
    }
  }

  Widget _proximosPagamentos(List<ProximoPagamentoModel> itens) {
    if (itens.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _secaoTitulo('Próximos pagamentos'),
        ...itens.take(6).map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _card(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        appText(
                          item.descricao,
                          bold: true,
                          color: DinixColors.textPrimary,
                          fontSize: AppFontSizes.small,
                        ),
                        appText(
                          '${_rotuloTipoPagamento(item.tipo)} · ${isoParaBr(item.dataVencimento)}',
                          color: DinixColors.textMuted,
                          fontSize: AppFontSizes.verySmall,
                        ),
                      ],
                    ),
                  ),
                  appText(
                    formataMoeda(item.valor),
                    bold: true,
                    color: const Color(0xFFEF5350),
                    fontSize: AppFontSizes.small,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _conteudo(PainelResumoModel resumo) {
    _cardAnimIndex = 0;
    final painel = resumo.painel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _patrimonio(resumo.saldoContas, resumo.totalInvestimentos),
        appSizedBox(height: 16),
        _resumoMes(painel),
        appSizedBox(height: 10),
        _atalhos(),
        if (painel.cartoes.isNotEmpty) appSizedBox(height: 20),
        _cartoesCredito(painel.cartoes),
        if (painel.receitas.total == 0 &&
            painel.despesas.total == 0 &&
            resumo.saldoContas == 0 &&
            resumo.totalInvestimentos == 0)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: appText(
              'Cadastre contas, ganhos e compras para ver seu resumo completo.',
              color: DinixColors.textMuted,
              fontSize: AppFontSizes.verySmall,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Future<void> _atualizar() => awaitBlocRefresh(
    bloc,
    isDone: (state) => state is PainelSuccessState || state is PainelErrorState,
    dispatch: () => bloc.add(PainelLoadEvent(forceRefresh: true)),
  );

  Widget _error(ErrorModel errorModel) {
    return appErrorState(
      errorModel: errorModel,
      subtitle: errorModel.mensagem ?? 'Não foi possível carregar o painel.',
      onRetry: () => bloc.add(PainelLoadEvent(forceRefresh: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return dinixMenuScaffold(
      title: 'Início',
      body: BlocBuilder<PainelBloc, PainelState>(
        bloc: bloc,
        builder: (context, state) {
          if (state is PainelLoadingState || state is PainelInitialState) {
            return appLoadingDinix();
          }
          if (state is PainelErrorState) return _error(state.errorModel);
          if (state is PainelSuccessState) {
            return dinixRefresh(
              onRefresh: _atualizar,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: KeyedSubtree(
                key: ObjectKey(state.resumo),
                child: _conteudo(state.resumo),
              ),
            );
          }
          return appLoadingDinix();
        },
      ),
    );
  }

  @override
  void dispose() {
    bloc.close();
    super.dispose();
  }
}
