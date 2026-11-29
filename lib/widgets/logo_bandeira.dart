import 'package:flutter/material.dart';

/// Logo da bandeira do cartão, desenhada em código (sem arquivo de imagem),
/// para ficar nítida em qualquer tamanho. [altura] é a altura da marca.
class LogoBandeira extends StatelessWidget {
  /// Código salvo na API: VISA, MASTERCARD, ELO, AMEX ou HIPERCARD.
  final String? codigo;
  final double altura;

  const LogoBandeira({super.key, required this.codigo, this.altura = 26});

  @override
  Widget build(BuildContext context) {
    return switch (codigo?.toUpperCase()) {
      'VISA' => _Visa(altura: altura),
      'MASTERCARD' => _Mastercard(altura: altura),
      'ELO' => _Elo(altura: altura),
      'AMEX' => _Amex(altura: altura),
      'HIPERCARD' => _Hipercard(altura: altura),
      _ => const SizedBox.shrink(),
    };
  }
}

/// Texto da marca com uma sombra leve, para ler sobre qualquer cor de banco.
TextStyle _estiloMarca({
  required double tamanho,
  Color cor = Colors.white,
  FontWeight peso = FontWeight.w900,
  bool italico = false,
  double espaco = 0,
}) {
  return TextStyle(
    fontSize: tamanho,
    fontWeight: peso,
    fontStyle: italico ? FontStyle.italic : FontStyle.normal,
    letterSpacing: espaco,
    height: 1,
    color: cor,
    shadows: [
      Shadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 4),
    ],
  );
}

/// Visa: a palavra em itálico bem pesado, branca como nos cartões.
class _Visa extends StatelessWidget {
  final double altura;

  const _Visa({required this.altura});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: altura,
      child: Center(
        child: Text(
          'VISA',
          style: _estiloMarca(
            tamanho: altura * 0.82,
            italico: true,
            espaco: altura * 0.02,
          ),
        ),
      ),
    );
  }
}

/// Mastercard: os dois círculos, vermelho e amarelo, com o laranja no meio.
class _Mastercard extends StatelessWidget {
  final double altura;

  const _Mastercard({required this.altura});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: altura * 1.62,
      height: altura,
      child: CustomPaint(painter: _CirculosMastercard()),
    );
  }
}

class _CirculosMastercard extends CustomPainter {
  static const _vermelho = Color(0xFFEB001B);
  static const _amarelo = Color(0xFFF79E1B);
  static const _laranja = Color(0xFFFF5F00);

  @override
  void paint(Canvas canvas, Size size) {
    final raio = size.height / 2;
    final esquerda = Offset(raio, raio);
    final direita = Offset(size.width - raio, raio);

    canvas.drawCircle(esquerda, raio, Paint()..color = _vermelho);
    canvas.drawCircle(direita, raio, Paint()..color = _amarelo);

    // A parte em comum dos dois círculos fica laranja.
    final comum = Path.combine(
      PathOperation.intersect,
      Path()..addOval(Rect.fromCircle(center: esquerda, radius: raio)),
      Path()..addOval(Rect.fromCircle(center: direita, radius: raio)),
    );
    canvas.drawPath(comum, Paint()..color = _laranja);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Elo: a palavra em minúsculas com os três pontos coloridos da marca.
class _Elo extends StatelessWidget {
  final double altura;

  const _Elo({required this.altura});

  @override
  Widget build(BuildContext context) {
    final ponto = altura * 0.22;
    Widget bolinha(Color cor) => Container(
      width: ponto,
      height: ponto,
      margin: EdgeInsets.symmetric(vertical: ponto * 0.12),
      decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
    );
    return SizedBox(
      height: altura,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              bolinha(const Color(0xFFFFCB05)),
              bolinha(const Color(0xFF00A4E0)),
              bolinha(const Color(0xFFEF4123)),
            ],
          ),
          SizedBox(width: altura * 0.14),
          Text('elo', style: _estiloMarca(tamanho: altura * 0.92)),
        ],
      ),
    );
  }
}

/// American Express: caixa azul com AMERICAN EXPRESS em duas linhas.
class _Amex extends StatelessWidget {
  final double altura;

  const _Amex({required this.altura});

  @override
  Widget build(BuildContext context) {
    final texto = _estiloMarca(
      tamanho: altura * 0.3,
      espaco: altura * 0.02,
    ).copyWith(shadows: const []);
    return Container(
      height: altura,
      padding: EdgeInsets.symmetric(horizontal: altura * 0.18),
      decoration: BoxDecoration(
        color: const Color(0xFF2E77BC),
        borderRadius: BorderRadius.circular(altura * 0.12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('AMERICAN', style: texto),
          SizedBox(height: altura * 0.06),
          Text('EXPRESS', style: texto),
        ],
      ),
    );
  }
}

/// Hipercard: caixa vermelha com o nome em branco.
class _Hipercard extends StatelessWidget {
  final double altura;

  const _Hipercard({required this.altura});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: altura,
      padding: EdgeInsets.symmetric(horizontal: altura * 0.28),
      decoration: BoxDecoration(
        color: const Color(0xFFB3131B),
        borderRadius: BorderRadius.circular(altura * 0.2),
      ),
      alignment: Alignment.center,
      child: Text(
        'Hipercard',
        style: _estiloMarca(
          tamanho: altura * 0.46,
          peso: FontWeight.w800,
          italico: true,
        ).copyWith(shadows: const []),
      ),
    );
  }
}
