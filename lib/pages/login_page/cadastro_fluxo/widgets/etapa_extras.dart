import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:flutter/material.dart';

/// Dica discreta, com ícone laranja, para tirar dúvidas da etapa.
class EtapaDica extends StatelessWidget {
  final String texto;
  final IconData icone;

  const EtapaDica({
    super.key,
    required this.texto,
    this.icone = Phosphor.lightbulb,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DinixColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: DinixColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 13,
                height: 1.4,
                color: CoresFormClaro.rotulo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Total que acompanha o que é digitado, com o número animado.
class EtapaTotal extends StatelessWidget {
  final String titulo;
  final String legenda;
  final double valor;

  const EtapaTotal({
    super.key,
    required this.titulo,
    required this.legenda,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: CoresFormClaro.fundo,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CoresFormClaro.borda),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: DinixColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Phosphor.wallet, color: DinixColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 13,
                    color: CoresFormClaro.apagado,
                  ),
                ),
                const SizedBox(height: 2),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: valor),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => Text(
                    formataMoeda(v),
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: CoresFormClaro.texto,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  legenda,
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12,
                    color: CoresFormClaro.dica,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lista de vantagens da etapa, cada uma com ícone laranja.
class EtapaBeneficios extends StatelessWidget {
  final String titulo;
  final List<({IconData icone, String titulo, String texto})> itens;

  const EtapaBeneficios({super.key, required this.titulo, required this.itens});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: CoresFormClaro.texto,
          ),
        ),
        const SizedBox(height: 12),
        for (final item in itens)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: DinixColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icone, color: DinixColors.primary, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.titulo,
                        style: const TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: CoresFormClaro.texto,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.texto,
                        style: const TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 12,
                          height: 1.35,
                          color: CoresFormClaro.apagado,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
