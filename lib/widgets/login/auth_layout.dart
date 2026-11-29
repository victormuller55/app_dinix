import 'package:app_dinix/app_config/app_theme.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/widgets/app_logo.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

/// Preto do topo das telas de acesso.
const Color kAuthTopoPreto = Color(0xFF0A0A0C);

const double _sobreposicao = 0;

/// Fundo preto com uma grade bem fina, como textura.
class AuthFundoGrade extends StatelessWidget {
  final Widget? child;

  const AuthFundoGrade({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GradePainter(),
      child: ColoredBox(color: Colors.transparent, child: child),
    );
  }
}

class _GradePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = kAuthTopoPreto);
    const passo = 32.0;
    final linha = Paint()
      ..color = Colors.white.withValues(alpha: 0.022)
      ..strokeWidth = 1;
    for (var x = passo / 2; x < size.width; x += passo) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linha);
    }
    for (var y = passo / 2; y < size.height; y += passo) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linha);
    }
    // Brilho laranja bem leve no canto superior direito.
    final brilho = Paint()
      ..shader =
          RadialGradient(
            colors: [
              DinixColors.primary.withValues(alpha: 0.08),
              DinixColors.primary.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width, 0),
              radius: size.width * 0.8,
            ),
          );
    canvas.drawRect(Offset.zero & size, brilho);
  }

  @override
  bool shouldRepaint(covariant _GradePainter oldDelegate) => false;
}

/// Base das telas de acesso: fundo do app e barra de status clara.
class AuthFundo extends StatelessWidget {
  final Widget child;

  const AuthFundo({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kAppSystemUiOverlay,
      child: Scaffold(backgroundColor: DinixColors.background, body: child),
    );
  }
}

/// Topo das telas de acesso: preto com grade e a logo no centro.
class AuthTopo extends StatelessWidget {
  final Widget? esquerda;
  final Widget? direita;
  final Widget? abaixoDaLogo;
  final double alturaConteudo;

  const AuthTopo({
    super.key,
    this.esquerda,
    this.direita,
    this.abaixoDaLogo,
    this.alturaConteudo = 190,
  });

  @override
  Widget build(BuildContext context) {
    final topo = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: topo + alturaConteudo + _sobreposicao,
      child: Stack(
        children: [
          const Positioned.fill(child: AuthFundoGrade()),
          Positioned(
            top: topo + 8,
            left: 8,
            right: 16,
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  esquerda ?? const SizedBox(width: 8),
                  const Spacer(),
                  ?direita,
                ],
              ),
            ),
          ),
          Positioned(
            top: topo + 52,
            left: 0,
            right: 0,
            bottom: _sobreposicao + 12,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                appLogoDinix(height: 44),
                if (abaixoDaLogo != null) ...[
                  appSizedBox(height: 16),
                  abaixoDaLogo!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Seta de voltar branca sobre o degradê.
class AuthBotaoVoltar extends StatelessWidget {
  final VoidCallback onTap;

  const AuthBotaoVoltar({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(Phosphor.caretLeft, color: Colors.white, size: 22),
    );
  }
}

/// Texto + botão translúcido no canto do degradê ("Não tem conta? Criar conta").
class AuthAcaoTopo extends StatelessWidget {
  final String? texto;
  final String botao;
  final VoidCallback? onTap;

  const AuthAcaoTopo({super.key, this.texto, required this.botao, this.onTap});

  @override
  Widget build(BuildContext context) {
    final onPrimary = Colors.white;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (texto != null) ...[
          appText(
            texto!,
            color: onPrimary.withValues(alpha: 0.85),
            fontSize: AppFontSizes.verySmall,
          ),
          appSizedBox(width: 10),
        ],
        Material(
          color: DinixColors.primary.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: appText(
                botao,
                bold: true,
                color: DinixColors.primary,
                fontSize: AppFontSizes.verySmall,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Indicador de etapas em pontos: o atual fica alongado.
class AuthPontosEtapa extends StatelessWidget {
  final int atual;
  final int total;

  const AuthPontosEtapa({super.key, required this.atual, required this.total});

  @override
  Widget build(BuildContext context) {
    final cor = DinixColors.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
            width: i == atual ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == atual
                  ? cor
                  : DinixColors.textMuted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
      ],
    );
  }
}

/// Botão principal em degradê laranja.
class AuthBotaoDegrade extends StatelessWidget {
  final String titulo;
  final VoidCallback onTap;

  const AuthBotaoDegrade({
    super.key,
    required this.titulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(14);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: raio,
        gradient: LinearGradient(
          colors: [
            DinixColors.primary,
            Color.lerp(DinixColors.primary, Colors.white, 0.15)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: DinixColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: raio,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          child: SizedBox(
            height: 54,
            child: Center(
              child: appText(
                titulo,
                bold: true,
                color: DinixColors.onPrimary,
                fontSize: AppFontSizes.small,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tela de acesso em etapas, no mesmo estilo do login: topo preto com grade,
/// título grande e progresso; conteúdo e botão sobre fundo branco.
class AuthTelaEtapas extends StatelessWidget {
  final VoidCallback onVoltar;
  final String titulo;
  final String subtitulo;
  final int etapaAtual;
  final int totalEtapas;
  final Widget corpo;
  final Widget? rodape;
  final Widget? acaoTopo;

  const AuthTelaEtapas({
    super.key,
    required this.onVoltar,
    required this.titulo,
    required this.subtitulo,
    required this.etapaAtual,
    required this.totalEtapas,
    required this.corpo,
    this.rodape,
    this.acaoTopo,
  });

  Widget _topo(BuildContext context) {
    final topo = MediaQuery.paddingOf(context).top;
    return AuthFundoGrade(
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, topo + 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 44,
              child: Row(
                children: [
                  AuthBotaoVoltar(onTap: onVoltar),
                  const Spacer(),
                  ?acaoTopo,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 16),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                layoutBuilder: (atual, anteriores) => Stack(
                  alignment: Alignment.topLeft,
                  children: [...anteriores, ?atual],
                ),
                child: Column(
                  key: ValueKey(titulo),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    appText(
                      titulo,
                      bold: true,
                      color: Colors.white,
                      fontSize: 28,
                    ),
                    appSizedBox(height: 8),
                    appText(
                      subtitulo,
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: AppFontSizes.verySmall,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 20),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: (etapaAtual + 1) / totalEtapas),
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        builder: (_, valor, _) => LinearProgressIndicator(
                          value: valor,
                          minHeight: 4,
                          color: DinixColors.primary,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  ),
                  appSizedBox(width: 12),
                  appText(
                    '${etapaAtual + 1} de $totalEtapas',
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kAppSystemUiOverlay,
      child: Scaffold(
        backgroundColor: CoresFormClaro.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _topo(context),
            Expanded(child: corpo),
            if (rodape != null)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                  child: rodape,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Título centralizado e explicação, no alto da folha.
class AuthCabecalho extends StatelessWidget {
  final IconData? icone;
  final String titulo;
  final String subtitulo;

  const AuthCabecalho({
    super.key,
    this.icone,
    required this.titulo,
    required this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (icone != null) ...[
          Icon(icone, color: DinixColors.primary, size: 30),
          appSizedBox(height: 12),
        ],
        appText(
          titulo,
          bold: true,
          color: DinixColors.textPrimary,
          fontSize: 26,
          textAlign: TextAlign.center,
        ),
        appSizedBox(height: 8),
        appText(
          subtitulo,
          color: DinixColors.textMuted,
          fontSize: AppFontSizes.small,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
