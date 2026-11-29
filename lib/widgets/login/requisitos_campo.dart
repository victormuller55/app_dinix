import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/widgets/fade_slide_in.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/functions/validators.dart' show validaEmail;

const _verde = Color(0xFF16A34A);
const _duracao = Duration(milliseconds: 280);

/// Uma regra que o campo precisa cumprir.
class RequisitoCampo {
  final String texto;
  final bool Function() atendido;

  const RequisitoCampo(this.texto, this.atendido);
}

/// Requisitos prontos, no mesmo critério dos validadores do app.
class RequisitosPadrao {
  RequisitosPadrao._();

  static List<RequisitoCampo> nome(TextEditingController c) => [
    RequisitoCampo('Pelo menos 3 letras', () => c.text.trim().length >= 3),
  ];

  static List<RequisitoCampo> email(TextEditingController c) => [
    RequisitoCampo('Contém @', () => c.text.contains('@')),
    RequisitoCampo(
      'Formato válido, como nome@email.com',
      () => validaEmail(c.text.trim()),
    ),
  ];

  static List<RequisitoCampo> senha(TextEditingController c) => [
    for (final regra in regrasSenhaSegura)
      RequisitoCampo(regra.texto, () => regra.ok(c.text)),
  ];

  static List<RequisitoCampo> confirmacao(
    TextEditingController senha,
    TextEditingController confirmar,
  ) => [
    RequisitoCampo(
      'As duas senhas são iguais',
      () => confirmar.text.isNotEmpty && confirmar.text == senha.text,
    ),
  ];
}

/// Lista de requisitos abaixo do formulário: cada item ganha um check
/// verde animado assim que o que foi digitado passa a cumpri-lo.
class RequisitosCampo extends StatelessWidget {
  final Listenable listenable;
  final List<RequisitoCampo> requisitos;

  const RequisitosCampo({
    super.key,
    required this.listenable,
    required this.requisitos,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ListenableBuilder(
        listenable: listenable,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < requisitos.length; i++)
              FadeSlideIn(
                index: i,
                child: _ItemRequisito(
                  texto: requisitos[i].texto,
                  ok: requisitos[i].atendido(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ItemRequisito extends StatelessWidget {
  final String texto;
  final bool ok;

  const _ItemRequisito({required this.texto, required this.ok});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          AnimatedContainer(
            duration: _duracao,
            curve: Curves.easeOutBack,
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ok ? _verde : Colors.transparent,
              border: Border.all(
                color: ok ? _verde : CoresFormClaro.borda,
                width: 1.6,
              ),
            ),
            child: AnimatedSwitcher(
              duration: _duracao,
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                ),
                child: child,
              ),
              child: ok
                  ? const Icon(
                      Icons.check_rounded,
                      key: ValueKey(true),
                      size: 14,
                      color: Colors.white,
                    )
                  : const SizedBox.shrink(key: ValueKey(false)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: _duracao,
              style: TextStyle(
                fontFamily: AppFonts.family,
                fontSize: AppFontSizes.verySmall,
                color: ok ? CoresFormClaro.texto : CoresFormClaro.apagado,
                fontWeight: ok ? FontWeight.w600 : FontWeight.w400,
              ),
              child: Text(texto),
            ),
          ),
        ],
      ),
    );
  }
}
