import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:app_dinix/widgets/login/requisitos_campo.dart';
import 'package:flutter/material.dart';
import 'package:app_dinix/app_config/const/phosphor_icons.dart';

class PassoNomeConteudo extends StatefulWidget {
  final String valorInicial;
  final GlobalKey<FormState> formKey;

  const PassoNomeConteudo({
    super.key,
    required this.valorInicial,
    required this.formKey,
  });

  @override
  State<PassoNomeConteudo> createState() => PassoNomeConteudoState();
}

class PassoNomeConteudoState extends State<PassoNomeConteudo> {
  late final LoginFormField _campo;

  @override
  void initState() {
    super.initState();
    _campo = LoginFormField(
      hint: 'Seu nome',
      claro: true,
      icon: Phosphor.user,
      keyboardType: TextInputType.name,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      validator: validateNome,
    );
    _campo.controller.text = widget.valorInicial;
  }

  String get valor => _campo.value.trim();

  bool validar() {
    return widget.formKey.currentState?.validate() ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        children: [
          _campo.formulario,
          RequisitosCampo(
            listenable: _campo.controller,
            requisitos: RequisitosPadrao.nome(_campo.controller),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _campo.controller.dispose();
    _campo.focusNode.dispose();
    super.dispose();
  }
}
