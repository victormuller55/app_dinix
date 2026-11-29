import 'package:flutter/widgets.dart';

/// Altura da barra de abas em liquid glass do iOS, que flutua sobre o
/// conteúdo. As listas das abas somam esse espaço no fim para nada ficar
/// escondido atrás dela.
class EspacoBarraInferior extends InheritedWidget {
  final double altura;

  const EspacoBarraInferior({
    super.key,
    required this.altura,
    required super.child,
  });

  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<EspacoBarraInferior>()
          ?.altura ??
      0;

  /// Soma o espaço da barra ao padding de baixo de uma lista.
  static EdgeInsetsGeometry? somarAo(
    BuildContext context,
    EdgeInsetsGeometry? padding,
  ) {
    final extra = of(context);
    if (padding == null || extra == 0) return padding;
    return padding.add(EdgeInsets.only(bottom: extra));
  }

  @override
  bool updateShouldNotify(EspacoBarraInferior oldWidget) =>
      oldWidget.altura != altura;
}
