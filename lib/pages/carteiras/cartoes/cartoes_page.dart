import 'package:app_dinix/app_config/app_auth.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/await_bloc_refresh.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/fatura_cartao_model.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cadastro_cartao/cadastro_cartao_page.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartao_resumo.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartoes_bloc.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartoes_event.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartoes_state.dart';
import 'package:app_dinix/pages/carteiras/cartoes/detalhe_cartao/barra_limite_cartao.dart';
import 'package:app_dinix/pages/carteiras/cartoes/detalhe_cartao/detalhe_cartao_page.dart';
import 'package:app_dinix/widgets/app_error_state.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:app_dinix/widgets/banco_icon.dart';
import 'package:app_dinix/widgets/dinix_scaffold.dart';
import 'package:app_dinix/widgets/empty.dart';
import 'package:app_dinix/widgets/lista_refresh.dart';
import 'package:app_dinix/widgets/cartao_visual.dart';
import 'package:app_dinix/widgets/dinix_card_destaque.dart';
import 'package:app_dinix/widgets/paginas_com_altura.dart';
import 'package:app_dinix/widgets/login/auth_layout.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

const _corAtencao = Color(0xFFFAB219);
const _corCritico = Color(0xFFD03B3B);

class CartoesPage extends StatefulWidget {
  const CartoesPage({super.key});

  @override
  State<CartoesPage> createState() => _CartoesPageState();
}

class _CartoesPageState extends State<CartoesPage> {
  final CartoesBloc bloc = CartoesBloc();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    bloc.add(CartoesLoadEvent());
    _carregarTitular();
  }

  /// Nome impresso nos cartões desenhados: o do usuário da conta.
  String? _titular;

  /// Página do topo: 0 é o resumo (lista mostra todos os cartões); a partir
  /// de 1, o cartão desenhado escolhido (lista mostra só ele).
  int _pagina = 0;

  List<CartaoCreditoModel> _cartoesVisiveis(List<CartaoCreditoModel> todos) {
    final indice = _pagina - 1;
    if (indice < 0 || indice >= todos.length) return todos;
    return [todos[indice]];
  }

  Future<void> _carregarTitular() async {
    final usuario = await getUsuarioLogado();
    if (!mounted) return;
    setState(() => _titular = usuario?.nome);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 120) {
      bloc.add(CartoesLoadMoreEvent());
    }
  }

  Future<void> _abrirCadastro({CartaoCreditoModel? cartao}) async {
    final salvo = await Navigator.of(context).push<bool>(
      CupertinoPageRoute(builder: (_) => CadastroCartaoPage(cartao: cartao)),
    );
    if (salvo == true && mounted) {
      bloc.add(CartoesLoadEvent(forceRefresh: true));
    }
  }

  Future<void> _abrirDetalhe(CartaoCreditoModel cartao) async {
    await Navigator.of(context).push(
      CupertinoPageRoute(builder: (_) => DetalheCartaoPage(cartao: cartao)),
    );
    if (mounted) {
      bloc.add(CartoesLoadEvent(forceRefresh: true));
    }
  }

  /// Barra do limite usado: enche a partir do zero ao aparecer e, quando o
  /// card troca de cartão, desliza até o novo uso e muda de cor aos poucos.
  Widget _barraUso(double percentual, Color cor) {
    const duracao = Duration(milliseconds: 600);
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: cor),
      duration: duracao,
      curve: Curves.easeInOutCubic,
      builder: (_, corAtual, _) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: percentual.clamp(0.0, 1.0)),
        duration: duracao,
        curve: Curves.easeInOutCubic,
        builder: (_, valor, _) => ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: valor,
            minHeight: 6,
            color: corAtual ?? cor,
            backgroundColor: DinixColors.textMuted.withValues(alpha: 0.2),
          ),
        ),
      ),
    );
  }

  /// Rótulo pequeno sobre um valor em destaque. Sem [valor], mostra um traço.
  Widget _info({
    required String rotulo,
    String? valor,
    String? detalhe,
    bool escuro = false,
  }) {
    final apagado = escuro ? CoresDestaque.apagado : DinixColors.textMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        appText(rotulo, color: apagado, fontSize: AppFontSizes.verySmall),
        appSizedBox(height: 2),
        appText(
          valor ?? '—',
          bold: true,
          color: escuro ? CoresDestaque.texto : DinixColors.textPrimary,
          fontSize: AppFontSizes.small,
        ),
        if (detalhe != null) ...[
          appSizedBox(height: 2),
          appText(detalhe, color: apagado, fontSize: AppFontSizes.verySmall),
        ],
      ],
    );
  }

  Widget _linhaInfos(Widget esquerda, Widget direita) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: esquerda),
        appSizedBox(width: AppSpacing.normal),
        Expanded(child: direita),
      ],
    );
  }

  Widget _alerta(AlertaLimite alerta) {
    final esgotado = alerta == AlertaLimite.esgotado;
    return Row(
      children: [
        Icon(
          Phosphor.warning,
          size: 16,
          color: esgotado ? _corCritico : _corAtencao,
        ),
        appSizedBox(width: 6),
        appText(
          esgotado ? 'Limite esgotado' : 'Limite quase no fim',
          bold: true,
          color: DinixColors.textPrimary,
          fontSize: AppFontSizes.verySmall,
        ),
      ],
    );
  }

  Widget _resumoGeral(CartoesSuccessState state) {
    var limite = 0.0;
    var usado = 0.0;
    var disponivel = 0.0;
    for (final cartao in state.cartoes) {
      final limiteCartao = cartao.limite ?? 0;
      final usadoCartao = cartao.limiteUsado ?? 0;
      limite += limiteCartao;
      usado += usadoCartao;
      disponivel +=
          cartao.limiteDisponivel ??
          (limiteCartao - usadoCartao).clamp(0.0, limiteCartao);
    }
    final percentualUsado = formataPercentualLimite(usado, limite);
    final usos = usoPorBanco(state.cartoes);
    final totalFaturas = totalFaturasAtuais(state.cartoes, state.faturas);
    final vencimento = proximoVencimento(state.cartoes, DateTime.now());
    final quantidade = state.cartoes.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PaginasComAltura(
        onMudou: (pagina) => setState(() => _pagina = pagina),
        paginas: [
          DinixCardDestaque(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                appText(
                  'Limite disponível',
                  color: DinixColors.primary,
                  bold: true,
                  fontSize: AppFontSizes.verySmall,
                ),
                appSizedBox(height: 4),
                appText(
                  formataMoeda(disponivel),
                  bold: true,
                  color: CoresDestaque.texto,
                  fontSize: 28,
                ),
                appSizedBox(height: 12),
                BarraLimiteBancos(
                  limite: limite,
                  usos: usos,
                  fundo: kAuthTopoPreto,
                ),
                appSizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    appText(
                      percentualUsado == null
                          ? 'Usado ${formataMoeda(usado)}'
                          : 'Usado ${formataMoeda(usado)} ($percentualUsado)',
                      color: CoresDestaque.apagado,
                      fontSize: AppFontSizes.verySmall,
                    ),
                    appText(
                      'Limite ${formataMoeda(limite)}',
                      color: CoresDestaque.apagado,
                      fontSize: AppFontSizes.verySmall,
                    ),
                  ],
                ),
                appSizedBox(height: 14),
                _linhaInfos(
                  _info(
                    rotulo: 'Faturas atuais',
                    valor: totalFaturas == null
                        ? null
                        : formataMoeda(totalFaturas),
                    detalhe: quantidade == 1
                        ? '1 cartão'
                        : '$quantidade cartões',
                    escuro: true,
                  ),
                  _info(
                    rotulo: 'Próximo vencimento',
                    valor: vencimento == null
                        ? null
                        : rotuloPrazo(vencimento.dias),
                    detalhe:
                        vencimento?.cartao.banco ?? vencimento?.cartao.nome,
                    escuro: true,
                  ),
                ),
              ],
            ),
          ),
          // Passando para o lado: cada cartão desenhado, com o número mascarado.
          for (final cartao in state.cartoes)
            CartaoVisual(
              cartao: cartao,
              titular: _titular,
              onTap: () => _abrirDetalhe(cartao),
            ),
        ],
      ),
    );
  }

  /// Cards de baixo.
  ///
  /// No resumo aparecem todos. Num cartão escolhido no topo aparece um card
  /// só, que é sempre o mesmo: ao passar para outro cartão ele troca os dados,
  /// a altura se ajusta animada e a barra desliza até o novo uso. A lista
  /// completa só volta (esmaecendo) ao voltar para o resumo.
  Widget _listaCartoes(
    CartoesSuccessState state,
    List<CartaoCreditoModel> visiveis,
  ) {
    final selecionado = _pagina > 0 && visiveis.length == 1
        ? visiveis.first
        : null;
    const duracao = Duration(milliseconds: 380);
    return AnimatedSize(
      duration: duracao,
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (atual, anteriores) => Stack(
          alignment: Alignment.topCenter,
          children: [...anteriores, ?atual],
        ),
        transitionBuilder: (child, animacao) =>
            FadeTransition(opacity: animacao, child: child),
        child: selecionado == null
            ? Column(
                key: const ValueKey('todos'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final cartao in state.cartoes)
                    _item(cartao, state.faturas[cartao.id]),
                ],
              )
            // Mesma chave para qualquer cartão: o card não é recriado.
            : KeyedSubtree(
                key: const ValueKey('um'),
                child: _item(selecionado, state.faturas[selecionado.id]),
              ),
      ),
    );
  }

  Widget _item(CartaoCreditoModel cartao, List<FaturaCartaoModel>? faturas) {
    final limite = cartao.limite ?? 0;
    final usado = cartao.limiteUsado ?? 0;
    final disponivel =
        cartao.limiteDisponivel ?? (limite - usado).clamp(0.0, limite);
    final percentual = limite <= 0 ? 0.0 : (usado / limite).clamp(0.0, 1.0);
    final percentualUsado = formataPercentualLimite(usado, limite);
    final alerta = alertaLimite(usado: usado, limite: limite);
    final corBanco = corDoBanco(cartao.banco, fallback: cartao.nome);
    final diaVencimento = cartao.diaVencimento;
    final diaFechamento = cartao.diaFechamento;
    final fechadas = faturas == null ? 0.0 : totalFaturasFechadas(faturas);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: DinixColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: () => _abrirDetalhe(cartao),
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _trocaSuave(
                  chave: cartao.id,
                  child: Row(
                    children: [
                      bancoIcon(
                        banco: cartao.banco,
                        fallback: cartao.nome,
                        size: 32,
                      ),
                      appSizedBox(width: AppSpacing.normal),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            appText(
                              cartao.nome ?? '',
                              bold: true,
                              color: DinixColors.textPrimary,
                            ),
                            appText(
                              cartao.banco ?? '',
                              color: DinixColors.textMuted,
                              fontSize: AppFontSizes.verySmall,
                            ),
                          ],
                        ),
                      ),
                      appSizedBox(width: AppSpacing.normal),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          appText(
                            'Disponível',
                            color: DinixColors.textMuted,
                            fontSize: AppFontSizes.verySmall,
                          ),
                          appText(
                            formataMoeda(disponivel),
                            bold: true,
                            color: DinixColors.textPrimary,
                            fontSize: AppFontSizes.normal,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                appSizedBox(height: 12),
                _barraUso(percentual, corBanco),
                _trocaSuave(
                  chave: cartao.id,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      appSizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          appText(
                            '${formataMoeda(usado)} de ${formataMoeda(limite)}',
                            color: DinixColors.textMuted,
                            fontSize: AppFontSizes.verySmall,
                          ),
                          if (percentualUsado != null)
                            appText(
                              percentualUsado,
                              color: DinixColors.textMuted,
                              fontSize: AppFontSizes.verySmall,
                            ),
                        ],
                      ),
                      if (alerta != AlertaLimite.nenhum) ...[
                        appSizedBox(height: 8),
                        _alerta(alerta),
                      ],
                      if (fechadas > 0) ...[
                        appSizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Phosphor.receipt,
                              size: 16,
                              color: DinixColors.textMuted,
                            ),
                            appSizedBox(width: 6),
                            Expanded(
                              child: appText(
                                'Fatura fechada a pagar: ${formataMoeda(fechadas)}',
                                bold: true,
                                color: DinixColors.textPrimary,
                                fontSize: AppFontSizes.verySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                      appSizedBox(height: 12),
                      _linhaInfos(
                        _info(
                          rotulo: 'Fatura atual',
                          valor: faturas == null
                              ? null
                              : formataMoeda(totalFaturaAtual(faturas)),
                        ),
                        _info(
                          rotulo: 'Próxima fatura',
                          valor: faturas == null
                              ? null
                              : formataMoeda(
                                  proximaFatura(faturas)?.valor ?? 0,
                                ),
                        ),
                      ),
                      if (diaVencimento != null && diaFechamento != null) ...[
                        appSizedBox(height: 10),
                        _linhaInfos(
                          _info(
                            rotulo: 'Vence dia $diaVencimento',
                            valor: rotuloPrazo(
                              diasAteDia(diaVencimento, DateTime.now()),
                            ),
                          ),
                          _info(
                            rotulo: 'Melhor dia de compra',
                            valor: 'Dia ${melhorDiaCompra(diaFechamento)}',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Textos do card: ao trocar de cartão ([chave] muda), o antigo esmaece e
  /// o novo aparece. Com o mesmo cartão (ex.: ao atualizar), não anima.
  Widget _trocaSuave({required Object? chave, required Widget child}) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (atual, anteriores) => Stack(
        alignment: Alignment.topLeft,
        children: [...anteriores, ?atual],
      ),
      transitionBuilder: (child, animacao) =>
          FadeTransition(opacity: animacao, child: child),
      child: KeyedSubtree(key: ValueKey(chave), child: child),
    );
  }

  Widget _bodyBuilder() {
    return BlocBuilder<CartoesBloc, CartoesState>(
      bloc: bloc,
      builder: (context, state) {
        if (state is CartoesLoadingState || state is CartoesInitialState) {
          return appLoadingDinix();
        }
        if (state is CartoesErrorState) {
          return appErrorState(
            errorModel: state.errorModel,
            subtitle: state.errorModel.mensagem ?? 'Erro ao carregar cartões.',
            onRetry: () => bloc.add(CartoesLoadEvent(forceRefresh: true)),
          );
        }
        if (state is CartoesSuccessState) {
          Future<void> atualizar() => awaitBlocRefresh(
            bloc,
            isDone: (state) =>
                state is CartoesSuccessState || state is CartoesErrorState,
            dispatch: () => bloc.add(CartoesLoadEvent(forceRefresh: true)),
          );

          if (state.cartoes.isEmpty) {
            return listaRefreshVazia(
              context: context,
              onRefresh: atualizar,
              child: emptyMessage(
                title: 'Nenhum cartão',
                subtitle:
                    'Cadastre um cartão vinculado a uma conta para compras no crédito.',
                icon: Phosphor.creditCard,
              ),
            );
          }
          final visiveis = _cartoesVisiveis(state.cartoes);
          final filtrando = visiveis.length != state.cartoes.length;
          return listaRefreshBuilder(
            onRefresh: atualizar,
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: 2 + (state.loadingMore && !filtrando ? 1 : 0),
            itemBuilder: (_, index) {
              if (index == 0) return _resumoGeral(state);
              if (index == 1) return _listaCartoes(state, visiveis);
              return Padding(
                padding: const EdgeInsets.all(16),
                child: appLoadingDinix(size: 24),
              );
            },
          );
        }
        return appLoadingDinix();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return dinixMenuScaffold(
      title: 'Cartões',
      onAdd: () => _abrirCadastro(),
      addTooltip: 'Novo cartão',
      body: _bodyBuilder(),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    bloc.close();
    super.dispose();
  }
}
