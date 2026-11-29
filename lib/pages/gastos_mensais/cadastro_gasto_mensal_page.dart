import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/app_config/apple_intelligence_bridge.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/service/api_error.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/models/gasto_mensal_model.dart';
import 'package:app_dinix/pages/carteiras/carteiras_service.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartoes_service.dart';
import 'package:app_dinix/pages/gastos_mensais/gastos_mensais_service.dart';
import 'package:app_dinix/widgets/app_cadastro_style.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_opcoes.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa { valor, nome, pagamento, destino, dia, periodo }

class CadastroGastoMensalPage extends StatefulWidget {
  final GastoMensalModel? gasto;

  const CadastroGastoMensalPage({super.key, this.gasto});

  @override
  State<CadastroGastoMensalPage> createState() =>
      _CadastroGastoMensalPageState();
}

class _CadastroGastoMensalPageState extends State<CadastroGastoMensalPage> {
  final GlobalKey<FluxoEtapasState> _fluxo = GlobalKey();
  final TextEditingController _valorController = TextEditingController();

  late final AppFormField _nomeForm;
  late final bool _isEdit;

  bool _loading = true;
  List<ContaModel> _contas = [];
  List<CartaoCreditoModel> _cartoes = [];

  String _formaPagamento = FormaPagamento.pix;
  String? _idConta;
  String? _idCartao;
  int _diaPagar = 1;
  late DateTime _dataInicio;
  DateTime? _mesFinal;
  bool _pagoEsseMes = false;
  bool _salvando = false;

  bool get _credito => FormaPagamento.usaCartao(_formaPagamento);

  @override
  void initState() {
    super.initState();
    _isEdit = widget.gasto?.id != null && widget.gasto!.id!.isNotEmpty;
    _formaPagamento = widget.gasto?.formaPagamento ?? FormaPagamento.pix;
    _idConta = widget.gasto?.idConta;
    _idCartao = widget.gasto?.idCartaoCredito;
    _diaPagar = widget.gasto?.diaVencimento ?? 1;
    if (_diaPagar < 1) _diaPagar = 1;
    if (_diaPagar > 31) _diaPagar = 31;
    _dataInicio = _parseData(widget.gasto?.dataInicio) ?? DateTime.now();
    _dataInicio = DateTime(
      _dataInicio.year,
      _dataInicio.month,
      _dataInicio.day,
    );
    final fim = _parseData(widget.gasto?.dataFim);
    if (fim != null) {
      _mesFinal = DateTime(fim.year, fim.month, 1);
    }
    _criarCampos();
    _preencher();
    _carregarLookups();
    final id = widget.gasto?.id;
    if (id != null && id.isNotEmpty) {
      setAppleIntelligenceOnScreenEntity(
        type: AppleIntelligenceEntityType.gastoMensal,
        id: id,
        title: widget.gasto?.nome,
      );
    }
  }

  DateTime? _parseData(String? iso) {
    if (iso == null || iso.length < 10) return null;
    return DateTime.tryParse(iso.substring(0, 10));
  }

  void _criarCampos() {
    _nomeForm = criarCampoDinix(
      context: context,
      hint: 'Nome do gasto',
      icon: PhosphorFill.calendarBlank,
    );
  }

  void _preencher() {
    final item = widget.gasto;
    if (item?.valor != null) {
      _valorController.text = formataMoedaCampo(item!.valor);
    }
    if (item == null) return;
    _nomeForm.controller.text = item.nome ?? '';
  }

  Future<void> _carregarLookups() async {
    try {
      final contas = await listarContas(forceRefresh: false);
      final cartoes = await listarCartoes(forceRefresh: false);
      if (!mounted) return;
      setState(() {
        _contas = contas.itens;
        _cartoes = cartoes.itens;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppErrorSnackbar(errorModelFromException(e));
    }
  }

  void _avancarAposEscolha() => _fluxo.currentState?.avancarAposEscolha();

  void _selecionarPagamento(String forma) {
    setState(() {
      _formaPagamento = forma;
      if (FormaPagamento.usaCartao(forma)) {
        _idConta = null;
      } else {
        _idCartao = null;
      }
    });
    _avancarAposEscolha();
  }

  String? _dataFimIso() {
    final mes = _mesFinal;
    if (mes == null) return null;
    final ultimo = DateTime(mes.year, mes.month + 1, 0);
    return dateTimeParaIso(ultimo);
  }

  Future<void> _salvar() async {
    final valor = parseValor(
      _valorController.text,
    )!.clamp(kCadastroValorMinimo, kCadastroValorMaximo).toDouble();

    setState(() => _salvando = true);
    try {
      await salvarGastoMensal(
        GastoMensalModel(
          id: widget.gasto?.id,
          nome: _nomeForm.value.trim(),
          valor: valor,
          formaPagamento: _formaPagamento,
          idConta: _credito ? null : _idConta,
          idCartaoCredito: _credito ? _idCartao : null,
          diaVencimento: _diaPagar,
          dataInicio: dateTimeParaIso(_dataInicio),
          dataFim: _dataFimIso(),
          recorrencia: Recorrencia.mensal,
          pagamentoHoje: !_isEdit && _pagoEsseMes,
        ),
      );
      if (!mounted) return;
      showToastSuccess(
        message: _isEdit
            ? 'Gasto mensal atualizado'
            : 'Gasto mensal cadastrado',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      showAppErrorSnackbar(errorModelFromException(e));
    }
  }

  Future<void> _excluir() async {
    final id = widget.gasto?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Excluir gasto mensal',
      message: 'O gasto deixará de aparecer nas cobranças. Deseja continuar?',
      confirmLabel: 'Excluir',
      destructive: true,
    );
    if (ok != true) return;
    setState(() => _salvando = true);
    try {
      await removerGastoMensal(id);
      if (!mounted) return;
      showToastSuccess(message: 'Gasto mensal excluído');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      showAppErrorSnackbar(errorModelFromException(e));
    }
  }

  Widget _conteudoDestino() {
    void escolher(void Function() marcar) {
      setState(marcar);
      _avancarAposEscolha();
    }

    if (_credito) {
      return opcoesCartao(
        cartoes: _cartoes,
        idSelecionado: _idCartao,
        onEscolher: (id) => escolher(() => _idCartao = id),
      );
    }
    return opcoesConta(
      contas: _contas,
      idSelecionado: _idConta,
      onEscolher: (id) => escolher(() => _idConta = id),
    );
  }

  String? _validarDestino() {
    if (_credito) {
      return _idCartao == null || _idCartao!.isEmpty
          ? 'Selecione um cartão'
          : null;
    }
    return _idConta == null || _idConta!.isEmpty ? 'Selecione uma conta' : null;
  }

  List<EtapaFluxo> _etapas() {
    final conta = _contas.where((c) => c.id == _idConta).firstOrNull;
    final cartao = _cartoes.where((c) => c.id == _idCartao).firstOrNull;

    return [
      EtapaFluxo(
        chave: _Etapa.valor,
        titulo: 'Quanto você paga por mês?',
        explicacao: 'Digite o valor ou use os botões para somar.',
        conteudo: () => ValorEtapa(
          controller: _valorController,
          onChanged: () => setState(() {}),
        ),
        revisao: {'Valor': formataMoeda(parseValor(_valorController.text))},
        validar: () => validateValor(_valorController.text),
      ),
      EtapaFluxo(
        chave: _Etapa.nome,
        titulo: 'Que gasto é esse?',
        explicacao: 'Como aluguel, internet ou academia.',
        conteudo: () => _nomeForm.formulario,
        revisao: {'Nome': _nomeForm.value.trim()},
        validar: () => validateObrigatorio(_nomeForm.value, campo: 'Nome'),
      ),
      EtapaFluxo(
        chave: _Etapa.pagamento,
        titulo: 'Como será o pagamento?',
        explicacao: 'Define de onde o dinheiro sai todo mês.',
        conteudo: () => opcoesEtapa<String>(
          valores: FormaPagamento.valores,
          selecionado: _formaPagamento,
          rotulo: FormaPagamento.rotulo,
          onEscolher: _selecionarPagamento,
        ),
        revisao: {'Pagamento': FormaPagamento.rotulo(_formaPagamento)},
      ),
      EtapaFluxo(
        chave: _Etapa.destino,
        titulo: _credito ? 'Em qual cartão?' : 'De qual conta sai?',
        explicacao: _credito
            ? 'O gasto entra na fatura desse cartão.'
            : 'O saldo dessa conta diminui a cada pagamento.',
        conteudo: _conteudoDestino,
        revisao: _credito
            ? {'Cartão': cartao?.nome ?? 'Não informado'}
            : {'Conta': conta?.nome ?? 'Não informada'},
        validar: _validarDestino,
      ),
      EtapaFluxo(
        chave: _Etapa.dia,
        titulo: 'Em que dia você paga?',
        explicacao: 'A cobrança aparece nesse dia de cada mês.',
        conteudo: () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            cadastroCampoInteiro(
              valor: _diaPagar,
              min: 1,
              max: 31,
              onChanged: (v) => setState(() => _diaPagar = v),
              rotulo: (v) => 'Dia $v',
            ),
            if (!_isEdit)
              cadastroSwitch(
                titulo: 'Pago esse mês',
                subtitulo:
                    'Já registra o pagamento agora na conta ou cartão escolhido.',
                value: _pagoEsseMes,
                onChanged: (v) => setState(() => _pagoEsseMes = v),
              ),
          ],
        ),
        revisao: {
          'Dia de pagar': 'Dia $_diaPagar',
          if (!_isEdit) 'Pago esse mês': _pagoEsseMes ? 'Sim' : 'Não',
        },
      ),
      EtapaFluxo(
        chave: _Etapa.periodo,
        titulo: 'Por quanto tempo?',
        explicacao: 'Sem mês final, ele continua até você remover.',
        conteudo: () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            cadastroSecao(
              'Início',
              opcoesData(
                data: _dataInicio,
                onEscolher: (d) => setState(() => _dataInicio = d),
              ),
            ),
            cadastroCampoMesFinal(
              mes: _mesFinal,
              onChanged: (m) => setState(() => _mesFinal = m),
            ),
          ],
        ),
        revisao: {
          'Início': isoParaBr(dateTimeParaIso(_dataInicio)),
          'Mês final': rotuloMesFinal(_mesFinal),
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return FluxoEtapas(
      key: _fluxo,
      titulo: _isEdit ? 'Editar gasto mensal' : 'Novo gasto mensal',
      etapas: _etapas,
      edicao: _isEdit,
      tituloRevisao: _isEdit ? 'Dados do gasto' : 'Está tudo certo?',
      tituloSalvar: _isEdit ? AppStrings.salvar : 'Cadastrar',
      onSalvar: _salvar,
      carregando: _loading,
      salvando: _salvando,
      onExcluir: _isEdit ? _excluir : null,
    );
  }

  @override
  void dispose() {
    clearAppleIntelligenceOnScreenEntity();
    _valorController.dispose();
    super.dispose();
  }
}
