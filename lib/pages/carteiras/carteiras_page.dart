import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/app_config/bancos_catalogo.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/await_bloc_refresh.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/models/banco_resumo_model.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/pages/carteiras/banco/detalhe_banco_page.dart';
import 'package:app_dinix/pages/carteiras/cadastro_conta/cadastro_conta_page.dart';
import 'package:app_dinix/pages/carteiras/carteiras_bloc.dart';
import 'package:app_dinix/pages/carteiras/carteiras_event.dart';
import 'package:app_dinix/pages/carteiras/carteiras_resumo.dart';
import 'package:app_dinix/pages/carteiras/carteiras_state.dart';
import 'package:app_dinix/widgets/app_error_state.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:app_dinix/widgets/banco_icon.dart';
import 'package:app_dinix/widgets/dinix_scaffold.dart';
import 'package:app_dinix/widgets/empty.dart';
import 'package:app_dinix/widgets/lista_refresh.dart';
import 'package:app_dinix/widgets/dinix_card_destaque.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

class CarteirasPage extends StatefulWidget {
  const CarteirasPage({super.key});

  @override
  State<CarteirasPage> createState() => _CarteirasPageState();
}

class _CarteirasPageState extends State<CarteirasPage> {
  final CarteirasBloc bloc = CarteirasBloc();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    bloc.add(CarteirasLoadEvent());
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 120) {
      bloc.add(CarteirasLoadMoreEvent());
    }
  }

  Future<void> _abrirCadastro({ContaModel? conta}) async {
    final salvo = await Navigator.of(context).push<bool>(
      CupertinoPageRoute(builder: (_) => CadastroContaPage(conta: conta)),
    );
    if (salvo == true && mounted) {
      bloc.add(CarteirasLoadEvent(forceRefresh: true));
    }
  }

  Future<void> _abrirBanco(ContaModel conta) async {
    await Navigator.of(
      context,
    ).push(CupertinoPageRoute(builder: (_) => DetalheBancoPage(conta: conta)));
    if (mounted) bloc.add(CarteirasLoadEvent(forceRefresh: true));
  }

  double _totalSaldo(List<ContaModel> contas) {
    return contas.fold(
      0.0,
      (sum, conta) => sum + (conta.saldoAtual ?? conta.saldoInicial ?? 0),
    );
  }

  /// Rótulo pequeno sobre um valor. Sem [valor], mostra um traço.
  Widget _info(String rotulo, double? valor, {bool escuro = false}) {
    // Reduz em vez de quebrar a linha quando o valor é grande.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          appText(
            rotulo,
            color: escuro ? CoresDestaque.apagado : DinixColors.textMuted,
            fontSize: AppFontSizes.verySmall,
          ),
          appSizedBox(height: 2),
          appText(
            valor == null ? '—' : formataMoeda(valor),
            bold: true,
            color: escuro ? CoresDestaque.texto : DinixColors.textPrimary,
            fontSize: AppFontSizes.small,
          ),
        ],
      ),
    );
  }

  Widget _linhaInfos(List<Widget> infos) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < infos.length; i++) ...[
          if (i > 0) appSizedBox(width: AppSpacing.normal),
          Expanded(child: infos[i]),
        ],
      ],
    );
  }

  Widget _resumoTotal(CarteirasSuccessState state) {
    final totais = totaisBancos(state.contas, state.resumos);

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: DinixCardDestaque(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            appText(
              'Total em contas',
              color: DinixColors.primary,
              bold: true,
              fontSize: AppFontSizes.verySmall,
            ),
            appSizedBox(height: 4),
            appText(
              formataMoeda(_totalSaldo(state.contas)),
              bold: true,
              color: CoresDestaque.texto,
              fontSize: 28,
            ),
            appSizedBox(height: 14),
            _linhaInfos([
              _info(
                'Limite disponível',
                totais?.limiteDisponivel,
                escuro: true,
              ),
              _info('Usado nos cartões', totais?.limiteUsado, escuro: true),
            ]),
            appSizedBox(height: 10),
            _linhaInfos([
              _info('Investimentos', totais?.investimentos, escuro: true),
              _info('Empréstimos a pagar', totais?.emprestimos, escuro: true),
            ]),
          ],
        ),
      ),
    );
  }

  /// Só o que existe no banco, para a linha não ficar cheia de zeros.
  List<Widget> _infosBanco(BancoResumoModel? resumo) {
    if (resumo == null) return const [];
    return [
      if (resumo.cartoes.isNotEmpty)
        _info('Limite disponível', resumo.limiteDisponivel),
      if (resumo.investimentos.isNotEmpty)
        _info('Investido', resumo.valorInvestimentos),
      if (resumo.emprestimos.isNotEmpty)
        _info('Empréstimos', resumo.totalEmprestimos),
    ];
  }

  Widget _item(ContaModel conta, BancoResumoModel? resumo) {
    final cor =
        corFromHex(conta.cor) ??
        BancosCatalogo.porNome(conta.nomeBanco)?.corColor ??
        DinixColors.primary;
    final infos = _infosBanco(resumo);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: DinixColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: () => _abrirBanco(conta),
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 42,
                      decoration: BoxDecoration(
                        color: cor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    appSizedBox(width: AppSpacing.normal),
                    bancoIcon(
                      banco: conta.nomeBanco,
                      fallback: conta.nome,
                      size: 42,
                      gradient: BancosCatalogo.porNome(
                        conta.nomeBanco,
                      )?.gradiente,
                    ),
                    appSizedBox(width: AppSpacing.normal),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          appText(
                            conta.nomeBanco ?? conta.nome ?? '',
                            bold: true,
                            color: DinixColors.textPrimary,
                            fontSize: AppFontSizes.small,
                          ),
                          appText(
                            TipoConta.rotulo(conta.tipoConta),
                            color: DinixColors.textMuted,
                            fontSize: AppFontSizes.verySmall,
                          ),
                        ],
                      ),
                    ),
                    appText(
                      formataMoeda(conta.saldoAtual ?? conta.saldoInicial),
                      bold: true,
                      color: DinixColors.textPrimary,
                      fontSize: AppFontSizes.medium,
                    ),
                  ],
                ),
                if (infos.isNotEmpty) ...[
                  appSizedBox(height: 12),
                  _linhaInfos(infos),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lista(CarteirasSuccessState state) {
    Future<void> atualizar() => awaitBlocRefresh(
      bloc,
      isDone: (state) =>
          state is CarteirasSuccessState || state is CarteirasErrorState,
      dispatch: () => bloc.add(CarteirasLoadEvent(forceRefresh: true)),
    );

    if (state.contas.isEmpty) {
      return listaRefreshVazia(
        context: context,
        onRefresh: atualizar,
        child: emptyMessage(
          title: 'Nenhuma conta ainda',
          subtitle: 'Cadastre sua primeira conta para começar a lançar gastos.',
          icon: Phosphor.wallet,
        ),
      );
    }

    return listaRefreshBuilder(
      onRefresh: atualizar,
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      itemCount: state.contas.length + 1 + (state.loadingMore ? 1 : 0),
      itemBuilder: (_, index) {
        if (index == 0) return _resumoTotal(state);
        final contaIndex = index - 1;
        if (contaIndex >= state.contas.length) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: appLoadingDinix(size: 24),
          );
        }
        final conta = state.contas[contaIndex];
        return _item(conta, state.resumos[chaveBanco(conta)]);
      },
    );
  }

  Widget _error(ErrorModel errorModel) {
    return appErrorState(
      errorModel: errorModel,
      subtitle: errorModel.mensagem ?? 'Não foi possível carregar as contas.',
      onRetry: () => bloc.add(CarteirasLoadEvent(forceRefresh: true)),
    );
  }

  Widget _bodyBuilder() {
    return BlocBuilder<CarteirasBloc, CarteirasState>(
      bloc: bloc,
      builder: (context, state) {
        if (state is CarteirasLoadingState || state is CarteirasInitialState) {
          return appLoadingDinix();
        }
        if (state is CarteirasErrorState) return _error(state.errorModel);
        if (state is CarteirasSuccessState) return _lista(state);
        return appLoadingDinix();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return dinixMenuScaffold(
      title: 'Carteiras',
      onAdd: _abrirCadastro,
      addTooltip: 'Nova conta',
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
