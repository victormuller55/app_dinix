import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/emprestimo_model.dart';
import 'package:app_dinix/services/banco_service.dart';
import 'package:app_dinix/widgets/app_cadastro_style.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa { valor, nome, parcelas, dia }

class CadastroEmprestimoPage extends StatefulWidget {
  final String idConta;
  final EmprestimoModel? emprestimo;

  const CadastroEmprestimoPage({
    super.key,
    required this.idConta,
    this.emprestimo,
  });

  @override
  State<CadastroEmprestimoPage> createState() => _CadastroEmprestimoPageState();
}

class _CadastroEmprestimoPageState extends State<CadastroEmprestimoPage> {
  final TextEditingController _parcelaController = TextEditingController();
  late final AppFormField _nomeForm;
  late final AppFormField _totalForm;
  late final AppFormField _pagasForm;
  late int _diaVencimento;
  bool _carregando = false;

  bool get _isEdit => widget.emprestimo?.id != null;

  @override
  void initState() {
    super.initState();
    final emprestimo = widget.emprestimo;
    _diaVencimento = emprestimo?.diaVencimento ?? 10;
    if (emprestimo?.valorParcela != null) {
      _parcelaController.text = formataMoedaCampo(emprestimo!.valorParcela);
    }
    _nomeForm = criarCampoDinix(
      context: context,
      hint: 'Ex.: Empréstimo pessoal',
      icon: Phosphor.handCoins,
    );
    _totalForm = criarCampoDinix(
      context: context,
      hint: 'Total de parcelas. Ex.: 24',
      icon: Phosphor.listNumbers,
      textInputType: TextInputType.number,
    );
    _pagasForm = criarCampoDinix(
      context: context,
      hint: 'Parcelas já pagas. Ex.: 3',
      icon: Phosphor.checkCircle,
      textInputType: TextInputType.number,
    );
    _nomeForm.controller.text = emprestimo?.nome ?? '';
    _totalForm.controller.text = emprestimo?.totalParcelas?.toString() ?? '';
    _pagasForm.controller.text = (emprestimo?.parcelasPagas ?? 0).toString();
  }

  int? _inteiro(String? valor) => int.tryParse((valor ?? '').trim());

  String? _validarParcelas() {
    final total = _inteiro(_totalForm.controller.text);
    if (total == null || total < 1) return 'Informe o total de parcelas';
    final pagas = _inteiro(_pagasForm.controller.text);
    if (pagas == null || pagas < 0) return 'Informe as parcelas pagas';
    if (pagas > total) return 'Não pode passar do total de parcelas';
    return null;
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
    final emprestimo = EmprestimoModel(
      id: widget.emprestimo?.id,
      idConta: widget.idConta,
      nome: _nomeForm.value.trim(),
      valorParcela: parseValor(_parcelaController.text) ?? 0,
      totalParcelas: _inteiro(_totalForm.controller.text),
      parcelasPagas: _inteiro(_pagasForm.controller.text),
      diaVencimento: _diaVencimento,
    );
    await _executar(
      () => _isEdit
          ? atualizarEmprestimo(emprestimo)
          : criarEmprestimo(emprestimo),
      _isEdit ? 'Empréstimo atualizado' : 'Empréstimo cadastrado',
    );
  }

  Future<void> _remover() async {
    final id = widget.emprestimo?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Remover empréstimo',
      message: 'Este empréstimo será removido. Deseja continuar?',
      confirmLabel: 'Remover',
      destructive: true,
    );
    if (ok != true) return;
    await _executar(() => removerEmprestimo(id), 'Empréstimo removido');
  }

  List<EtapaFluxo> _etapas() {
    final total = _totalForm.controller.text.trim();
    final pagas = _pagasForm.controller.text.trim();

    return [
      EtapaFluxo(
        chave: _Etapa.valor,
        titulo: 'Qual é o valor da parcela?',
        explicacao: 'Digite o valor ou use os botões para somar.',
        conteudo: () => ValorEtapa(
          controller: _parcelaController,
          onChanged: () => setState(() {}),
        ),
        revisao: {
          'Valor da parcela': formataMoeda(parseValor(_parcelaController.text)),
        },
        validar: () => validateValor(_parcelaController.text),
      ),
      EtapaFluxo(
        chave: _Etapa.nome,
        titulo: 'Como quer chamar o empréstimo?',
        explicacao: 'Esse nome aparece na tela do banco.',
        conteudo: () => _nomeForm.formulario,
        revisao: {'Nome': _nomeForm.value.trim()},
        validar: () => validateObrigatorio(_nomeForm.value, campo: 'Nome'),
      ),
      EtapaFluxo(
        chave: _Etapa.parcelas,
        titulo: 'Quantas parcelas são?',
        explicacao: 'Informe o total e quantas você já pagou.',
        conteudo: () => Column(
          children: [
            _totalForm.formulario,
            appSizedBox(height: 10),
            _pagasForm.formulario,
          ],
        ),
        revisao: {'Parcelas pagas': '$pagas de $total'},
        validar: _validarParcelas,
      ),
      EtapaFluxo(
        chave: _Etapa.dia,
        titulo: 'Em que dia a parcela vence?',
        explicacao: 'A parcela aparece nesse dia de cada mês.',
        conteudo: () => cadastroCampoInteiro(
          valor: _diaVencimento,
          min: 1,
          max: 31,
          onChanged: (v) => setState(() => _diaVencimento = v),
          rotulo: (v) => 'Dia $v',
        ),
        revisao: {'Vencimento': 'Dia $_diaVencimento'},
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return FluxoEtapas(
      titulo: _isEdit ? 'Editar empréstimo' : 'Novo empréstimo',
      etapas: _etapas,
      edicao: _isEdit,
      tituloRevisao: _isEdit ? 'Dados do empréstimo' : 'Está tudo certo?',
      tituloSalvar: _isEdit ? AppStrings.salvar : 'Cadastrar',
      onSalvar: _salvar,
      salvando: _carregando,
      tituloExcluir: 'Remover',
      onExcluir: _isEdit ? _remover : null,
    );
  }

  @override
  void dispose() {
    _parcelaController.dispose();
    super.dispose();
  }
}
