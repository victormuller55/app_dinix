import 'package:app_dinix/app_config/apple_intelligence_bridge.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/categoria_icone.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/models/receita_model.dart';
import 'package:app_dinix/pages/receitas/cadastro_receita/cadastro_receita_bloc.dart';
import 'package:app_dinix/pages/receitas/cadastro_receita/cadastro_receita_event.dart';
import 'package:app_dinix/pages/receitas/cadastro_receita/cadastro_receita_service.dart';
import 'package:app_dinix/pages/receitas/cadastro_receita/cadastro_receita_state.dart';
import 'package:app_dinix/widgets/app_cadastro_style.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_error_state.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_opcoes.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa { valor, origem, conta, data, repete, detalhes }

class CadastroReceitaPage extends StatefulWidget {
  final ReceitaModel? receita;

  const CadastroReceitaPage({super.key, this.receita});

  @override
  State<CadastroReceitaPage> createState() => _CadastroReceitaPageState();
}

class _CadastroReceitaPageState extends State<CadastroReceitaPage> {
  final CadastroReceitaBloc bloc = CadastroReceitaBloc();
  final GlobalKey<FluxoEtapasState> _fluxo = GlobalKey();
  final TextEditingController _valorController = TextEditingController();

  late final AppFormField _descricaoForm;
  late final AppFormField _obsForm;
  late final bool _isEdit;

  CadastroReceitaLookups? _lookups;
  String? _idCategoria;
  String? _idConta;
  late DateTime _dataRecebimento;
  bool _recorrente = false;

  /// Resposta do switch de um ganho de hoje. Desligado, agenda para o mesmo
  /// dia do mês seguinte.
  bool _adicionarAgora = true;

  /// Falso até o usuário responder, para a etapa não vir com "Não" marcado.
  bool _respondeuRepete = false;

  bool get _temValor => (parseValor(_valorController.text) ?? 0) > 0;
  bool get _temOrigem => _idCategoria != null && _idCategoria!.isNotEmpty;
  bool get _temConta => _idConta != null && _idConta!.isNotEmpty;
  bool get _temDetalhes =>
      _descricaoForm.value.trim().isNotEmpty ||
      _obsForm.value.trim().isNotEmpty;

  DateTime get _hoje {
    final agora = DateTime.now();
    return DateTime(agora.year, agora.month, agora.day);
  }

  /// Na edição, o ganho já entrou no saldo: não há o que perguntar.
  bool get _perguntaSaldo => !_isEdit && _dataRecebimento == _hoje;
  bool get _creditarAgora => !_perguntaSaldo || _adicionarAgora;
  String get _dataEntradaAgendada =>
      isoParaBr(dateTimeParaIso(entradaNoProximoMes(_hoje)));

  @override
  void initState() {
    super.initState();
    _isEdit = widget.receita?.id != null && widget.receita!.id!.isNotEmpty;
    _respondeuRepete = _isEdit;
    _idCategoria = widget.receita?.idCategoria;
    _idConta = widget.receita?.idConta;
    _recorrente = widget.receita?.recorrente ?? false;
    _dataRecebimento = _parseDataInicial(widget.receita?.dataRecebimento);
    _criarCampos();
    _preencher();
    bloc.add(CadastroReceitaLoadEvent());
    final id = widget.receita?.id;
    if (id != null && id.isNotEmpty) {
      setAppleIntelligenceOnScreenEntity(
        type: AppleIntelligenceEntityType.receita,
        id: id,
        title: widget.receita?.descricao,
      );
    }
  }

  DateTime _parseDataInicial(String? iso) {
    final parsed = iso != null && iso.length >= 10
        ? DateTime.tryParse(iso.substring(0, 10))
        : null;
    if (parsed != null) return DateTime(parsed.year, parsed.month, parsed.day);
    return _hoje;
  }

  void _criarCampos() {
    void atualizar(String _) => setState(() {});
    _descricaoForm = criarCampoDinix(
      context: context,
      hint: 'Descrição (opcional)',
      icon: Phosphor.fileText,
      onChange: atualizar,
    );
    _obsForm = criarCampoDinix(
      context: context,
      hint: 'Observações (opcional)',
      icon: Phosphor.note,
      maxLines: 3,
      onChange: atualizar,
    );
  }

  void _preencher() {
    final receita = widget.receita;
    if (receita?.valor != null) {
      _valorController.text = formataMoedaCampo(receita!.valor);
    }
    if (receita == null) return;
    _descricaoForm.controller.text = receita.descricao ?? '';
    _obsForm.controller.text = receita.observacoes ?? '';
  }

  void _avancarAposEscolha() => _fluxo.currentState?.avancarAposEscolha();

  void _definirData(DateTime data) {
    setState(() => _dataRecebimento = data);
    // Com o switch na tela, quem segue é o botão: ele precisa ser visto.
    if (!_perguntaSaldo) _avancarAposEscolha();
  }

  void _salvarCadastro() {
    final origem = _lookups?.origens
        .where((c) => c.id == _idCategoria)
        .firstOrNull;
    final descricao = _descricaoForm.value.trim().isNotEmpty
        ? _descricaoForm.value.trim()
        : (origem?.nome ?? 'Ganho');

    final valor = parseValor(
      _valorController.text,
    )!.clamp(kCadastroValorMinimo, kCadastroValorMaximo).toDouble();

    bloc.add(
      CadastroReceitaSaveEvent(
        receita: ReceitaModel(
          id: widget.receita?.id,
          descricao: descricao,
          valor: valor,
          idCategoria: _idCategoria,
          idConta: _idConta,
          dataRecebimento: dateTimeParaIso(_dataRecebimento),
          recorrente: _recorrente,
          observacoes: _obsForm.value.trim().isEmpty
              ? null
              : _obsForm.value.trim(),
        ),
        creditarAgora: _isEdit || _creditarAgora,
      ),
    );
  }

  Future<void> _confirmarExclusao() async {
    final id = widget.receita?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Excluir ganho',
      message:
          'O ganho será removido e o saldo da conta será ajustado. Deseja continuar?',
      confirmLabel: 'Excluir',
      destructive: true,
    );
    if (ok == true) bloc.add(CadastroReceitaDeleteEvent(id: id));
  }

  void _onState(CadastroReceitaState state) {
    if (state is CadastroReceitaReadyState) {
      final contas = state.lookups.contas;
      setState(() {
        _lookups = state.lookups;
        // Com uma conta só, ela já vem marcada.
        if (!_isEdit && !_temConta && contas.length == 1) {
          _idConta = contas.single.id;
        }
      });
    }
    if (state is CadastroReceitaSuccessState) {
      showToastSuccess(
        message: _isEdit
            ? 'Ganho atualizado'
            : state.creditarAgora
            ? 'Ganho cadastrado'
            : 'Ganho agendado para o próximo mês',
      );
      Navigator.of(context).pop(true);
    }
    if (state is CadastroReceitaDeletedState) {
      showToastSuccess(message: 'Ganho excluído');
      Navigator.of(context).pop(true);
    }
    // Sem as opções, o erro já ocupa a tela com o botão de tentar de novo.
    if (state is CadastroReceitaErrorState && _lookups != null) {
      showAppErrorSnackbar(state.errorModel);
    }
  }

  Widget _conteudoOrigem() {
    final origens = _lookups?.origens ?? [];
    if (origens.isEmpty) {
      return appText(
        'Nenhuma origem de ganho disponível.',
        color: DinixColors.textMuted,
      );
    }
    return ListaOpcoes(
      opcoes: [
        for (final origem in origens)
          OpcaoEtapa(
            titulo: origem.nome ?? '',
            leading: Icon(
              iconeDaCategoria(origem),
              size: 24,
              color: DinixColors.primary,
            ),
            selecionada: origem.id == _idCategoria,
            onTap: () {
              setState(() => _idCategoria = origem.id);
              _avancarAposEscolha();
            },
          ),
      ],
    );
  }

  Widget _conteudoData() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        opcoesData(data: _dataRecebimento, onEscolher: _definirData),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          alignment: Alignment.topCenter,
          child: _perguntaSaldo
              ? cadastroSwitch(
                  titulo: 'Adicionar o valor na conta agora?',
                  subtitulo: _adicionarAgora
                      ? 'O valor entra no saldo imediatamente.'
                      : 'O valor entra no saldo em $_dataEntradaAgendada.',
                  value: _adicionarAgora,
                  onChanged: (v) => setState(() => _adicionarAgora = v),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _conteudoRepete() {
    void escolher(bool repete) {
      setState(() {
        _recorrente = repete;
        _respondeuRepete = true;
      });
      _avancarAposEscolha();
    }

    return ListaOpcoes(
      opcoes: [
        OpcaoEtapa(
          titulo: 'Sim, todo mês',
          subtitulo: _creditarAgora
              ? 'Aparece na previsão mensal'
              : 'Mantém nos meses seguintes após o primeiro',
          selecionada: _respondeuRepete && _recorrente,
          onTap: () => escolher(true),
        ),
        OpcaoEtapa(
          titulo: 'Não, só dessa vez',
          subtitulo: 'Fica registrado apenas nesta data',
          selecionada: _respondeuRepete && !_recorrente,
          onTap: () => escolher(false),
        ),
      ],
    );
  }

  List<EtapaFluxo> _etapas() {
    final origem = _lookups?.origens
        .where((c) => c.id == _idCategoria)
        .firstOrNull;
    final conta = _lookups?.contas.where((c) => c.id == _idConta).firstOrNull;
    final descricao = _descricaoForm.value.trim();
    final observacoes = _obsForm.value.trim();

    return [
      EtapaFluxo(
        chave: _Etapa.valor,
        titulo: 'Quanto você recebeu?',
        explicacao:
            'Digite o valor ou use os botões para somar. Se recebeu em partes, '
            'cadastre cada uma separada.',
        conteudo: () => ValorEtapa(
          controller: _valorController,
          onChanged: () => setState(() {}),
        ),
        revisao: {'Valor': formataMoeda(parseValor(_valorController.text))},
        validar: () => _temValor ? null : 'Informe quanto você recebeu.',
      ),
      EtapaFluxo(
        chave: _Etapa.origem,
        titulo: 'De onde veio esse dinheiro?',
        explicacao:
            'A origem separa seus ganhos nos relatórios, como salário, vendas '
            'ou freelance.',
        conteudo: _conteudoOrigem,
        revisao: {'Origem': origem?.nome ?? 'Não informada'},
        validar: () => _temOrigem ? null : 'Escolha de onde veio o dinheiro.',
      ),
      EtapaFluxo(
        chave: _Etapa.conta,
        titulo: 'Em qual conta entrou?',
        explicacao: 'O saldo dessa conta aumenta com o valor do ganho.',
        conteudo: () => opcoesConta(
          contas: _lookups?.contas ?? [],
          idSelecionado: _idConta,
          onEscolher: (id) {
            setState(() => _idConta = id);
            _avancarAposEscolha();
          },
        ),
        revisao: {'Conta': conta?.nome ?? 'Não informada'},
        validar: () => _temConta ? null : 'Escolha a conta de destino.',
      ),
      EtapaFluxo(
        chave: _Etapa.data,
        titulo: 'Quando você recebeu?',
        explicacao:
            'Essa data define em qual mês o ganho aparece nos seus relatórios.',
        conteudo: _conteudoData,
        revisao: {
          'Data': isoParaBr(dateTimeParaIso(_dataRecebimento)),
          if (!_isEdit)
            'Entrada no saldo': _creditarAgora ? 'Agora' : _dataEntradaAgendada,
        },
      ),
      EtapaFluxo(
        chave: _Etapa.repete,
        titulo: 'Esse ganho se repete todo mês?',
        explicacao: 'Como um salário ou um aluguel que você recebe.',
        conteudo: _conteudoRepete,
        revisao: {'Repete todo mês': _recorrente ? 'Sim' : 'Não'},
        validar: () => _respondeuRepete ? null : 'Escolha uma das opções.',
      ),
      EtapaFluxo(
        chave: _Etapa.detalhes,
        titulo: 'Quer anotar algo?',
        explicacao:
            'Esta etapa é opcional. Sem descrição, o ganho usa o nome da origem.',
        conteudo: () => Column(
          children: [
            _descricaoForm.formulario,
            appSizedBox(height: 10),
            _obsForm.formulario,
          ],
        ),
        revisao: {
          'Anotações': descricao.isNotEmpty
              ? descricao
              : observacoes.isNotEmpty
              ? observacoes
              : 'Nenhuma',
        },
        pulavel: !_temDetalhes,
      ),
    ];
  }

  String get _tituloSalvar {
    if (_isEdit) return AppStrings.salvar;
    return _creditarAgora ? 'Cadastrar ganho' : 'Agendar ganho';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CadastroReceitaBloc, CadastroReceitaState>(
      bloc: bloc,
      listener: (_, state) => _onState(state),
      builder: (context, state) {
        final lookups = state is CadastroReceitaReadyState
            ? state.lookups
            : _lookups;
        return FluxoEtapas(
          key: _fluxo,
          titulo: _isEdit ? 'Editar ganho' : 'Novo ganho',
          etapas: _etapas,
          edicao: _isEdit,
          tituloRevisao: _isEdit ? 'Dados do ganho' : 'Está tudo certo?',
          tituloSalvar: _tituloSalvar,
          onSalvar: _salvarCadastro,
          carregando: lookups == null,
          // O fluxo fica na tela durante o envio: um erro não perde nada.
          salvando:
              state is CadastroReceitaLoadingState ||
              state is CadastroReceitaSuccessState ||
              state is CadastroReceitaDeletedState,
          erro: state is CadastroReceitaErrorState && lookups == null
              ? appErrorState(
                  errorModel: state.errorModel,
                  subtitle:
                      state.errorModel.mensagem ??
                      'Não foi possível carregar as opções.',
                  onRetry: () => bloc.add(CadastroReceitaLoadEvent()),
                )
              : null,
          tituloExcluir: 'Excluir ganho',
          onExcluir: _isEdit ? _confirmarExclusao : null,
        );
      },
    );
  }

  @override
  void dispose() {
    clearAppleIntelligenceOnScreenEntity();
    _valorController.dispose();
    bloc.close();
    super.dispose();
  }
}
