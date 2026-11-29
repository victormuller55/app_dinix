import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/local_model.dart';
import 'package:app_dinix/pages/locais/cadastro_local/cadastro_local_bloc.dart';
import 'package:app_dinix/pages/locais/cadastro_local/cadastro_local_event.dart';
import 'package:app_dinix/pages/locais/cadastro_local/cadastro_local_state.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_error_state.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/grade_categorias.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

enum _Etapa { nome, categoria, descricao }

class CadastroLocalPage extends StatefulWidget {
  final LocalModel? local;

  /// Chamado com o estabelecimento salvo, antes de fechar a tela. Usado por
  /// quem abre o cadastro no meio de outro fluxo (ex.: nova compra).
  final ValueChanged<LocalModel>? onSalvo;

  const CadastroLocalPage({super.key, this.local, this.onSalvo});

  @override
  State<CadastroLocalPage> createState() => _CadastroLocalPageState();
}

class _CadastroLocalPageState extends State<CadastroLocalPage> {
  final CadastroLocalBloc bloc = CadastroLocalBloc();
  final GlobalKey<FluxoEtapasState> _fluxo = GlobalKey();

  late final AppFormField _nomeForm;
  late final AppFormField _descricaoForm;
  late final bool _isEdit;

  CadastroLocalLookups? _lookups;
  String? _idCategoria;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.local?.id != null && widget.local!.id!.isNotEmpty;
    _idCategoria = widget.local?.idCategoria;
    _criarCampos();
    _preencher();
    bloc.add(CadastroLocalLoadEvent());
  }

  void _criarCampos() {
    _nomeForm = criarCampoDinix(
      context: context,
      hint: 'Nome do estabelecimento',
      icon: Phosphor.storefront,
    );
    _descricaoForm = criarCampoDinix(
      context: context,
      hint: 'Descrição (opcional)',
      icon: Phosphor.note,
      onChange: (_) => setState(() {}),
    );
  }

  void _preencher() {
    final local = widget.local;
    if (local == null) return;
    _nomeForm.controller.text = local.nome ?? '';
    _descricaoForm.controller.text = local.descricao ?? '';
  }

  String? _opcional(String value) {
    final t = value.trim();
    return t.isEmpty ? null : t;
  }

  void _salvarCadastro() {
    final categoria = _lookups?.categorias
        .where((c) => c.id == _idCategoria)
        .firstOrNull;
    bloc.add(
      CadastroLocalSaveEvent(
        local: LocalModel(
          id: widget.local?.id,
          nome: _nomeForm.value.trim(),
          descricao: _opcional(_descricaoForm.value),
          idCategoria: _idCategoria,
          nomeCategoria: categoria?.nome,
        ),
      ),
    );
  }

  Future<void> _confirmarExclusao() async {
    final id = widget.local?.id;
    if (id == null) return;
    final ok = await showAppConfirmDialog(
      context,
      title: 'Remover estabelecimento',
      message: 'Este local será removido. Deseja continuar?',
      confirmLabel: 'Remover',
      destructive: true,
    );
    if (ok == true) bloc.add(CadastroLocalDeleteEvent(id: id));
  }

  void _onState(CadastroLocalState state) {
    if (state is CadastroLocalReadyState) {
      setState(() => _lookups = state.lookups);
    }
    if (state is CadastroLocalSuccessState) {
      showToastSuccess(
        message: _isEdit
            ? 'Estabelecimento atualizado'
            : 'Estabelecimento cadastrado',
      );
      final salvo = state.local;
      if (salvo != null) widget.onSalvo?.call(salvo);
      Navigator.of(context).pop(true);
    }
    if (state is CadastroLocalDeletedState) {
      showToastSuccess(message: 'Estabelecimento removido');
      Navigator.of(context).pop(true);
    }
    // Sem as opções, o erro já ocupa a tela com o botão de tentar de novo.
    if (state is CadastroLocalErrorState && _lookups != null) {
      showAppErrorSnackbar(state.errorModel);
    }
  }

  List<EtapaFluxo> _etapas() {
    final categoria = _lookups?.categorias
        .where((c) => c.id == _idCategoria)
        .firstOrNull;
    final descricao = _descricaoForm.value.trim();

    return [
      EtapaFluxo(
        chave: _Etapa.nome,
        titulo: 'Qual é o estabelecimento?',
        explicacao: 'Como um mercado, uma farmácia ou um restaurante.',
        conteudo: () => _nomeForm.formulario,
        revisao: {'Nome': _nomeForm.value.trim()},
        validar: () => validateObrigatorio(_nomeForm.value, campo: 'Nome'),
      ),
      EtapaFluxo(
        chave: _Etapa.categoria,
        titulo: 'Em qual categoria ele entra?',
        explicacao: 'A categoria separa seus gastos nos relatórios.',
        conteudo: () => GradeCategorias(
          categorias: _lookups?.categorias ?? [],
          idSelecionado: _idCategoria,
          onEscolher: (item) {
            setState(() => _idCategoria = item.id);
            _fluxo.currentState?.avancarAposEscolha();
          },
        ),
        revisao: {'Categoria': categoria?.nome ?? 'Não informada'},
        validar: () => _idCategoria == null || _idCategoria!.isEmpty
            ? 'Selecione uma categoria'
            : null,
      ),
      EtapaFluxo(
        chave: _Etapa.descricao,
        titulo: 'Quer anotar algo?',
        explicacao: 'Esta etapa é opcional.',
        conteudo: () => _descricaoForm.formulario,
        revisao: {'Descrição': descricao.isNotEmpty ? descricao : 'Nenhuma'},
        pulavel: descricao.isEmpty,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CadastroLocalBloc, CadastroLocalState>(
      bloc: bloc,
      listener: (_, state) => _onState(state),
      builder: (context, state) {
        final lookups = state is CadastroLocalReadyState
            ? state.lookups
            : _lookups;
        return FluxoEtapas(
          key: _fluxo,
          titulo: _isEdit ? 'Editar local' : 'Novo estabelecimento',
          etapas: _etapas,
          edicao: _isEdit,
          tituloRevisao: _isEdit
              ? 'Dados do estabelecimento'
              : 'Está tudo certo?',
          tituloSalvar: _isEdit ? AppStrings.salvar : 'Cadastrar',
          onSalvar: _salvarCadastro,
          carregando: lookups == null,
          salvando:
              state is CadastroLocalLoadingState ||
              state is CadastroLocalSuccessState ||
              state is CadastroLocalDeletedState,
          erro: state is CadastroLocalErrorState && lookups == null
              ? appErrorState(
                  errorModel: state.errorModel,
                  subtitle:
                      state.errorModel.mensagem ??
                      'Não foi possível carregar as opções.',
                  onRetry: () => bloc.add(CadastroLocalLoadEvent()),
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
    bloc.close();
    super.dispose();
  }
}
