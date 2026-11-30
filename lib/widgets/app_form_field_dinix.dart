import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;
import 'package:app_dinix/app_config/const/app_consts.dart';

class CampoDinix {
  final Widget formulario;
  final TextEditingController controller;

  const CampoDinix({required this.formulario, required this.controller});

  String get value => controller.text;
}

/// Campo de texto padrão dos formulários do app, no mesmo estilo do login:
/// caixa branca, borda cinza fina, cantos de 10, texto de dica dentro e
/// borda laranja só com o campo em foco.
AppFormField criarCampoDinix({
  required BuildContext context,
  required String hint,
  required IconData icon,
  TextInputType? textInputType,
  TextInputFormatter? textInputFormatter,
  String? Function(String?)? validator,
  ValueChanged<String>? onChange,
  int? maxLines,
  Widget? suffixIcon,
  VoidCallback? onTap,
  bool showKeyboard = true,
  bool? showContent,
}) {
  return _CampoFormDinix(
    context: context,
    hint: hint,
    icon: icon,
    textInputType: textInputType,
    textInputFormatter: textInputFormatter,
    validator: validator,
    onChange: onChange,
    maxLines: maxLines,
    suffixIcon: suffixIcon,
    onTap: onTap,
    showKeyboard: showKeyboard,
    showContent: showContent,
  );
}

/// Mantém o tipo [AppFormField] (usado em todas as telas), mas troca o
/// visual do pacote pelo campo do Dinix.
class _CampoFormDinix extends AppFormField {
  late final Widget _campo;

  _CampoFormDinix({
    required super.context,
    required String hint,
    required IconData icon,
    TextInputType? textInputType,
    TextInputFormatter? textInputFormatter,
    String? Function(String?)? validator,
    ValueChanged<String>? onChange,
    int? maxLines,
    Widget? suffixIcon,
    VoidCallback? onTap,
    bool showKeyboard = true,
    bool? showContent,
  }) : super(hint: hint) {
    final foco = FocusNode();
    if (!showKeyboard) foco.canRequestFocus = false;
    _campo = CampoTextoDinix(
      controller: controller,
      focusNode: foco,
      hint: hint,
      icon: icon,
      textInputType: textInputType,
      textInputFormatter: textInputFormatter,
      validator: validator,
      onChange: onChange,
      maxLines: maxLines,
      suffixIcon: suffixIcon,
      onTap: onTap,
      senha: showContent != null,
    );
  }

  @override
  Widget get formulario => _campo;
}

/// Bordas e cores compartilhadas pelos campos do app.
InputDecoration decoracaoCampoDinix({
  required String hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  OutlineInputBorder borda(Color cor, {double largura = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: cor, width: largura),
    );
  }

  final normal = borda(DinixColors.border);
  final ativa = borda(DinixColors.primary, largura: 1.5);
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: DinixColors.surfaceElevated,
    isDense: true,
    prefixIcon: prefixIcon,
    // Só o ícone dos campos comuns fica justo; prefixos de valor mantêm o tamanho padrão.
    prefixIconConstraints: prefixIcon is _IconeCampo
        ? const BoxConstraints(minWidth: 0, minHeight: 0)
        : null,
    suffixIcon: suffixIcon,
    border: normal,
    enabledBorder: normal,
    disabledBorder: normal,
    focusedBorder: ativa,
    errorBorder: borda(AppColors.red.withValues(alpha: 0.7)),
    focusedErrorBorder: borda(AppColors.red, largura: 1.5),
    hintStyle: TextStyle(
      fontFamily: AppFonts.family,
      fontSize: AppFontSizes.small,
      color: DinixColors.textMuted.withValues(alpha: 0.75),
    ),
    errorStyle: TextStyle(
      fontFamily: AppFonts.family,
      fontSize: 12,
      color: AppColors.red,
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
  );
}

class CampoTextoDinix extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final IconData? icon;
  final TextInputType? textInputType;
  final TextInputFormatter? textInputFormatter;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChange;
  final int? maxLines;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final bool senha;

  const CampoTextoDinix({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    this.icon,
    this.textInputType,
    this.textInputFormatter,
    this.validator,
    this.onChange,
    this.maxLines,
    this.suffixIcon,
    this.onTap,
    this.senha = false,
  });

  @override
  State<CampoTextoDinix> createState() => _CampoTextoDinixState();
}

class _CampoTextoDinixState extends State<CampoTextoDinix> {
  late bool _oculto = widget.senha;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        validator: widget.validator,
        onChanged: widget.onChange,
        onTap: widget.onTap,
        readOnly: widget.onTap != null,
        obscureText: widget.senha && _oculto,
        maxLines: widget.senha ? 1 : (widget.maxLines ?? 1),
        keyboardType: widget.textInputType ?? TextInputType.text,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: widget.textInputFormatter != null
            ? [widget.textInputFormatter!]
            : null,
        onEditingComplete: () => FocusScope.of(context).nextFocus(),
        cursorColor: DinixColors.primary,
        style: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: AppFontSizes.small,
          color: DinixColors.textPrimary,
        ),
        decoration: decoracaoCampoDinix(
          hint: widget.hint,
          prefixIcon: widget.icon == null
              ? null
              : _IconeCampo(widget.icon!, foco: widget.focusNode),
          suffixIcon: widget.senha
              ? IconButton(
                  onPressed: () => setState(() => _oculto = !_oculto),
                  icon: Icon(
                    _oculto ? Phosphor.eyeSlash : Phosphor.eye,
                    size: 20,
                    color: DinixColors.textMuted,
                  ),
                )
              : widget.suffixIcon,
        ),
      ),
    );
  }
}

CampoDinix criarCampoComPrefixoDinix({
  required BuildContext context,
  required String hint,
  required Widget prefixIcon,
  TextEditingController? controller,
  TextInputType? textInputType,
  TextInputFormatter? textInputFormatter,
  String? Function(String?)? validator,
  ValueChanged<String>? onChange,
  int? maxLines,
  Widget? suffixIcon,
  VoidCallback? onTap,
  bool showKeyboard = true,
}) {
  final fieldController = controller ?? TextEditingController();
  final focusNode = FocusNode();
  if (!showKeyboard) {
    focusNode.canRequestFocus = false;
  }

  return CampoDinix(
    controller: fieldController,
    formulario: CampoPrefixoDinix(
      controller: fieldController,
      focusNode: focusNode,
      hint: hint,
      prefixIcon: prefixIcon,
      textInputType: textInputType,
      textInputFormatter: textInputFormatter,
      validator: validator,
      onChange: onChange,
      maxLines: maxLines,
      suffixIcon: suffixIcon,
      onTap: onTap,
    ),
  );
}

class CampoPrefixoDinix extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final Widget prefixIcon;
  final TextInputType? textInputType;
  final TextInputFormatter? textInputFormatter;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChange;
  final int? maxLines;
  final Widget? suffixIcon;
  final VoidCallback? onTap;

  const CampoPrefixoDinix({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.prefixIcon,
    this.textInputType,
    this.textInputFormatter,
    this.validator,
    this.onChange,
    this.maxLines,
    this.suffixIcon,
    this.onTap,
  });

  @override
  State<CampoPrefixoDinix> createState() => _CampoPrefixoWidgetState();
}

class _CampoPrefixoWidgetState extends State<CampoPrefixoDinix> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        validator: widget.validator,
        onChanged: widget.onChange,
        onTap: widget.onTap,
        readOnly: widget.onTap != null,
        maxLines: widget.maxLines ?? 1,
        keyboardType: widget.textInputType ?? TextInputType.text,
        inputFormatters: widget.textInputFormatter != null
            ? [widget.textInputFormatter!]
            : null,
        cursorColor: DinixColors.primary,
        style: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: AppFontSizes.small,
          color: DinixColors.textPrimary,
        ),
        decoration: decoracaoCampoDinix(
          hint: widget.hint,
          prefixIcon: widget.prefixIcon,
          suffixIcon: widget.suffixIcon,
        ),
      ),
    );
  }
}

/// Ícone à esquerda do campo: cinza em repouso e laranja com o campo em foco.
class _IconeCampo extends StatelessWidget {
  final IconData icone;
  final FocusNode foco;

  const _IconeCampo(this.icone, {required this.foco});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 14, right: 10),
      child: ListenableBuilder(
        listenable: foco,
        builder: (context, _) => Icon(
          icone,
          size: 20,
          color: foco.hasFocus ? DinixColors.primary : DinixColors.textMuted,
        ),
      ),
    );
  }
}
