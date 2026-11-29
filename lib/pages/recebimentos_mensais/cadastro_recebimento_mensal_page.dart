import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/service/api_error.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/models/recebimento_mensal_model.dart';
import 'package:app_dinix/pages/carteiras/carteiras_service.dart';
import 'package:app_dinix/pages/recebimentos_mensais/recebimentos_mensais_service.dart';
import 'package:app_dinix/widgets/app_cadastro_style.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_opcoes.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa { valor, nome, conta, dia, periodo }

class CadastroRecebimentoMensalPage extends StatefulWidget {
  final RecebimentoMensalModel? recebimento;

  const CadastroRecebimentoMensalPage({super.key, this.recebimento});

  @override
  State<CadastroRecebimentoMensalPage> createState() =>
      _CadastroRecebimentoMensalPageState();
}

class _CadastroRecebimentoMensalPageState
    extends State<CadastroRecebimentoMensalPage> {
  final GlobalKey<FluxoEtapasState> _fluxo = GlobalKey();
  final TextEditingController _valorController = TextEditingController();

  late final AppFormField _nomeForm;
  late final bool _isEdit;

  bool _loading = true;
  List<ContaModel> _contas = [];

  String? _idConta;
  int _diaReceber = 1;
  late DateTime _dataInicio;
  DateTime? _mesFinal;
  bool _recebidoEsseMes = false;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _isEdit =
        widget.recebimento?.id != null && widget.recebimento!.id!.isNotEmpty;
    _idConta = widget.recebimento?.idConta;
    _diaReceber = widget.recebimento?.diaRecebimento ?? 1;
    if (_diaReceber < 1) _diaReceber = 1;
    if (_diaReceber > 31) _diaReceber = 31;
    _dataInicio = _parseData(widget.recebimento?.dataInicio) ?? DateTime.now();
    _dataInicio = DateTime(
      _dataInicio.year,
      _dataInicio.month,
      _dataInicio.day,
    );
    final fim = _parseData(widget.recebimento?.dataFim);
    if (fim != null) {
      _mesFinal = DateTime(fim.year, fim.month, 1);
    }
    _criarCampos();
    _preencher();
    _carregarLookups();
  }

  DateTime? _parseData(String? iso) {
    if (iso == null || iso.length < 10) return null;
    return DateTime.tryParse(iso.substring(0, 10));
  }

  void _criarCampos() {
    _nomeForm = criarCampoDinix(
      context: context,
      hint: 'Ex.: Salário',
      icon: PhosphorFill.trendUp,
    );
  }

  void _preencher() {
    final item = widget.recebimento;
    if (item?.valor != null) {
      _valorController.text = formataMoedaCampo(item!.valor);
    }
    if (item == null) return;
    _nomeForm.controller.text = item.nome ?? '';
  }

  Future<void> _carregarLookups() async {
    try {
      final contas = await listarContas(forceRefresh: false);
      if (!mounted) return;
      setState(() {
        _contas = contas.itens;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppErrorSnackbar(errorModelFromException(e));
    }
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
      await salvarRecebimentoMensal(
        RecebimentoMensalModel(
          id: widget.recebimento?.id,
          nome: _nomeForm.value.trim(),
          valor: valor,
          idConta: _idConta,
          diaRecebimento: _diaReceber,
          dataInicio: dateTimeParaIso(_dataInicio),
          dataFim: _dataFimIso(),
          recorrencia: Recorrencia.mensal,
          recebimentoHoje: !_isEdit && _recebidoEsseMes,
        ),
      );
      if (!mounted) return;
      showToastSuccess(
        message: _isEdit
            ? 'Recebimento atualizado'
            : 'Recebimento mensal cadastrado',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      showAppErrorSnackbar(errorModelFromException(e));
    }
  }

  Future<void> _excluir() async {
    final id = widget.recebimento?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Excluir recebimento',
      message: 'Ele deixará de entrar na projeção mensal. Continuar?',
      confirmLabel: 'Excluir',
      destructive: true,
    );
    if (ok != true) return;
    setState(() => _salvando = true);
    try {
      await removerRecebimentoMensal(id);
      if (!mounted) return;
      showToastSuccess(message: 'Recebimento excluído');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      showAppErrorSnackbar(errorModelFromException(e));
    }
  }

  List<EtapaFluxo> _etapas() {
    final conta = _contas.where((c) => c.id == _idConta).firstOrNull;

    return [
      EtapaFluxo(
        chave: _Etapa.valor,
        titulo: 'Quanto você recebe por mês?',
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
        titulo: 'Como quer chamar esse recebimento?',
        explicacao: 'Esse nome aparece na sua projeção mensal.',
        conteudo: () => _nomeForm.formulario,
        revisao: {'Nome': _nomeForm.value.trim()},
        validar: () => validateObrigatorio(_nomeForm.value, campo: 'Nome'),
      ),
      EtapaFluxo(
        chave: _Etapa.conta,
        titulo: 'Em qual conta ele entra?',
        explicacao: 'O saldo dessa conta aumenta a cada recebimento.',
        conteudo: () => opcoesConta(
          contas: _contas,
          idSelecionado: _idConta,
          textoVazio: 'Cadastre uma conta antes.',
          onEscolher: (id) {
            setState(() => _idConta = id);
            _fluxo.currentState?.avancarAposEscolha();
          },
        ),
        revisao: {'Conta': conta?.nome ?? 'Não informada'},
        validar: () => _idConta == null || _idConta!.isEmpty
            ? 'Selecione a conta de destino'
            : null,
      ),
      EtapaFluxo(
        chave: _Etapa.dia,
        titulo: 'Em que dia você recebe?',
        explicacao: 'O recebimento aparece para confirmar nesse dia.',
        conteudo: () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            cadastroCampoInteiro(
              valor: _diaReceber,
              min: 1,
              max: 31,
              onChanged: (v) => setState(() => _diaReceber = v),
              rotulo: (v) => 'Dia $v',
            ),
            if (!_isEdit)
              cadastroSwitch(
                titulo: 'Recebido esse mês',
                subtitulo: 'Já credita o valor agora na conta selecionada.',
                value: _recebidoEsseMes,
                onChanged: (v) => setState(() => _recebidoEsseMes = v),
              ),
          ],
        ),
        revisao: {
          'Dia do recebimento': 'Dia $_diaReceber',
          if (!_isEdit) 'Recebido esse mês': _recebidoEsseMes ? 'Sim' : 'Não',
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
      titulo: _isEdit ? 'Editar recebimento' : 'Novo recebimento mensal',
      etapas: _etapas,
      edicao: _isEdit,
      tituloRevisao: _isEdit ? 'Dados do recebimento' : 'Está tudo certo?',
      tituloSalvar: _isEdit ? AppStrings.salvar : 'Cadastrar',
      onSalvar: _salvar,
      carregando: _loading,
      salvando: _salvando,
      onExcluir: _isEdit ? _excluir : null,
    );
  }

  @override
  void dispose() {
    _valorController.dispose();
    super.dispose();
  }
}
