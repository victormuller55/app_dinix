import 'package:flutter/widgets.dart';

/// Altura da barra de abas em liquid glass do iOS, que flutua sobre o
/// conteúdo. As listas das abas somam esse espaço no fim para nada ficar
/// escondido atrás dela.
class EspacoBarraInferior extends InheritedWidget {
  final double altura;

  /// Quanto o padding de baixo do MediaQuery foi aumentado por causa da barra.
  final double acrescimo;

  const EspacoBarraInferior({
    super.key,
    required this.altura,
    this.acrescimo = 0,
    required super.child,
  });

  /// Devolve ao [child] o padding de baixo real da tela, sem o acréscimo da
  /// barra (ex.: o drawer, que cobre a barra e deve ir até o fim da tela).
  static Widget semBarra(BuildContext context, Widget child) {
    final acrescimo =
        context
            .dependOnInheritedWidgetOfExactType<EspacoBarraInferior>()
            ?.acrescimo ??
        0;
    if (acrescimo == 0) return child;
    final media = MediaQuery.of(context);
    double menos(double v) => (v - acrescimo).clamp(0, double.infinity);
    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(bottom: menos(media.padding.bottom)),
        viewPadding: media.viewPadding.copyWith(
          bottom: menos(media.viewPadding.bottom),
        ),
      ),
      child: child,
    );
  }

  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<EspacoBarraInferior>()
          ?.altura ??
      0;

  /// Folga entre o último item e o topo da barra.
  static const double folga = 12;

  /// Nas abas do iOS, o fim da lista passa a ser só o espaço da barra mais
  /// uma folga pequena: o padding de baixo próprio da tela é ignorado para o
  /// espaço não somar duas vezes. Fora das abas, devolve o padding como veio.
  static EdgeInsetsGeometry? somarAo(
    BuildContext context,
    EdgeInsetsGeometry? padding,
  ) {
    final extra = of(context);
    if (extra == 0) return padding;
    final base = (padding ?? EdgeInsets.zero).resolve(
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
    return base.copyWith(bottom: extra + folga);
  }

  @override
  bool updateShouldNotify(EspacoBarraInferior oldWidget) =>
      oldWidget.altura != altura || oldWidget.acrescimo != acrescimo;
}
