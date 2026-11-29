import 'package:app_dinix/app_config/const/app_api_config.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/abrir_url.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PoliticaPrivacidadeAceite extends StatefulWidget {
  final bool aceito;
  final ValueChanged<bool> onChanged;
  final Color? corTexto;

  const PoliticaPrivacidadeAceite({
    super.key,
    required this.aceito,
    required this.onChanged,
    this.corTexto,
  });

  @override
  State<PoliticaPrivacidadeAceite> createState() =>
      _PoliticaPrivacidadeAceiteState();
}

class _PoliticaPrivacidadeAceiteState extends State<PoliticaPrivacidadeAceite> {
  late final TapGestureRecognizer _linkRecognizer;

  @override
  void initState() {
    super.initState();
    _linkRecognizer = TapGestureRecognizer()..onTap = _abrirPolitica;
  }

  Future<void> _abrirPolitica() {
    return abrirUrlExterna(AppApiConfig.privacyPolicyUrl);
  }

  @override
  void dispose() {
    _linkRecognizer.dispose();
    super.dispose();
  }

  void _alternar() {
    HapticFeedback.selectionClick();
    widget.onChanged(!widget.aceito);
  }

  @override
  Widget build(BuildContext context) {
    // Caixa de 20px colada na borda esquerda e texto a 10px dela, no mesmo
    // alinhamento dos campos e da lista de requisitos.
    return InkWell(
      onTap: _alternar,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: widget.aceito,
                onChanged: (_) => _alternar(),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: const VisualDensity(
                  horizontal: VisualDensity.minimumDensity,
                  vertical: VisualDensity.minimumDensity,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                activeColor: DinixColors.primary,
                checkColor: DinixColors.onPrimary,
                side: BorderSide(
                  color: widget.corTexto ?? DinixColors.textMuted,
                  width: 1.6,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: TextStyle(
                    color: widget.corTexto ?? DinixColors.textMuted,
                    fontSize: AppFontSizes.verySmall,
                    fontFamily: AppFonts.family,
                    height: 1.35,
                  ),
                  children: [
                    const TextSpan(text: 'Li e aceito a '),
                    TextSpan(
                      text: 'Política de Privacidade',
                      style: TextStyle(
                        color: DinixColors.primary,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: DinixColors.primary,
                      ),
                      recognizer: _linkRecognizer,
                    ),
                    const TextSpan(text: ' do Dinix.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
