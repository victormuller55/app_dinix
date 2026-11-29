import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/categoria_icone.dart';
import 'package:app_dinix/models/categoria_model.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

/// Categorias em grade. Uma categoria com subcategorias abre o grupo dela.
class GradeCategorias extends StatefulWidget {
  final List<CategoriaModel> categorias;
  final String? idSelecionado;
  final ValueChanged<CategoriaModel> onEscolher;

  const GradeCategorias({
    super.key,
    required this.categorias,
    required this.idSelecionado,
    required this.onEscolher,
  });

  @override
  State<GradeCategorias> createState() => _GradeCategoriasState();
}

class _GradeCategoriasState extends State<GradeCategorias> {
  late final Map<String, CategoriaModel> _porId;
  late final List<CategoriaModel> _principais;
  late final Map<String, List<CategoriaModel>> _filhosPorPai;

  CategoriaModel? _grupoAberto;

  CategoriaModel? get _selecionada => _porId[widget.idSelecionado];

  @override
  void initState() {
    super.initState();
    _porId = {
      for (final c in widget.categorias)
        if (c.id != null && c.id!.isNotEmpty) c.id!: c,
    };

    _filhosPorPai = {};
    final pais = <CategoriaModel>[];
    final orfaos = <CategoriaModel>[];

    for (final c in widget.categorias) {
      final idPai = c.idCategoriaPai?.trim() ?? '';
      if (idPai.isEmpty) {
        pais.add(c);
      } else if (_porId.containsKey(idPai)) {
        _filhosPorPai.putIfAbsent(idPai, () => []).add(c);
      } else {
        orfaos.add(c);
      }
    }

    int porNome(CategoriaModel a, CategoriaModel b) =>
        (a.nome ?? '').toLowerCase().compareTo((b.nome ?? '').toLowerCase());

    pais.sort(porNome);
    orfaos.sort(porNome);
    for (final lista in _filhosPorPai.values) {
      lista.sort(porNome);
    }
    _principais = [...pais, ...orfaos];

    // Ao voltar para a etapa, reabre o grupo da categoria já escolhida.
    final idPai = _selecionada?.idCategoriaPai?.trim() ?? '';
    if (_filhosPorPai.containsKey(idPai)) _grupoAberto = _porId[idPai];
  }

  List<CategoriaModel> _filhosDe(CategoriaModel pai) =>
      _filhosPorPai[pai.id] ?? const [];

  void _tocar(CategoriaModel item) {
    if (_filhosDe(item).isEmpty) {
      widget.onEscolher(item);
      return;
    }
    setState(() => _grupoAberto = item);
  }

  /// O grupo também fica marcado quando a escolhida está dentro dele.
  bool _marcada(CategoriaModel item) {
    final selecionada = _selecionada;
    if (selecionada == null) return false;
    return item.id == selecionada.id || item.id == selecionada.idCategoriaPai;
  }

  Widget _cartao(CategoriaModel item) {
    final marcada = _marcada(item);

    return ToqueAnimado(
      onTap: () => _tocar(item),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: marcada
              ? DinixColors.primary.withValues(alpha: 0.16)
              : DinixColors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: marcada ? DinixColors.primary : corBordaEtapa,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              iconeDaCategoria(item, categoriasPorId: _porId),
              color: DinixColors.primary,
              size: 26,
            ),
            appSizedBox(height: 8),
            appText(
              item.nome ?? '',
              color: DinixColors.textPrimary,
              fontSize: AppFontSizes.verySmall,
              bold: marcada,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _grade(List<CategoriaModel> itens) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.92,
      ),
      itemCount: itens.length,
      itemBuilder: (_, indice) => _cartao(itens[indice]),
    );
  }

  Widget _voltarDoGrupo(CategoriaModel grupo) {
    return Semantics(
      label: 'Voltar para as categorias',
      child: ToqueAnimado(
        onTap: () => setState(() => _grupoAberto = null),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Icon(Phosphor.caretLeft, size: 18, color: DinixColors.primary),
              appSizedBox(width: 6),
              Expanded(
                child: appText(
                  grupo.nome ?? 'Categorias',
                  bold: true,
                  color: DinixColors.textPrimary,
                  fontSize: AppFontSizes.small,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_principais.isEmpty) {
      return appText(
        'Nenhuma categoria disponível.',
        color: DinixColors.textMuted,
      );
    }

    final grupo = _grupoAberto;
    if (grupo == null) return _grade(_principais);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_voltarDoGrupo(grupo), _grade(_filhosDe(grupo))],
    );
  }
}
