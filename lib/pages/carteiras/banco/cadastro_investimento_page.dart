import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/investimento_model.dart';
import 'package:app_dinix/services/banco_service.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_opcoes.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa { valor, nome, tipo }

class CadastroInvestimentoPage extends StatefulWidget {
  /// Nome do banco: é ele que liga o investimento à tela do banco.
  final String instituicao;
  final InvestimentoModel? investimento;

  const CadastroInvestimentoPage({
    super.key,
    required this.instituicao,
    this.investimento,
  });

  @override
  State<CadastroInvestimentoPage> createState() =>
      _CadastroInvestimentoPageState();
}

class _CadastroInvestimentoPageState extends State<CadastroInvestimentoPage> {
  final GlobalKey<FluxoEtapasState> _fluxo = GlobalKey();
  final TextEditingController _valorController = TextEditingController();
  late final AppFormField _nomeForm;
  late String _tipo;
  bool _carregando = false;

  bool get _isEdit => widget.investimento?.id != null;

  @override
  void initState() {
    super.initState();
    _tipo = widget.investimento?.tipo ?? TipoInvestimento.rendaFixa;
    _valorController.text = formataMoedaCampo(
      widget.investimento?.valorAtual ?? 0,
    );
    _nomeForm = criarCampoDinix(
      context: context,
      hint: 'Ex.: CDB, Tesouro Selic',
      icon: Phosphor.trendUp,
    );
    _nomeForm.controller.text = widget.investimento?.nome ?? '';
  }

  Future<void> _executar(
    Future<void> Function() acao,
    String mensagem,
  ) async {
    setState(() => _carregando = true);
    try {
      await acao();
      showToastSuccess(message: mensagem);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      showAppErrorFromException(e);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _salvar() async {
    final investimento = InvestimentoModel(
      id: widget.investimento?.id,
      nome: _nomeForm.value.trim(),
      instituicao: widget.instituicao,
      tipo: _tipo,
      valorAtual: parseValor(_valorController.text) ?? 0,
    );
    await _executar(
      () => _isEdit
          ? atualizarInvestimento(investimento)
          : criarInvestimento(investimento),
      _isEdit ? 'Investimento atualizado' : 'Investimento cadastrado',
    );
  }

  Future<void> _remover() async {
    final id = widget.investimento?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Remover investimento',
      message: 'Este investimento será removido. Deseja continuar?',
      confirmLabel: 'Remover',
      destructive: true,
    );
    if (ok != true) return;
    await _executar(() => removerInvestimento(id), 'Investimento removido');
  }

  List<EtapaFluxo> _etapas() {
    final rotuloValor = _isEdit ? 'Valor atual' : 'Valor investido';

    return [
      EtapaFluxo(
        chave: _Etapa.valor,
        titulo: _isEdit ? 'Quanto vale hoje?' : 'Quanto você investiu?',
        explicacao: 'Digite o valor ou use os botões para somar.',
        conteudo: () => ValorEtapa(
          controller: _valorController,
          onChanged: () => setState(() {}),
        ),
        revisao: {
          rotuloValor: formataMoeda(parseValor(_valorController.text)),
        },
        validar: () => validateValorOpcional(_valorController.text),
      ),
      EtapaFluxo(
        chave: _Etapa.nome,
        titulo: 'Qual é o investimento?',
        explicacao: 'Esse nome aparece na tela do banco.',
        conteudo: () => _nomeForm.formulario,
        revisao: {'Nome': _nomeForm.value.trim()},
        validar: () => validateObrigatorio(_nomeForm.value, campo: 'Nome'),
      ),
      EtapaFluxo(
        chave: _Etapa.tipo,
        titulo: 'Que tipo de investimento é?',
        explicacao: 'Ajuda a separar sua carteira.',
        conteudo: () => opcoesEtapa<String>(
          valores: TipoInvestimento.todos,
          selecionado: _tipo,
          rotulo: TipoInvestimento.rotulo,
          onEscolher: (tipo) {
            setState(() => _tipo = tipo);
            _fluxo.currentState?.avancarAposEscolha();
          },
        ),
        revisao: {'Tipo': TipoInvestimento.rotulo(_tipo)},
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return FluxoEtapas(
      key: _fluxo,
      titulo: _isEdit ? 'Editar investimento' : 'Novo investimento',
      etapas: _etapas,
      edicao: _isEdit,
      tituloRevisao: _isEdit ? 'Dados do investimento' : 'Está tudo certo?',
      tituloSalvar: _isEdit ? AppStrings.salvar : 'Cadastrar',
      onSalvar: _salvar,
      salvando: _carregando,
      tituloExcluir: 'Remover',
      onExcluir: _isEdit ? _remover : null,
    );
  }

  @override
  void dispose() {
    _valorController.dispose();
    super.dispose();
  }
}
