import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/app_config/apple_intelligence_bridge.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/assinatura_model.dart';
import 'package:app_dinix/pages/assinaturas/cadastro_assinatura/cadastro_assinatura_bloc.dart';
import 'package:app_dinix/pages/assinaturas/cadastro_assinatura/cadastro_assinatura_event.dart';
import 'package:app_dinix/pages/assinaturas/cadastro_assinatura/cadastro_assinatura_state.dart';
import 'package:app_dinix/widgets/app_cadastro_style.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_error_state.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/grade_categorias.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_opcoes.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa {
  valor,
  nome,
  categoria,
  pagamento,
  destino,
  recorrencia,
  dia,
  inicio,
}

class CadastroAssinaturaPage extends StatefulWidget {
  final AssinaturaModel? assinatura;

  const CadastroAssinaturaPage({super.key, this.assinatura});

  @override
  State<CadastroAssinaturaPage> createState() => _CadastroAssinaturaPageState();
}

class _CadastroAssinaturaPageState extends State<CadastroAssinaturaPage> {
  final CadastroAssinaturaBloc bloc = CadastroAssinaturaBloc();
  final GlobalKey<FluxoEtapasState> _fluxo = GlobalKey();
  final TextEditingController _valorController = TextEditingController();

  late final AppFormField _nomeForm;
  late final bool _isEdit;

  CadastroAssinaturaLookups? _lookups;
  String? _idCategoria;
  String _formaPagamento = FormaPagamento.cartaoCredito;
  String? _idConta;
  String? _idCartao;
  String _recorrencia = Recorrencia.mensal;
  late DateTime _dataInicio;
  int _diaCobranca = 1;
  bool _pagamentoHoje = false;

  bool get _credito => FormaPagamento.usaCartao(_formaPagamento);

  @override
  void initState() {
    super.initState();
    _isEdit =
        widget.assinatura?.id != null && widget.assinatura!.id!.isNotEmpty;
    _idCategoria = widget.assinatura?.idCategoria;
    _formaPagamento =
        widget.assinatura?.formaPagamento ?? FormaPagamento.cartaoCredito;
    _idConta = widget.assinatura?.idConta;
    _idCartao = widget.assinatura?.idCartaoCredito;
    _recorrencia = widget.assinatura?.recorrencia ?? Recorrencia.mensal;
    _diaCobranca = widget.assinatura?.diaCobranca ?? DateTime.now().day;
    if (_diaCobranca < 1) _diaCobranca = 1;
    if (_diaCobranca > 31) _diaCobranca = 31;
    _dataInicio = _parseDataInicial(widget.assinatura?.dataInicio);
    _criarCampos();
    _preencher();
    bloc.add(CadastroAssinaturaLoadEvent());
    final id = widget.assinatura?.id;
    if (id != null && id.isNotEmpty) {
      setAppleIntelligenceOnScreenEntity(
        type: AppleIntelligenceEntityType.assinatura,
        id: id,
        title: widget.assinatura?.nome,
      );
    }
  }

  DateTime _parseDataInicial(String? iso) {
    final parsed = iso != null && iso.length >= 10
        ? DateTime.tryParse(iso.substring(0, 10))
        : null;
    if (parsed != null) return DateTime(parsed.year, parsed.month, parsed.day);
    final agora = DateTime.now();
    return DateTime(agora.year, agora.month, agora.day);
  }

  void _criarCampos() {
    _nomeForm = criarCampoDinix(
      context: context,
      hint: 'Nome da assinatura',
      icon: PhosphorFill.stack,
    );
  }

  void _preencher() {
    final item = widget.assinatura;
    if (item?.valor != null) {
      _valorController.text = formataMoedaCampo(item!.valor);
    }
    if (item == null) return;
    _nomeForm.controller.text = item.nome ?? '';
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

  void _salvarCadastro() {
    final valor = parseValor(
      _valorController.text,
    )!.clamp(kCadastroValorMinimo, kCadastroValorMaximo).toDouble();

    bloc.add(
      CadastroAssinaturaSaveEvent(
        assinatura: AssinaturaModel(
          id: widget.assinatura?.id,
          nome: _nomeForm.value.trim(),
          valor: valor,
          idCategoria: _idCategoria,
          formaPagamento: _formaPagamento,
          idConta: _credito ? null : _idConta,
          idCartaoCredito: _credito ? _idCartao : null,
          diaCobranca: _diaCobranca,
          dataInicio: dateTimeParaIso(_dataInicio),
          recorrencia: _recorrencia,
          pagamentoHoje: !_isEdit && _pagamentoHoje,
        ),
      ),
    );
  }

  Future<void> _confirmarExclusao() async {
    final id = widget.assinatura?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Cancelar assinatura',
      message: 'A assinatura será cancelada. Deseja continuar?',
      confirmLabel: 'Cancelar assinatura',
      destructive: true,
    );
    if (ok == true) bloc.add(CadastroAssinaturaDeleteEvent(id: id));
  }

  void _onState(CadastroAssinaturaState state) {
    if (state is CadastroAssinaturaReadyState) {
      setState(() => _lookups = state.lookups);
    }
    if (state is CadastroAssinaturaSuccessState) {
      showToastSuccess(
        message: _isEdit ? 'Assinatura atualizada' : 'Assinatura cadastrada',
      );
      Navigator.of(context).pop(true);
    }
    if (state is CadastroAssinaturaDeletedState) {
      showToastSuccess(message: 'Assinatura cancelada');
      Navigator.of(context).pop(true);
    }
    // Sem as opções, o erro já ocupa a tela com o botão de tentar de novo.
    if (state is CadastroAssinaturaErrorState && _lookups != null) {
      showAppErrorSnackbar(state.errorModel);
    }
  }

  Widget _conteudoDestino() {
    void escolher(void Function() marcar) {
      setState(marcar);
      _avancarAposEscolha();
    }

    if (_credito) {
      return opcoesCartao(
        cartoes: _lookups?.cartoes ?? [],
        idSelecionado: _idCartao,
        onEscolher: (id) => escolher(() => _idCartao = id),
      );
    }
    return opcoesConta(
      contas: _lookups?.contas ?? [],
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
    final categoria = _lookups?.categorias
        .where((c) => c.id == _idCategoria)
        .firstOrNull;
    final conta = _lookups?.contas.where((c) => c.id == _idConta).firstOrNull;
    final cartao = _lookups?.cartoes
        .where((c) => c.id == _idCartao)
        .firstOrNull;

    return [
      EtapaFluxo(
        chave: _Etapa.valor,
        titulo: 'Quanto custa?',
        explicacao: 'Digite o valor de cada cobrança.',
        conteudo: () => ValorEtapa(
          controller: _valorController,
          onChanged: () => setState(() {}),
        ),
        revisao: {'Valor': formataMoeda(parseValor(_valorController.text))},
        validar: () => validateValor(_valorController.text),
      ),
      EtapaFluxo(
        chave: _Etapa.nome,
        titulo: 'Qual é a assinatura?',
        explicacao: 'Como um streaming, um app ou um clube.',
        conteudo: () => _nomeForm.formulario,
        revisao: {'Nome': _nomeForm.value.trim()},
        validar: () => validateObrigatorio(_nomeForm.value, campo: 'Nome'),
      ),
      EtapaFluxo(
        chave: _Etapa.categoria,
        titulo: 'Em qual categoria ela entra?',
        explicacao: 'A categoria separa seus gastos nos relatórios.',
        conteudo: () => GradeCategorias(
          categorias: _lookups?.categorias ?? [],
          idSelecionado: _idCategoria,
          onEscolher: (item) {
            setState(() => _idCategoria = item.id);
            _avancarAposEscolha();
          },
        ),
        revisao: {'Categoria': categoria?.nome ?? 'Não informada'},
        validar: () => _idCategoria == null || _idCategoria!.isEmpty
            ? 'Selecione uma categoria'
            : null,
      ),
      EtapaFluxo(
        chave: _Etapa.pagamento,
        titulo: 'Como ela é paga?',
        explicacao: 'Define de onde o dinheiro sai a cada cobrança.',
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
            ? 'A assinatura entra na fatura desse cartão.'
            : 'O saldo dessa conta diminui a cada cobrança.',
        conteudo: _conteudoDestino,
        revisao: _credito
            ? {'Cartão': cartao?.nome ?? 'Não informado'}
            : {'Conta': conta?.nome ?? 'Não informada'},
        validar: _validarDestino,
      ),
      EtapaFluxo(
        chave: _Etapa.recorrencia,
        titulo: 'De quanto em quanto tempo?',
        explicacao: 'A frequência em que a cobrança se repete.',
        conteudo: () => opcoesEtapa<String>(
          valores: Recorrencia.valores,
          selecionado: _recorrencia,
          rotulo: Recorrencia.rotulo,
          onEscolher: (item) {
            setState(() => _recorrencia = item);
            _avancarAposEscolha();
          },
        ),
        revisao: {'Recorrência': Recorrencia.rotulo(_recorrencia)},
      ),
      EtapaFluxo(
        chave: _Etapa.dia,
        titulo: 'Em que dia é cobrada?',
        explicacao: 'A cobrança aparece nesse dia.',
        conteudo: () => cadastroCampoInteiro(
          valor: _diaCobranca,
          min: 1,
          max: 31,
          onChanged: (v) => setState(() => _diaCobranca = v),
          rotulo: (v) => 'Dia $v',
        ),
        revisao: {'Dia da cobrança': 'Dia $_diaCobranca'},
      ),
      EtapaFluxo(
        chave: _Etapa.inicio,
        titulo: 'Quando ela começou?',
        explicacao: 'A primeira cobrança considera essa data.',
        conteudo: () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            opcoesData(
              data: _dataInicio,
              onEscolher: (d) => setState(() => _dataInicio = d),
            ),
            if (!_isEdit)
              cadastroSwitch(
                titulo: 'Pagamento foi hoje',
                subtitulo:
                    'Já registra o pagamento agora. Se desmarcado, a cobrança aparece pendente no dia da cobrança em Compras.',
                value: _pagamentoHoje,
                onChanged: (v) => setState(() {
                  _pagamentoHoje = v;
                  if (v) {
                    final agora = DateTime.now();
                    _dataInicio = DateTime(agora.year, agora.month, agora.day);
                  }
                }),
              ),
          ],
        ),
        revisao: {
          'Início': isoParaBr(dateTimeParaIso(_dataInicio)),
          if (!_isEdit) 'Pagamento foi hoje': _pagamentoHoje ? 'Sim' : 'Não',
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CadastroAssinaturaBloc, CadastroAssinaturaState>(
      bloc: bloc,
      listener: (_, state) => _onState(state),
      builder: (context, state) {
        final lookups = state is CadastroAssinaturaReadyState
            ? state.lookups
            : _lookups;
        return FluxoEtapas(
          key: _fluxo,
          titulo: _isEdit ? 'Editar assinatura' : 'Nova assinatura',
          etapas: _etapas,
          edicao: _isEdit,
          tituloRevisao: _isEdit ? 'Dados da assinatura' : 'Está tudo certo?',
          tituloSalvar: _isEdit ? AppStrings.salvar : 'Cadastrar',
          onSalvar: _salvarCadastro,
          carregando: lookups == null,
          salvando:
              state is CadastroAssinaturaLoadingState ||
              state is CadastroAssinaturaSuccessState ||
              state is CadastroAssinaturaDeletedState,
          erro: state is CadastroAssinaturaErrorState && lookups == null
              ? appErrorState(
                  errorModel: state.errorModel,
                  subtitle:
                      state.errorModel.mensagem ??
                      'Não foi possível carregar as opções.',
                  onRetry: () => bloc.add(CadastroAssinaturaLoadEvent()),
                )
              : null,
          tituloExcluir: 'Cancelar assinatura',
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
