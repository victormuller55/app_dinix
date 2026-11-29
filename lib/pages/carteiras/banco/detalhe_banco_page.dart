import 'package:app_dinix/widgets/dinix_scaffold.dart';
import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/app_config/bancos_catalogo.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/models/banco_resumo_model.dart';
import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/models/emprestimo_model.dart';
import 'package:app_dinix/models/investimento_model.dart';
import 'package:app_dinix/pages/carteiras/banco/cadastro_emprestimo_page.dart';
import 'package:app_dinix/pages/carteiras/banco/cadastro_investimento_page.dart';
import 'package:app_dinix/pages/carteiras/cadastro_conta/cadastro_conta_page.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cadastro_cartao/cadastro_cartao_page.dart';
import 'package:app_dinix/pages/carteiras/cartoes/detalhe_cartao/detalhe_cartao_page.dart';
import 'package:app_dinix/services/banco_service.dart';
import 'package:app_dinix/widgets/app_error_state.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:app_dinix/widgets/banco_icon.dart';
import 'package:app_dinix/widgets/fade_slide_in.dart';
import 'package:app_dinix/widgets/lista_refresh.dart';
import 'package:app_dinix/widgets/dinix_card_destaque.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

class DetalheBancoPage extends StatefulWidget {
  final ContaModel conta;

  const DetalheBancoPage({super.key, required this.conta});

  @override
  State<DetalheBancoPage> createState() => _DetalheBancoPageState();
}

class _DetalheBancoPageState extends State<DetalheBancoPage> {
  BancoResumoModel? _resumo;
  bool _carregando = true;
  String? _erro;

  String get _nomeBanco =>
      _resumo?.nomeBanco ?? widget.conta.nomeBanco ?? widget.conta.nome ?? '';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar({bool mostrarErro = true}) async {
    final id = widget.conta.id;
    if (id == null || id.isEmpty) return;
    setState(() {
      _carregando = _resumo == null;
      _erro = null;
    });
    try {
      final resumo = await buscarResumoBanco(id);
      if (!mounted) return;
      setState(() {
        _resumo = resumo;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = e.toString();
      });
      if (mostrarErro) showAppErrorFromException(e);
    }
  }

  Future<void> _abrir(Widget pagina) async {
    await Navigator.of(
      context,
    ).push(CupertinoPageRoute(builder: (_) => pagina));
    if (mounted) await _carregar();
  }

  Future<void> _editarConta(ContaModel conta) async {
    final salvo = await Navigator.of(context).push<bool>(
      CupertinoPageRoute(builder: (_) => CadastroContaPage(conta: conta)),
    );
    if (salvo != true || !mounted) return;
    await _carregar(mostrarErro: false);
    // A conta aberta pode ter sido removida na edição.
    if (_erro != null && mounted) Navigator.of(context).pop();
  }

  Widget _card({required Widget child, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: DinixColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }

  Widget _rotuloValor(String rotulo, double valor, {bool escuro = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        appText(
          rotulo,
          color: escuro ? CoresDestaque.apagado : DinixColors.textMuted,
          fontSize: AppFontSizes.verySmall,
        ),
        appSizedBox(height: 2),
        appText(
          formataMoeda(valor),
          bold: true,
          color: escuro ? CoresDestaque.texto : DinixColors.textPrimary,
          fontSize: AppFontSizes.small,
        ),
      ],
    );
  }

  Widget _linha(Widget esquerda, Widget direita) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: esquerda),
        appSizedBox(width: AppSpacing.normal),
        Expanded(child: direita),
      ],
    );
  }

  Widget _resumoBanco(BancoResumoModel resumo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DinixCardDestaque(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                bancoIcon(
                  banco: _nomeBanco,
                  size: 42,
                  gradient: BancosCatalogo.porNome(_nomeBanco)?.gradiente,
                ),
                appSizedBox(width: AppSpacing.normal),
                Expanded(
                  child: appText(
                    _nomeBanco,
                    bold: true,
                    color: CoresDestaque.texto,
                    fontSize: AppFontSizes.normal,
                  ),
                ),
              ],
            ),
            appSizedBox(height: AppSpacing.medium),
            appText(
              'Valor na conta',
              color: DinixColors.primary,
              bold: true,
              fontSize: AppFontSizes.verySmall,
            ),
            appSizedBox(height: 4),
            appText(
              formataMoeda(resumo.saldoContas),
              bold: true,
              color: CoresDestaque.texto,
              fontSize: 28,
            ),
            appSizedBox(height: 14),
            _linha(
              _rotuloValor(
                'Limite disponível',
                resumo.limiteDisponivel,
                escuro: true,
              ),
              _rotuloValor('Limite usado', resumo.limiteUsado, escuro: true),
            ),
            appSizedBox(height: 10),
            _linha(
              _rotuloValor(
                'Investimentos',
                resumo.valorInvestimentos,
                escuro: true,
              ),
              _rotuloValor(
                'Empréstimos a pagar',
                resumo.totalEmprestimos,
                escuro: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tituloSecao(String titulo, {VoidCallback? onAdicionar}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 2),
      child: SizedBox(
        height: 40,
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
            if (onAdicionar != null)
              TextButton(
                onPressed: onAdicionar,
                child: appText(
                  'Adicionar',
                  color: DinixColors.primary,
                  fontSize: AppFontSizes.verySmall,
                  bold: true,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _vazio(String mensagem) {
    return _card(
      child: appText(
        mensagem,
        color: DinixColors.textMuted,
        fontSize: AppFontSizes.verySmall,
      ),
    );
  }

  Widget _barra(double valor, Color cor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: valor,
        minHeight: 6,
        color: cor,
        backgroundColor: DinixColors.textMuted.withValues(alpha: 0.2),
      ),
    );
  }

  /// Título e detalhe à esquerda, valor e detalhe à direita.
  Widget _linhaItem({
    required String titulo,
    required String subtitulo,
    required String valor,
    String? detalheValor,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              appText(titulo, bold: true, color: DinixColors.textPrimary),
              appSizedBox(height: 2),
              appText(
                subtitulo,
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
              valor,
              bold: true,
              color: DinixColors.textPrimary,
              fontSize: AppFontSizes.normal,
            ),
            if (detalheValor != null) ...[
              appSizedBox(height: 2),
              appText(
                detalheValor,
                color: DinixColors.textMuted,
                fontSize: AppFontSizes.verySmall,
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _itemConta(ContaModel conta) {
    return _card(
      onTap: () => _editarConta(conta),
      child: _linhaItem(
        titulo: conta.nome ?? _nomeBanco,
        subtitulo: TipoConta.rotulo(conta.tipoConta),
        valor: formataMoeda(conta.saldoAtual ?? conta.saldoInicial),
      ),
    );
  }

  Widget _itemCartao(CartaoCreditoModel cartao, Color cor) {
    final limite = cartao.limite ?? 0;
    final usado = cartao.limiteUsado ?? 0;
    final diaVencimento = cartao.diaVencimento;

    return _card(
      onTap: () => _abrir(DetalheCartaoPage(cartao: cartao)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _linhaItem(
            titulo: cartao.nome ?? '',
            subtitulo: diaVencimento == null
                ? 'Cartão de crédito'
                : 'Vence dia $diaVencimento',
            valor: formataMoeda(
              cartao.limiteDisponivel ?? (limite - usado).clamp(0.0, limite),
            ),
            detalheValor: 'disponível',
          ),
          appSizedBox(height: 12),
          _barra(limite <= 0 ? 0 : (usado / limite).clamp(0.0, 1.0), cor),
          appSizedBox(height: 6),
          appText(
            '${formataMoeda(usado)} de ${formataMoeda(limite)}',
            color: DinixColors.textMuted,
            fontSize: AppFontSizes.verySmall,
          ),
        ],
      ),
    );
  }

  String? _rentabilidade(InvestimentoModel investimento) {
    final percentual = investimento.percentualRentabilidade;
    if (percentual == null || (investimento.totalInvestido ?? 0) <= 0) {
      return null;
    }
    final sinal = percentual > 0 ? '+' : '';
    final texto = percentual.toStringAsFixed(1).replaceAll('.', ',');
    return '$sinal$texto%';
  }

  Widget _itemInvestimento(InvestimentoModel investimento) {
    return _card(
      onTap: () => _abrir(
        CadastroInvestimentoPage(
          instituicao: _nomeBanco,
          investimento: investimento,
        ),
      ),
      child: _linhaItem(
        titulo: investimento.nome ?? '',
        subtitulo: investimento.rotuloTipo,
        valor: formataMoeda(investimento.valorAtual),
        detalheValor: _rentabilidade(investimento),
      ),
    );
  }

  Widget _itemEmprestimo(EmprestimoModel emprestimo, Color cor) {
    final restantes = emprestimo.parcelasRestantes ?? 0;
    final total = emprestimo.totalParcelas ?? 0;
    final dia = emprestimo.diaVencimento;
    final quitado = restantes <= 0;

    return _card(
      onTap: () => _abrir(
        CadastroEmprestimoPage(
          idConta: emprestimo.idConta ?? widget.conta.id!,
          emprestimo: emprestimo,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _linhaItem(
            titulo: emprestimo.nome ?? '',
            subtitulo: quitado
                ? 'Quitado'
                : '${formataMoeda(emprestimo.valorParcela)} por mês',
            valor: formataMoeda(emprestimo.valorRestante),
            detalheValor: 'a pagar',
          ),
          appSizedBox(height: 12),
          _barra(emprestimo.progresso, cor),
          appSizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              appText(
                '${emprestimo.parcelasPagas ?? 0} de $total parcelas pagas',
                color: DinixColors.textMuted,
                fontSize: AppFontSizes.verySmall,
              ),
              if (!quitado && dia != null)
                appText(
                  'Vence dia $dia',
                  color: DinixColors.textMuted,
                  fontSize: AppFontSizes.verySmall,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _conteudo(BancoResumoModel resumo) {
    final cor =
        corFromHex(resumo.cor) ??
        BancosCatalogo.porNome(_nomeBanco)?.corColor ??
        DinixColors.primary;
    final idConta = widget.conta.id!;

    return dinixRefresh(
      onRefresh: _carregar,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeSlideIn(index: 0, child: _resumoBanco(resumo)),
          if (resumo.contas.length > 1) ...[
            _tituloSecao('Contas'),
            ...resumo.contas.map(_itemConta),
          ],
          _tituloSecao(
            'Cartões de crédito',
            onAdicionar: () => _abrir(const CadastroCartaoPage()),
          ),
          if (resumo.cartoes.isEmpty)
            _vazio('Nenhum cartão neste banco.')
          else
            ...resumo.cartoes.map((c) => _itemCartao(c, cor)),
          _tituloSecao(
            'Investimentos',
            onAdicionar: () =>
                _abrir(CadastroInvestimentoPage(instituicao: _nomeBanco)),
          ),
          if (resumo.investimentos.isEmpty)
            _vazio('Nenhum investimento neste banco.')
          else
            ...resumo.investimentos.map(_itemInvestimento),
          _tituloSecao(
            'Empréstimos',
            onAdicionar: () => _abrir(CadastroEmprestimoPage(idConta: idConta)),
          ),
          if (resumo.emprestimos.isEmpty)
            _vazio('Nenhum empréstimo neste banco.')
          else
            ...resumo.emprestimos.map((e) => _itemEmprestimo(e, cor)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resumo = _resumo;
    return dinixScaffold(
      title: _nomeBanco,
      centerTitle: true,
      background: DinixColors.background,
      appBarColor: DinixColors.appBar,
      titleColor: DinixColors.onAppBar,
      drawerColor: DinixColors.onAppBar,
      actions: [
        IconButton(
          onPressed: () => _editarConta(widget.conta),
          icon: Icon(Phosphor.pencilSimple, color: DinixColors.appBarIcon),
          tooltip: 'Editar conta',
        ),
      ],
      body: _carregando
          ? appLoadingDinix()
          : resumo == null || _erro != null
          ? appErrorState(
              subtitle: 'Não foi possível carregar este banco.',
              onRetry: _carregar,
            )
          : _conteudo(resumo),
    );
  }
}
