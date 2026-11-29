import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Altura da barra, sem contar a status bar.
const double kDinixAppBarAltura = 64;

/// Barra superior do Dinix: reta, na cor das superfícies (branca no tema
/// claro), com uma linha fina embaixo, título à esquerda e botões em
/// quadrados arredondados no lugar dos ícones soltos da AppBar padrão.
class DinixAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leading;
  final List<Widget> actions;

  const DinixAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
  });

  @override
  Size get preferredSize => const Size.fromHeight(kDinixAppBarAltura);

  @override
  Widget build(BuildContext context) {
    final fundo = DinixColors.surfaceElevated;
    final claro = fundo.computeLuminance() > 0.5;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: claro ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fundo,
          border: Border(bottom: BorderSide(color: DinixColors.border)),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: kDinixAppBarAltura,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 14)],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: DinixColors.textPrimary,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  for (final acao in actions) ...[
                    const SizedBox(width: 8),
                    acao,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão da barra: quadrado arredondado translúcido com o ícone no centro.
class DinixAppBarBotao extends StatelessWidget {
  final IconData icone;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool destaque;

  const DinixAppBarBotao({
    super.key,
    required this.icone,
    this.onTap,
    this.tooltip,
    this.destaque = false,
  });

  @override
  Widget build(BuildContext context) {
    final botao = Material(
      color: destaque ? DinixColors.primary : DinixColors.background,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icone,
            size: 20,
            color: destaque ? DinixColors.onPrimary : DinixColors.textPrimary,
          ),
        ),
      ),
    );
    return tooltip == null ? botao : Tooltip(message: tooltip!, child: botao);
  }
}

/// Converte as ações antigas (IconButton com ícone laranja) para o botão da
/// barra, mantendo ação e dica; outros widgets passam como estão.
Widget dinixAcaoDaBarra(Widget acao) {
  if (acao is IconButton && acao.icon is Icon) {
    final icone = (acao.icon as Icon).icon;
    if (icone != null) {
      return DinixAppBarBotao(
        icone: icone,
        onTap: acao.onPressed,
        tooltip: acao.tooltip,
      );
    }
  }
  return acao;
}
