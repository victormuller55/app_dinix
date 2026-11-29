import 'package:flutter/material.dart';

class DinixPalette {
  final Color primary;
  final Color secondary;

  /// Fundo da barra inferior (e da navigation bar do sistema).
  final Color primaryDark;

  /// Fundo da AppBar e da status bar.
  final Color appBar;

  /// Fundo do drawer: um tom abaixo das barras.
  final Color drawer;

  /// Título e ícone de voltar sobre as barras.
  final Color onAppBar;

  /// Ícones de ação da AppBar e item ativo da barra inferior.
  final Color appBarIcon;

  /// Item inativo da barra inferior.
  final Color onAppBarMuted;

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color textPrimary;
  final Color textMuted;
  final Color onPrimary;

  /// Bordas e divisórias.
  final Color border;

  /// Cores categóricas de gráficos. A ordem mantém vizinhas distinguíveis,
  /// inclusive para daltonismo: não reordene sem validar de novo.
  final List<Color> series;

  const DinixPalette({
    required this.primary,
    required this.primaryDark,
    required this.secondary,
    required this.appBar,
    required this.drawer,
    required this.onAppBar,
    required this.appBarIcon,
    required this.onAppBarMuted,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textMuted,
    required this.onPrimary,
    required this.border,
    required this.series,
  });

  static const dark = DinixPalette(
    primary: Color(0xFFFF9800),
    primaryDark: Color(0xFF000000),
    secondary: Color(0xFFFF9800),
    appBar: Color(0xFF000000),
    drawer: Color(0xFF000000),
    onAppBar: Color(0xFFF5F5F5),
    appBarIcon: Color(0xFFFF9800),
    onAppBarMuted: Color(0xFFBDBDBD),
    background: Color(0xFF121212),
    surface: Color(0xFF121212),
    surfaceElevated: Color(0xFF1C1C1C),
    textPrimary: Color(0xFFF5F5F5),
    textMuted: Color(0xFFBDBDBD),
    onPrimary: Color(0xFF000000),
    border: Color(0xFF424242),
    series: [
      Color(0xFF3987E5),
      Color(0xFFD95926),
      Color(0xFF199E70),
      Color(0xFFC98500),
      Color(0xFFD55181),
      Color(0xFF008300),
      Color(0xFF9085E9),
      Color(0xFFE66767),
    ],
  );

  static const light = DinixPalette(
    // Tema principal: fundo branco, barras pretas e acentos laranja.
    primary: Color(0xFFFF9800),
    secondary: Color(0xFFFF9800),
    primaryDark: Color(0xFF0A0A0C),
    appBar: Color(0xFF0A0A0C),
    drawer: Color(0xFF0A0A0C),
    onAppBar: Color(0xFFFFFFFF),
    appBarIcon: Color(0xFFFF9800),
    onAppBarMuted: Color(0xFF9CA3AF),
    background: Color(0xFFF5F6F8),
    surface: Color(0xFFF3F4F6),
    surfaceElevated: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF111827),
    textMuted: Color(0xFF6B7280),
    onPrimary: Color(0xFF000000),
    border: Color(0xFFE5E7EB),
    series: [
      Color(0xFF2A78D6),
      Color(0xFFEB6834),
      Color(0xFF1BAF7A),
      Color(0xFFEDA100),
      Color(0xFFE87BA4),
      Color(0xFF008300),
      Color(0xFF6250D6),
      Color(0xFFE34948),
    ],
  );
}
