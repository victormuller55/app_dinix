import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:app_dinix/widgets/login/requisitos_campo.dart';
import 'package:app_dinix/widgets/reenviar_codigo_botao.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Etapa do código de verificação: um único campo, no estilo dos demais.
class PassoCodigoConteudo extends StatefulWidget {
  final String email;
  final String valorInicial;
  final ValueChanged<String> onChanged;
  final Future<void> Function()? onReenviar;

  const PassoCodigoConteudo({
    super.key,
    required this.email,
    required this.valorInicial,
    required this.onChanged,
    this.onReenviar,
  });

  @override
  State<PassoCodigoConteudo> createState() => _PassoCodigoConteudoState();
}

class _PassoCodigoConteudoState extends State<PassoCodigoConteudo> {
  late final TextEditingController _controller;
  final FocusNode _foco = FocusNode();
  bool _focado = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.valorInicial);
    _foco.addListener(() => setState(() => _focado = _foco.hasFocus));
  }

  @override
  void didUpdateWidget(covariant PassoCodigoConteudo oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reenvio limpa o código na tela de recuperação de senha.
    if (widget.valorInicial != oldWidget.valorInicial &&
        widget.valorInicial != _controller.text) {
      _controller.text = widget.valorInicial;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _foco.dispose();
    super.dispose();
  }

  OutlineInputBorder _borda(Color cor, {double largura = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: cor, width: largura),
    );
  }

  @override
  Widget build(BuildContext context) {
    final borda = _focado
        ? _borda(DinixColors.primary, largura: 1.5)
        : _borda(CoresFormClaro.borda);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: AppFontSizes.verySmall,
              color: CoresFormClaro.apagado,
            ),
            children: [
              const TextSpan(text: 'Enviamos para '),
              TextSpan(
                text: widget.email,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: CoresFormClaro.texto,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          focusNode: _foco,
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.oneTimeCode],
          textAlign: TextAlign.center,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: widget.onChanged,
          cursorColor: DinixColors.primary,
          style: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: 10,
            color: CoresFormClaro.texto,
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: '000000',
            hintStyle: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: 10,
              color: CoresFormClaro.borda,
            ),
            filled: true,
            fillColor: CoresFormClaro.campo,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: borda,
            enabledBorder: borda,
            focusedBorder: borda,
          ),
        ),
        RequisitosCampo(
          listenable: _controller,
          requisitos: [
            RequisitoCampo('6 dígitos', () => _controller.text.length == 6),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'O código expira em 3 horas. Não chegou? Confira a caixa de spam '
          'ou peça um novo a cada 5 minutos.',
          style: TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 12,
            height: 1.4,
            color: CoresFormClaro.apagado,
          ),
        ),
        if (widget.onReenviar != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: ReenviarCodigoBotao(onReenviar: widget.onReenviar!),
          ),
        ],
      ],
    );
  }
}
