import 'dart:math' as math;

import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:flutter/material.dart';

/// Linha "ou" separando o login por e-mail do login social.
class DivisorOu extends StatelessWidget {
  const DivisorOu({super.key});

  @override
  Widget build(BuildContext context) {
    const linha = Expanded(
      child: Divider(color: CoresFormClaro.borda, height: 1),
    );
    return Row(
      children: [
        linha,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'ou',
            style: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 13,
              color: CoresFormClaro.apagado,
            ),
          ),
        ),
        linha,
      ],
    );
  }
}

/// Botão "Continuar com a Apple": preto com a maçã, como a Apple pede.
class BotaoApple extends StatelessWidget {
  final VoidCallback onTap;
  const BotaoApple({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _BotaoSocial(
      titulo: 'Continuar com a Apple',
      fundo: Colors.black,
      corTexto: Colors.white,
      icone: const Icon(Icons.apple, size: 24, color: Colors.white),
      onTap: onTap,
    );
  }
}

/// Botão "Continuar com o Google": branco com borda e o "G" colorido.
class BotaoGoogle extends StatelessWidget {
  final VoidCallback onTap;
  const BotaoGoogle({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _BotaoSocial(
      titulo: 'Continuar com o Google',
      fundo: Colors.white,
      corTexto: CoresFormClaro.texto,
      borda: CoresFormClaro.borda,
      icone: const SizedBox(
        width: 20,
        height: 20,
        child: CustomPaint(painter: _LogoGoogle()),
      ),
      onTap: onTap,
    );
  }
}

class _BotaoSocial extends StatelessWidget {
  final String titulo;
  final Color fundo;
  final Color corTexto;
  final Color? borda;
  final Widget icone;
  final VoidCallback onTap;

  const _BotaoSocial({
    required this.titulo,
    required this.fundo,
    required this.corTexto,
    required this.icone,
    required this.onTap,
    this.borda,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(14);
    return Material(
      color: fundo,
      shape: RoundedRectangleBorder(
        borderRadius: raio,
        side: borda == null ? BorderSide.none : BorderSide(color: borda!),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 54,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icone,
              const SizedBox(width: 10),
              Text(
                titulo,
                style: TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: corTexto,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "G" do Google em quatro cores, desenhado em arcos.
class _LogoGoogle extends CustomPainter {
  const _LogoGoogle();

  static const _azul = Color(0xFF4285F4);
  static const _verde = Color(0xFF34A853);
  static const _amarelo = Color(0xFFFBBC05);
  static const _vermelho = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.min(size.width, size.height);
    final espessura = lado * 0.2;
    final centro = Offset(size.width / 2, size.height / 2);
    final raio = (lado - espessura) / 2;
    final area = Rect.fromCircle(center: centro, radius: raio);

    Paint tinta(Color cor) => Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = espessura;

    double graus(double g) => g * math.pi / 180;

    // Ângulos no sentido horário a partir das 3 horas.
    canvas.drawArc(area, graus(-40), graus(-95), false, tinta(_vermelho));
    canvas.drawArc(area, graus(-135), graus(-90), false, tinta(_amarelo));
    canvas.drawArc(area, graus(135), graus(-90), false, tinta(_verde));
    canvas.drawArc(area, graus(45), graus(-45), false, tinta(_azul));

    // Barra horizontal do G, saindo do centro até a borda direita.
    canvas.drawRect(
      Rect.fromLTRB(
        centro.dx,
        centro.dy - espessura / 2,
        centro.dx + raio + espessura / 2,
        centro.dy + espessura / 2,
      ),
      Paint()..color = _azul,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
