import 'package:app_dinix/app_config/bancos_catalogo.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cadastro_cartao/cadastro_cartao_bloc.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cadastro_cartao/cadastro_cartao_event.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cadastro_cartao/cadastro_cartao_state.dart';
import 'package:app_dinix/pages/carteiras/cartoes/detalhe_cartao/detalhe_cartao_page.dart';
import 'package:app_dinix/widgets/app_cadastro_style.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_error_state.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_opcoes.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa { limite, nome, banco, conta, dias }

class CadastroCartaoPage extends StatefulWidget {
  final CartaoCreditoModel? cartao;

  const CadastroCartaoPage({super.key, this.cartao});

  @override
  State<CadastroCartaoPage> createState() => _CadastroCartaoPageState();
}

class _CadastroCartaoPageState extends State<CadastroCartaoPage> {
  final CadastroCartaoBloc bloc = CadastroCartaoBloc();
  final GlobalKey<FluxoEtapasState> _fluxo = GlobalKey();
  final TextEditingController _limiteController = TextEditingController();

  late final AppFormField _nomeForm;
  late final bool _isEdit;

  bool _contasCarregadas = false;
  List<ContaModel> _contas = [];
  String? _idConta;
  BancoOpcao? _banco;
  int _diaFechamento = 1;
  int _diaVencimento = 10;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.cartao?.id != null && widget.cartao!.id!.isNotEmpty;
    _idConta = widget.cartao?.idConta;
    _banco = _resolverBanco(widget.cartao?.banco);
    _diaFechamento = widget.cartao?.diaFechamento ?? 1;
    _diaVencimento = widget.cartao?.diaVencimento ?? 10;
    if (_diaFechamento < 1) _diaFechamento = 1;
    if (_diaFechamento > 31) _diaFechamento = 31;
    if (_diaVencimento < 1) _diaVencimento = 1;
    if (_diaVencimento > 31) _diaVencimento = 31;
    _criarCampos();
    _preencher();
    bloc.add(CadastroCartaoLoadEvent());
  }

  BancoOpcao? _resolverBanco(String? nome) {
    final catalogo = BancosCatalogo.porNome(nome);
    if (catalogo != null) return catalogo;
    if (nome == null || nome.trim().isEmpty) return null;
    return BancoOpcao(nome: nome.trim(), cor: '#FF9800');
  }

  void _criarCampos() {
    _nomeForm = criarCampoDinix(
      context: context,
      hint: 'Nome do cartão',
      icon: Phosphor.creditCard,
    );
  }

  void _preencher() {
    final cartao = widget.cartao;
    if (cartao?.limite != null) {
      _limiteController.text = formataMoedaCampo(cartao!.limite);
    }
    if (cartao == null) return;
    _nomeForm.controller.text = cartao.nome ?? '';
  }

  void _avancarAposEscolha() => _fluxo.currentState?.avancarAposEscolha();

  void _salvarCadastro() {
    final limite = parseValor(
      _limiteController.text,
    )!.clamp(kCadastroValorMinimo, kCadastroValorMaximo).toDouble();

    bloc.add(
      CadastroCartaoSaveEvent(
        cartao: CartaoCreditoModel(
          id: widget.cartao?.id,
          idConta: _idConta,
          nome: _nomeForm.value.trim(),
          banco: _banco!.nome,
          limite: limite,
          diaFechamento: _diaFechamento,
          diaVencimento: _diaVencimento,
        ),
      ),
    );
  }

  Future<void> _confirmarExclusao() async {
    final id = widget.cartao?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Remover cartão',
      message: 'Este cartão será removido. Deseja continuar?',
      confirmLabel: 'Remover',
      destructive: true,
    );
    if (ok == true) bloc.add(CadastroCartaoDeleteEvent(id: id));
  }

  void _onState(CadastroCartaoState state) {
    if (state is CadastroCartaoReadyState) {
      setState(() {
        _contas = state.contas;
        _contasCarregadas = true;
      });
    }
    if (state is CadastroCartaoSuccessState) {
      showToastSuccess(
        message: _isEdit ? 'Cartão atualizado' : 'Cartão cadastrado',
      );
      if (_isEdit) {
        Navigator.of(context).pop(true);
        return;
      }
      Navigator.of(context).pushReplacement(
        CupertinoPageRoute(
          builder: (_) => DetalheCartaoPage(cartao: state.cartao),
        ),
      );
    }
    if (state is CadastroCartaoDeletedState) {
      showToastSuccess(message: 'Cartão removido');
      Navigator.of(context).pop(true);
    }
    // Sem as opções, o erro já ocupa a tela com o botão de tentar de novo.
    if (state is CadastroCartaoErrorState && _contasCarregadas) {
      showAppErrorSnackbar(state.errorModel);
    }
  }

  List<EtapaFluxo> _etapas() {
    final conta = _contas.where((c) => c.id == _idConta).firstOrNull;

    return [
      EtapaFluxo(
        chave: _Etapa.limite,
        titulo: 'Qual é o limite do cartão?',
        explicacao: 'Digite o valor ou use os botões para somar.',
        conteudo: () => ValorEtapa(
          controller: _limiteController,
          onChanged: () => setState(() {}),
        ),
        revisao: {'Limite': formataMoeda(parseValor(_limiteController.text))},
        validar: () => validateValor(_limiteController.text),
      ),
      EtapaFluxo(
        chave: _Etapa.nome,
        titulo: 'Como quer chamar o cartão?',
        explicacao: 'Esse nome aparece em Carteiras e nas compras.',
        conteudo: () => _nomeForm.formulario,
        revisao: {'Nome': _nomeForm.value.trim()},
        validar: () => validateObrigatorio(_nomeForm.value, campo: 'Nome'),
      ),
      EtapaFluxo(
        chave: _Etapa.banco,
        titulo: 'Qual é o banco?',
        explicacao: 'O banco que emitiu o cartão.',
        conteudo: () => opcoesBanco(
          selecionado: _banco,
          onEscolher: (banco) {
            setState(() => _banco = banco);
            _avancarAposEscolha();
          },
        ),
        revisao: {'Banco': _banco?.nome ?? 'Não informado'},
        validar: () => _banco == null ? 'Selecione o banco' : null,
      ),
      EtapaFluxo(
        chave: _Etapa.conta,
        titulo: 'De qual conta sai a fatura?',
        explicacao: 'O pagamento da fatura sai do saldo dessa conta.',
        conteudo: () => opcoesConta(
          contas: _contas,
          idSelecionado: _idConta,
          textoVazio: 'Cadastre uma conta antes de criar o cartão.',
          onEscolher: (id) {
            setState(() => _idConta = id);
            _avancarAposEscolha();
          },
        ),
        revisao: {'Conta de pagamento': conta?.nome ?? 'Não informada'},
        validar: () => _idConta == null || _idConta!.isEmpty
            ? 'Selecione a conta de pagamento da fatura.'
            : null,
      ),
      EtapaFluxo(
        chave: _Etapa.dias,
        titulo: 'Quando a fatura fecha e vence?',
        explicacao: 'Esses dias definem em qual fatura cada compra entra.',
        conteudo: () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            cadastroCampoInteiro(
              titulo: 'Dia de fechamento',
              valor: _diaFechamento,
              min: 1,
              max: 31,
              onChanged: (v) => setState(() => _diaFechamento = v),
              rotulo: (v) => 'Dia $v',
            ),
            cadastroCampoInteiro(
              titulo: 'Dia de vencimento',
              valor: _diaVencimento,
              min: 1,
              max: 31,
              onChanged: (v) => setState(() => _diaVencimento = v),
              rotulo: (v) => 'Dia $v',
            ),
          ],
        ),
        revisao: {
          'Fechamento': 'Dia $_diaFechamento',
          'Vencimento': 'Dia $_diaVencimento',
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CadastroCartaoBloc, CadastroCartaoState>(
      bloc: bloc,
      listener: (_, state) => _onState(state),
      builder: (context, state) {
        final carregadas =
            _contasCarregadas || state is CadastroCartaoReadyState;
        return FluxoEtapas(
          key: _fluxo,
          titulo: _isEdit ? 'Editar cartão' : 'Novo cartão',
          etapas: _etapas,
          edicao: _isEdit,
          tituloRevisao: _isEdit ? 'Dados do cartão' : 'Está tudo certo?',
          tituloSalvar: _isEdit ? AppStrings.salvar : 'Cadastrar',
          onSalvar: _salvarCadastro,
          carregando: !carregadas,
          salvando:
              state is CadastroCartaoLoadingState ||
              state is CadastroCartaoSuccessState ||
              state is CadastroCartaoDeletedState,
          erro: state is CadastroCartaoErrorState && !carregadas
              ? appErrorState(
                  errorModel: state.errorModel,
                  subtitle:
                      state.errorModel.mensagem ??
                      'Não foi possível carregar as opções.',
                  onRetry: () => bloc.add(CadastroCartaoLoadEvent()),
                )
              : null,
          tituloExcluir: 'Remover',
          onExcluir: _isEdit ? _confirmarExclusao : null,
        );
      },
    );
  }

  @override
  void dispose() {
    _limiteController.dispose();
    bloc.close();
    super.dispose();
  }
}
