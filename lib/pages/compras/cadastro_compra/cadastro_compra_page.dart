import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/app_config/apple_intelligence_bridge.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/categoria_icone.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/compra_model.dart';
import 'package:app_dinix/models/local_model.dart';
import 'package:app_dinix/pages/compras/cadastro_compra/cadastro_compra_bloc.dart';
import 'package:app_dinix/pages/compras/cadastro_compra/cadastro_compra_event.dart';
import 'package:app_dinix/pages/compras/cadastro_compra/cadastro_compra_state.dart';
import 'package:app_dinix/pages/locais/cadastro_local/cadastro_local_page.dart';
import 'package:app_dinix/widgets/app_cadastro_style.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_error_state.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/grade_categorias.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_opcoes.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa {
  valor,
  descricao,
  data,
  pagamento,
  destino,
  parcelas,
  // O estabelecimento vem antes: se ele já tem categoria, ela é usada e a
  // etapa de categoria nem aparece.
  local,
  categoria,
  observacoes,
}

class CadastroCompraPage extends StatefulWidget {
  final CompraModel? compra;

  const CadastroCompraPage({super.key, this.compra});

  @override
  State<CadastroCompraPage> createState() => _CadastroCompraPageState();
}

class _CadastroCompraPageState extends State<CadastroCompraPage> {
  final CadastroCompraBloc bloc = CadastroCompraBloc();
  final GlobalKey<FluxoEtapasState> _fluxo = GlobalKey();
  final TextEditingController _valorController = TextEditingController();

  late final AppFormField _descricaoForm;
  late final AppFormField _obsForm;
  late final bool _isEdit;

  CadastroCompraLookups? _lookups;
  late DateTime _dataCompra;
  String? _idCategoria;
  String? _idLocal;
  String _formaPagamento = FormaPagamento.pix;
  String? _idConta;
  String? _idCartao;
  int _parcelas = 1;

  bool get _credito => FormaPagamento.usaCartao(_formaPagamento);

  @override
  void initState() {
    super.initState();
    _isEdit = widget.compra?.id != null && widget.compra!.id!.isNotEmpty;
    _idCategoria = widget.compra?.idCategoria;
    _idLocal = widget.compra?.idLocal;
    _formaPagamento = widget.compra?.formaPagamento ?? FormaPagamento.pix;
    _idConta = widget.compra?.idConta;
    _idCartao = widget.compra?.idCartaoCredito;
    _parcelas = widget.compra?.qtdParcelas ?? 1;
    _dataCompra = _parseDataInicial(widget.compra?.dataCompra);
    _criarCampos();
    _preencher();
    bloc.add(CadastroCompraLoadEvent());
    final id = widget.compra?.id;
    if (id != null && id.isNotEmpty) {
      setAppleIntelligenceOnScreenEntity(
        type: AppleIntelligenceEntityType.compra,
        id: id,
        title: widget.compra?.descricao,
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
    void atualizar(String _) => setState(() {});
    _descricaoForm = criarCampoDinix(
      context: context,
      hint: 'O que foi comprado',
      icon: Phosphor.shoppingBag,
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
    final compra = widget.compra;
    if (compra?.valorTotal != null) {
      _valorController.text = formataMoedaCampo(compra!.valorTotal);
    }
    if (compra == null) return;
    _descricaoForm.controller.text = compra.descricao ?? '';
    _obsForm.controller.text = compra.observacoes ?? '';
  }

  void _avancarAposEscolha() => _fluxo.currentState?.avancarAposEscolha();

  void _selecionarPagamento(String forma) {
    setState(() {
      _formaPagamento = forma;
      if (FormaPagamento.usaCartao(forma)) {
        _idConta = null;
      } else {
        _idCartao = null;
        _parcelas = 1;
      }
    });
    _avancarAposEscolha();
  }

  /// Estabelecimentos cadastrados aqui mesmo, durante a compra.
  final List<LocalModel> _locaisNovos = [];

  List<LocalModel> get _locais => [
    ..._locaisNovos,
    ...?_lookups?.locais.where((l) => _locaisNovos.every((n) => n.id != l.id)),
  ];

  LocalModel? get _localEscolhido =>
      _locais.where((l) => l.id == _idLocal).firstOrNull;

  /// Categoria do estabelecimento escolhido, quando ele tem uma.
  String? get _categoriaDoLocal {
    final id = _localEscolhido?.idCategoria;
    return id == null || id.isEmpty ? null : id;
  }

  /// A do estabelecimento vale mais que a escolhida na mão.
  String? get _categoriaFinal => _categoriaDoLocal ?? _idCategoria;

  void _escolherLocal(LocalModel local) {
    // A etapa é opcional: tocar de novo no escolhido desfaz a escolha.
    if (local.id == _idLocal) {
      setState(() => _idLocal = null);
      return;
    }
    setState(() => _idLocal = local.id);
    _avancarAposEscolha();
  }

  Future<void> _cadastrarLocal() async {
    LocalModel? novo;
    await Navigator.of(context).push<bool>(
      CupertinoPageRoute(
        builder: (_) => CadastroLocalPage(onSalvo: (local) => novo = local),
      ),
    );
    final local = novo;
    if (!mounted || local == null || local.id == null) return;
    setState(() => _locaisNovos.insert(0, local));
    _escolherLocal(local);
  }

  Widget _conteudoLocal() {
    final locais = _locais;
    return ListaOpcoes(
      opcoes: [
        OpcaoEtapa(
          titulo: 'Cadastrar estabelecimento',
          subtitulo: 'Não achou? Cadastre sem sair da compra.',
          leading: Icon(Phosphor.plus, size: 24, color: DinixColors.primary),
          onTap: _cadastrarLocal,
        ),
        for (final local in locais)
          OpcaoEtapa(
            titulo: local.nome ?? '',
            subtitulo: (local.nomeCategoria?.isNotEmpty ?? false)
                ? local.nomeCategoria
                : null,
            leading: Icon(
              (local.nomeCategoria?.isNotEmpty ?? false)
                  ? iconeCategoria(nome: local.nomeCategoria)
                  : Phosphor.storefront,
              size: 24,
              color: DinixColors.primary,
            ),
            selecionada: local.id == _idLocal,
            onTap: () => _escolherLocal(local),
          ),
      ],
    );
  }

  void _salvarCadastro() {
    final valor = (parseValor(_valorController.text) ?? kCadastroValorMinimo)
        .clamp(kCadastroValorMinimo, kCadastroValorMaximo)
        .toDouble();

    bloc.add(
      CadastroCompraSaveEvent(
        compra: CompraModel(
          id: widget.compra?.id,
          descricao: _descricaoForm.value.trim(),
          dataCompra: dateTimeParaIso(_dataCompra),
          horaCompra: widget.compra?.horaCompra ?? horaAtual(),
          valorTotal: valor,
          idCategoria: _categoriaFinal,
          idLocal: _idLocal,
          formaPagamento: _formaPagamento,
          idConta: _credito ? null : _idConta,
          idCartaoCredito: _credito ? _idCartao : null,
          observacoes: _obsForm.value.trim().isEmpty
              ? null
              : _obsForm.value.trim(),
          qtdParcelas: _credito ? _parcelas : 1,
          dataPrimeiraParcela: _credito && _parcelas > 1
              ? dateTimeParaIso(_dataCompra)
              : null,
        ),
      ),
    );
  }

  Future<void> _confirmarExclusao() async {
    final id = widget.compra?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Estornar compra',
      message: 'A compra será removida. Deseja continuar?',
      confirmLabel: 'Remover',
      destructive: true,
    );
    if (ok == true) bloc.add(CadastroCompraDeleteEvent(id: id));
  }

  void _onState(CadastroCompraState state) {
    if (state is CadastroCompraReadyState) {
      setState(() => _lookups = state.lookups);
    }
    if (state is CadastroCompraSuccessState) {
      showToastSuccess(
        message: _isEdit ? 'Compra atualizada' : 'Compra lançada',
      );
      Navigator.of(context).pop(true);
    }
    if (state is CadastroCompraDeletedState) {
      showToastSuccess(message: 'Compra removida');
      Navigator.of(context).pop(true);
    }
    // Sem as opções, o erro já ocupa a tela com o botão de tentar de novo.
    if (state is CadastroCompraErrorState && _lookups != null) {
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
        .where((c) => c.id == _categoriaFinal)
        .firstOrNull;
    final local = _localEscolhido;
    final categoriaDoLocal = _categoriaDoLocal != null;
    final conta = _lookups?.contas.where((c) => c.id == _idConta).firstOrNull;
    final cartao = _lookups?.cartoes
        .where((c) => c.id == _idCartao)
        .firstOrNull;
    final observacoes = _obsForm.value.trim();

    return [
      // Valor e pagamento não mudam depois de lançados: quem edita não os vê.
      if (!_isEdit)
        EtapaFluxo(
          chave: _Etapa.valor,
          titulo: 'Quanto custou?',
          explicacao: 'Digite o valor total, mesmo se foi parcelado.',
          conteudo: () => ValorEtapa(
            controller: _valorController,
            onChanged: () => setState(() {}),
          ),
          revisao: {'Valor': formataMoeda(parseValor(_valorController.text))},
          validar: () => validateValor(_valorController.text),
        ),
      EtapaFluxo(
        chave: _Etapa.descricao,
        titulo: 'O que foi comprado?',
        explicacao: 'Uma descrição curta para achar a compra depois.',
        conteudo: () => _descricaoForm.formulario,
        revisao: {'Descrição': _descricaoForm.value.trim()},
        validar: () =>
            validateObrigatorio(_descricaoForm.value, campo: 'Descrição'),
      ),
      EtapaFluxo(
        chave: _Etapa.data,
        titulo: 'Quando foi a compra?',
        explicacao: 'Essa data define em qual mês ela aparece nos relatórios.',
        conteudo: () => opcoesData(
          data: _dataCompra,
          onEscolher: (d) {
            setState(() => _dataCompra = d);
            _avancarAposEscolha();
          },
        ),
        revisao: {'Data': isoParaBr(dateTimeParaIso(_dataCompra))},
      ),
      if (!_isEdit) ...[
        EtapaFluxo(
          chave: _Etapa.pagamento,
          titulo: 'Como você pagou?',
          explicacao: 'Define de onde o dinheiro saiu.',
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
          titulo: _credito ? 'Em qual cartão?' : 'De qual conta saiu?',
          explicacao: _credito
              ? 'A compra entra na fatura desse cartão.'
              : 'O saldo dessa conta diminui com o valor da compra.',
          conteudo: _conteudoDestino,
          revisao: _credito
              ? {'Cartão': cartao?.nome ?? 'Não informado'}
              : {'Conta': conta?.nome ?? 'Não informada'},
          validar: _validarDestino,
        ),
        if (_credito)
          EtapaFluxo(
            chave: _Etapa.parcelas,
            titulo: 'Em quantas vezes?',
            explicacao: 'Use 1x para uma compra à vista no cartão.',
            conteudo: () => cadastroCampoInteiro(
              valor: _parcelas,
              min: 1,
              max: 48,
              onChanged: (v) => setState(() => _parcelas = v),
              rotulo: (v) => '${v}x',
            ),
            revisao: {'Parcelas': '${_parcelas}x'},
          ),
      ],
      EtapaFluxo(
        chave: _Etapa.local,
        titulo: 'Onde foi?',
        explicacao:
            'Opcional. Se o estabelecimento tiver categoria, ela já é usada.',
        conteudo: _conteudoLocal,
        revisao: {
          'Estabelecimento': local?.nome ?? 'Não informado',
          // Sem a etapa de categoria, a revisão mostra qual veio do local.
          if (categoriaDoLocal)
            'Categoria': '${categoria?.nome ?? ''} (do estabelecimento)',
        },
        pulavel: _idLocal == null,
      ),
      if (!categoriaDoLocal)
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
        chave: _Etapa.observacoes,
        titulo: 'Quer anotar algo?',
        explicacao: 'Esta etapa é opcional.',
        conteudo: () => _obsForm.formulario,
        revisao: {
          'Observações': observacoes.isNotEmpty ? observacoes : 'Nenhuma',
        },
        pulavel: observacoes.isEmpty,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CadastroCompraBloc, CadastroCompraState>(
      bloc: bloc,
      listener: (_, state) => _onState(state),
      builder: (context, state) {
        final lookups = state is CadastroCompraReadyState
            ? state.lookups
            : _lookups;
        return FluxoEtapas(
          key: _fluxo,
          titulo: _isEdit ? 'Editar compra' : 'Nova compra',
          etapas: _etapas,
          edicao: _isEdit,
          tituloRevisao: _isEdit ? 'Dados da compra' : 'Está tudo certo?',
          tituloSalvar: _isEdit ? AppStrings.salvar : 'Lançar compra',
          onSalvar: _salvarCadastro,
          carregando: lookups == null,
          salvando:
              state is CadastroCompraLoadingState ||
              state is CadastroCompraSuccessState ||
              state is CadastroCompraDeletedState,
          erro: state is CadastroCompraErrorState && lookups == null
              ? appErrorState(
                  errorModel: state.errorModel,
                  subtitle:
                      state.errorModel.mensagem ??
                      'Não foi possível carregar as opções.',
                  onRetry: () => bloc.add(CadastroCompraLoadEvent()),
                )
              : null,
          tituloExcluir: 'Estornar',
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
