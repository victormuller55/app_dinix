import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/app_config/bancos_catalogo.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/pages/carteiras/cadastro_conta/cadastro_conta_bloc.dart';
import 'package:app_dinix/pages/carteiras/cadastro_conta/cadastro_conta_event.dart';
import 'package:app_dinix/pages/carteiras/cadastro_conta/cadastro_conta_state.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_opcoes.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa { banco, tipo, saldo }

class CadastroContaPage extends StatefulWidget {
  final ContaModel? conta;

  const CadastroContaPage({super.key, this.conta});

  @override
  State<CadastroContaPage> createState() => _CadastroContaPageState();
}

class _CadastroContaPageState extends State<CadastroContaPage> {
  final CadastroContaBloc bloc = CadastroContaBloc();
  final GlobalKey<FluxoEtapasState> _fluxo = GlobalKey();
  final TextEditingController _saldoController = TextEditingController();

  late final bool _isEdit;
  String _tipoConta = TipoConta.contaCorrente;
  BancoOpcao? _banco;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.conta?.id != null && widget.conta!.id!.isNotEmpty;
    _tipoConta = widget.conta?.tipoConta ?? TipoConta.contaCorrente;
    _banco = _resolverBanco(widget.conta?.nomeBanco);
    _preencher();
  }

  BancoOpcao? _resolverBanco(String? nome) {
    final catalogo = BancosCatalogo.porNome(nome);
    if (catalogo != null) return catalogo;
    if (nome == null || nome.trim().isEmpty) return null;
    return BancoOpcao(
      nome: nome.trim(),
      cor: widget.conta?.cor ?? '#FF9800',
    );
  }

  void _preencher() {
    final conta = widget.conta;
    if (conta == null) {
      _saldoController.text = formataMoedaCampo(0);
      return;
    }
    final saldo = conta.saldoAtual ?? conta.saldoInicial;
    _saldoController.text = formataMoedaCampo(saldo ?? 0);
  }

  void _avancarAposEscolha() => _fluxo.currentState?.avancarAposEscolha();

  void _salvarCadastro() {
    final saldo = parseValor(_saldoController.text) ?? 0;
    bloc.add(
      CadastroContaSaveEvent(
        conta: ContaModel(
          id: widget.conta?.id,
          nome: _banco!.nome,
          nomeBanco: _banco!.nome,
          tipoConta: _tipoConta,
          saldoAtual: saldo,
          cor: _banco!.cor,
        ),
      ),
    );
  }

  Future<void> _confirmarExclusao() async {
    final id = widget.conta?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Remover conta',
      message: 'Esta conta será removida. Deseja continuar?',
      confirmLabel: 'Remover',
      destructive: true,
    );
    if (ok == true) {
      bloc.add(CadastroContaDeleteEvent(id: id));
    }
  }

  void _onState(CadastroContaState state) {
    if (state is CadastroContaSuccessState) {
      showToastSuccess(
        message: _isEdit ? 'Conta atualizada' : 'Conta cadastrada',
      );
      Navigator.of(context).pop(true);
    }
    if (state is CadastroContaDeletedState) {
      showToastSuccess(message: 'Conta removida');
      Navigator.of(context).pop(true);
    }
    if (state is CadastroContaErrorState) {
      showAppErrorSnackbar(state.errorModel);
    }
  }

  List<EtapaFluxo> _etapas() {
    return [
      EtapaFluxo(
        chave: _Etapa.banco,
        titulo: 'Qual é o banco?',
        explicacao: 'O nome e a cor da conta vêm do banco escolhido.',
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
        chave: _Etapa.tipo,
        titulo: 'Que tipo de conta é?',
        explicacao: 'Ajuda a separar seu dinheiro em Carteiras.',
        conteudo: () => opcoesEtapa<String>(
          valores: TipoConta.valores,
          selecionado: _tipoConta,
          rotulo: TipoConta.rotulo,
          onEscolher: (tipo) {
            setState(() => _tipoConta = tipo);
            _avancarAposEscolha();
          },
        ),
        revisao: {'Tipo de conta': TipoConta.rotulo(_tipoConta)},
      ),
      EtapaFluxo(
        chave: _Etapa.saldo,
        titulo: 'Quanto tem nessa conta hoje?',
        explicacao: 'Deixe zerado se a conta estiver vazia.',
        conteudo: () => ValorEtapa(
          controller: _saldoController,
          onChanged: () => setState(() {}),
        ),
        revisao: {
          'Saldo atual': formataMoeda(parseValor(_saldoController.text)),
        },
        validar: () => validateValorOpcional(_saldoController.text),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CadastroContaBloc, CadastroContaState>(
      bloc: bloc,
      listener: (_, state) => _onState(state),
      builder: (context, state) => FluxoEtapas(
        key: _fluxo,
        titulo: _isEdit ? 'Editar conta' : 'Nova conta',
        etapas: _etapas,
        edicao: _isEdit,
        tituloRevisao: _isEdit ? 'Dados da conta' : 'Está tudo certo?',
        tituloSalvar: _isEdit ? AppStrings.salvar : 'Cadastrar',
        onSalvar: _salvarCadastro,
        salvando: state is CadastroContaLoadingState ||
            state is CadastroContaSuccessState ||
            state is CadastroContaDeletedState,
        tituloExcluir: 'Remover',
        onExcluir: _isEdit ? _confirmarExclusao : null,
      ),
    );
  }

  @override
  void dispose() {
    _saldoController.dispose();
    bloc.close();
    super.dispose();
  }
}
