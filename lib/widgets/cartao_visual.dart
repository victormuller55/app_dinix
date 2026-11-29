import 'package:app_dinix/app_config/cartao_bandeiras.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/widgets/banco_icon.dart';
import 'package:app_dinix/widgets/logo_bandeira.dart';
import 'package:flutter/material.dart';

/// Número do cartão escondido: só os 4 últimos aparecem. Sem eles, tudo fica
/// com asterisco. American Express usa os blocos 4-6-5.
String numeroMascarado(CartaoCreditoModel cartao) {
  final finais = cartao.ultimosDigitos;
  final temFinais = finais != null && finais.length == 4;
  final amex = cartao.bandeira?.toUpperCase() == 'AMEX';
  if (amex) {
    return '**** ****** *${temFinais ? finais : '****'}';
  }
  return '**** **** **** ${temFinais ? finais : '****'}';
}

/// Cartão de crédito desenhado como o de plástico: cor do banco, chip,
/// bandeira, número mascarado e nome do titular. Nunca mostra o CVV.
class CartaoVisual extends StatelessWidget {
  final CartaoCreditoModel cartao;

  /// Nome impresso no cartão (o usuário da conta). Sem ele, usa o do cartão.
  final String? titular;
  final VoidCallback? onTap;

  const CartaoVisual({
    super.key,
    required this.cartao,
    this.titular,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final banco = bancoCatalogoDe(cartao.banco, fallback: cartao.nome);
    final gradiente =
        banco?.gradiente ??
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A2A2E), Color(0xFF0A0A0C)],
        );
    final bandeira = CartaoBandeiras.nome(cartao.bandeira);
    final nivel = CartaoNiveis.nome(cartao.nivel);
    final raio = BorderRadius.circular(AppRadius.card);

    return AspectRatio(
      // Proporção do cartão de verdade (85,6 x 54 mm).
      aspectRatio: 1.586,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradiente,
          borderRadius: raio,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: raio,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                // Brilho diagonal discreto, como o reflexo do plástico.
                Positioned(
                  right: -60,
                  top: -80,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _texto(
                              cartao.banco ?? cartao.nome ?? '',
                              tamanho: 15,
                              peso: FontWeight.w700,
                            ),
                          ),
                          if (nivel != null)
                            _texto(
                              nivel.toUpperCase(),
                              tamanho: 11,
                              peso: FontWeight.w700,
                              espaco: 1.6,
                              opacidade: 0.85,
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const _Chip(),
                      const Spacer(),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: _texto(
                          numeroMascarado(cartao),
                          tamanho: 20,
                          peso: FontWeight.w600,
                          espaco: 2.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: _texto(
                              _nomeImpresso().toUpperCase(),
                              tamanho: 12,
                              peso: FontWeight.w600,
                              espaco: 1.2,
                              opacidade: 0.9,
                            ),
                          ),
                          if (bandeira != null)
                            Semantics(
                              label: bandeira,
                              child: LogoBandeira(
                                codigo: cartao.bandeira,
                                altura: 28,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _nomeImpresso() {
    final nome = titular?.trim();
    if (nome != null && nome.isNotEmpty) return nome;
    return cartao.nome ?? '';
  }

  static Widget _texto(
    String texto, {
    required double tamanho,
    FontWeight peso = FontWeight.w400,
    double espaco = 0,
    double opacidade = 1,
    bool italico = false,
  }) {
    return Text(
      texto,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: tamanho,
        fontWeight: peso,
        letterSpacing: espaco,
        fontStyle: italico ? FontStyle.italic : FontStyle.normal,
        color: Colors.white.withValues(alpha: opacidade),
        shadows: [
          Shadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 4),
        ],
      ),
    );
  }
}

/// Chip dourado do cartão.
class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE8D28A), Color(0xFFC9A94F), Color(0xFFE3CB7C)],
        ),
      ),
      child: CustomPaint(painter: _LinhasChip()),
    );
  }
}

class _LinhasChip extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linha = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width / 3, 0),
      Offset(size.width / 3, size.height),
      linha,
    );
    canvas.drawLine(
      Offset(size.width * 2 / 3, 0),
      Offset(size.width * 2 / 3, size.height),
      linha,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      linha,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
