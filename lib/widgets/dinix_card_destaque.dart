import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/widgets/login/auth_layout.dart';
import 'package:flutter/material.dart';

/// Cores para o conteúdo dentro do [DinixCardDestaque] (fundo preto).
class CoresDestaque {
  CoresDestaque._();

  static const Color texto = Colors.white;
  static const Color apagado = Color(0xFF9CA3AF);

  /// Fundo das pílulas/caixinhas internas do card.
  static Color get pilula => Colors.white.withValues(alpha: 0.07);
  static Color get pilulaBorda => Colors.white.withValues(alpha: 0.06);

  /// Fundo vazio das barras de progresso.
  static Color get trilha => Colors.white.withValues(alpha: 0.12);

  /// Divisórias.
  static Color get divisoria => Colors.white.withValues(alpha: 0.10);
}

/// Card de destaque das telas: preto com a grade e o brilho laranja
/// discretos das telas de acesso. Usado no resumo principal do topo
/// (patrimônio, total do mês, limite...) para dar foco na tela branca.
class DinixCardDestaque extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const DinixCardDestaque({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(AppRadius.card);
    Widget conteudo = Padding(padding: padding, child: child);
    if (onTap != null) {
      conteudo = Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, child: conteudo),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: raio,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: raio,
        child: AuthFundoGrade(
          child: SizedBox(width: double.infinity, child: conteudo),
        ),
      ),
    );
  }
}

/// Caixinha translúcida para valores secundários dentro do card preto.
class DinixPilulaDestaque extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const DinixPilulaDestaque({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: CoresDestaque.pilula,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CoresDestaque.pilulaBorda),
      ),
      child: child,
    );
  }
}
