import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Páginas que passam para o lado com o dedo. A altura acompanha a página
/// atual (o PageView comum exige uma altura fixa) e há pontinhos embaixo.
class PaginasComAltura extends StatefulWidget {
  final List<Widget> paginas;

  /// Espaço entre uma página e outra durante o arraste.
  final double espaco;

  /// Avisa a página que ficou na tela depois do arraste.
  final ValueChanged<int>? onMudou;

  const PaginasComAltura({
    super.key,
    required this.paginas,
    this.espaco = 12,
    this.onMudou,
  });

  @override
  State<PaginasComAltura> createState() => _PaginasComAlturaState();
}

class _PaginasComAlturaState extends State<PaginasComAltura> {
  PageController? _controller;
  double? _larguraControlador;
  late List<double> _alturas = List.filled(widget.paginas.length, 0);
  int _atual = 0;

  @override
  void didUpdateWidget(covariant PaginasComAltura oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.paginas.length != widget.paginas.length) {
      _alturas = List.generate(
        widget.paginas.length,
        (i) => i < _alturas.length ? _alturas[i] : 0,
      );
      if (_atual >= widget.paginas.length) _atual = 0;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _medida(int indice, Size tamanho) {
    if (indice >= _alturas.length || _alturas[indice] == tamanho.height) return;
    setState(() => _alturas[indice] = tamanho.height);
  }

  /// Cada página fica [espaco] mais larga que a área visível e ganha esse
  /// espaço de margem: o conteúdo mantém a largura da lista e as páginas
  /// ficam separadas durante o arraste.
  PageController _controladorPara(double largura) {
    if (_controller == null || _larguraControlador != largura) {
      _controller?.dispose();
      _larguraControlador = largura;
      _controller = PageController(
        initialPage: _atual,
        viewportFraction: (largura + widget.espaco) / largura,
      );
    }
    return _controller!;
  }

  @override
  Widget build(BuildContext context) {
    final paginas = widget.paginas;
    final altura = _alturas.isEmpty ? 0.0 : _alturas[_atual];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: altura),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          builder: (context, valor, child) =>
              SizedBox(height: valor, child: child),
          child: LayoutBuilder(
            builder: (context, limites) => PageView.builder(
              controller: _controladorPara(limites.maxWidth),
              itemCount: paginas.length,
              // Deixa a sombra dos cards aparecer fora da área das páginas.
              clipBehavior: Clip.none,
              onPageChanged: (i) {
                setState(() => _atual = i);
                widget.onMudou?.call(i);
              },
              itemBuilder: (context, i) => Padding(
                padding: EdgeInsets.symmetric(horizontal: widget.espaco / 2),
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: _MedeTamanho(
                    onTamanho: (t) => _medida(i, t),
                    child: paginas[i],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (paginas.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < paginas.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _atual ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _atual
                        ? DinixColors.primary
                        : DinixColors.textMuted.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Avisa o tamanho do filho depois de cada layout.
class _MedeTamanho extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onTamanho;

  const _MedeTamanho({required this.onTamanho, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMedeTamanho(onTamanho);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderMedeTamanho renderObject,
  ) {
    renderObject.onTamanho = onTamanho;
  }
}

class _RenderMedeTamanho extends RenderProxyBox {
  ValueChanged<Size> onTamanho;
  Size? _anterior;

  _RenderMedeTamanho(this.onTamanho);

  @override
  void performLayout() {
    super.performLayout();
    final atual = size;
    if (atual == _anterior) return;
    _anterior = atual;
    WidgetsBinding.instance.addPostFrameCallback((_) => onTamanho(atual));
  }
}
