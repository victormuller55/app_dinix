import 'package:flutter/material.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing;

/// Borda discreta dos campos em repouso: some no card, aparece no foco.
Color get corBordaCampoDinix => DinixColors.textMuted.withValues(alpha: 0.14);

/// Cores fixas dos formulários sobre fundo branco (login).
class CoresFormClaro {
  CoresFormClaro._();
  static const fundo = Colors.white;
  static const campo = Color(0xFFFFFFFF);
  static const texto = Color(0xFF111827);
  static const rotulo = Color(0xFF374151);
  static const apagado = Color(0xFF6B7280);
  static const dica = Color(0xFF9CA3AF);
  static const borda = Color(0xFFE5E7EB);
  static const cartao = Color(0xFFF5F6F8);
}

class LoginFormField {
  final TextEditingController controller = TextEditingController();
  late final FocusNode focusNode;
  late final Widget formulario;

  LoginFormField({
    required String hint,
    String? label,
    Color? fundo,
    bool claro = false,
    double? width,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    focusNode = FocusNode();
    formulario = _LoginFormFieldWidget(
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      label: label,
      fundo: fundo,
      claro: claro,
      width: width,
      icon: icon,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      validator: validator,
    );
  }

  String get value => controller.text;
}

class _LoginFormFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final String? label;
  final Color? fundo;
  final bool claro;
  final double? width;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;

  const _LoginFormFieldWidget({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.label,
    required this.fundo,
    required this.claro,
    required this.width,
    required this.icon,
    required this.obscureText,
    required this.keyboardType,
    required this.textInputAction,
    required this.textCapitalization,
    required this.validator,
  });

  @override
  State<_LoginFormFieldWidget> createState() => _LoginFormFieldWidgetState();
}

class _LoginFormFieldWidgetState extends State<_LoginFormFieldWidget> {
  bool _focused = false;
  bool _hover = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
    widget.focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() => _focused = widget.focusNode.hasFocus);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  Color get _iconColor =>
      _focused ? DinixColors.primary : DinixColors.textMuted;

  Color get _borderColor {
    if (_focused) return DinixColors.primary;
    if (_hover) return DinixColors.primary.withValues(alpha: 0.45);
    return widget.claro ? CoresFormClaro.borda : corBordaCampoDinix;
  }

  InputBorder _border(Color color, {double width = 1}) {
    if (widget.claro) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: width),
      );
    }
    return CaixaInputBorder(
      borderSide: BorderSide(color: color, width: width),
    );
  }

  /// Campo claro: rótulo acima da caixa branca, ícone à esquerda.
  Widget _campoClaro() {
    final border = _border(_borderColor, width: _focused ? 1.5 : 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: appText(
              widget.label!,
              color: CoresFormClaro.rotulo,
              fontSize: 13,
            ),
          ),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          validator: widget.validator,
          obscureText: widget.obscureText ? _obscure : false,
          keyboardType:
              widget.keyboardType ??
              (widget.obscureText
                  ? TextInputType.visiblePassword
                  : TextInputType.emailAddress),
          textInputAction:
              widget.textInputAction ??
              (widget.obscureText
                  ? TextInputAction.done
                  : TextInputAction.next),
          textCapitalization: widget.textCapitalization,
          style: TextStyle(
            fontFamily: AppFonts.family,
            fontSize: AppFontSizes.small,
            color: CoresFormClaro.texto,
          ),
          cursorColor: DinixColors.primary,
          decoration: InputDecoration(
            hintText: widget.hint,
            filled: true,
            fillColor: CoresFormClaro.campo,
            isDense: true,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 14, right: 10),
              child: Icon(widget.icon, size: 20, color: _iconColor),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
            suffixIcon: widget.obscureText
                ? IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure ? Phosphor.eyeSlash : Phosphor.eye,
                      size: 20,
                      color: CoresFormClaro.dica,
                    ),
                  )
                : null,
            border: border,
            enabledBorder: border,
            focusedBorder: border,
            errorBorder: _border(AppColors.red.withValues(alpha: 0.7)),
            focusedErrorBorder: _border(AppColors.red, width: 1.5),
            hintStyle: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: AppFontSizes.small,
              color: CoresFormClaro.dica,
            ),
            errorStyle: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 12,
              color: AppColors.red,
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 15,
              horizontal: 14,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.claro) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: SizedBox(
          width: widget.width ?? double.infinity,
          child: _campoClaro(),
        ),
      );
    }

    final fundo = widget.fundo ?? DinixColors.surfaceElevated;
    final border = _border(_borderColor, width: _focused ? 1.5 : 1);
    final comRotulo = widget.label != null;

    final campo = TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      validator: widget.validator,
      obscureText: widget.obscureText ? _obscure : false,
      keyboardType:
          widget.keyboardType ??
          (widget.obscureText
              ? TextInputType.visiblePassword
              : TextInputType.emailAddress),
      textInputAction:
          widget.textInputAction ??
          (widget.obscureText ? TextInputAction.done : TextInputAction.next),
      textCapitalization: widget.textCapitalization,
      style: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.small,
        color: DinixColors.textPrimary,
      ),
      cursorColor: DinixColors.primary,
      decoration: InputDecoration(
        // Com rótulo, ele fica pequeno no alto da caixa e o valor logo abaixo.
        labelText: widget.label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 13,
          color: DinixColors.textMuted,
        ),
        floatingLabelStyle: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 13,
          color: _focused ? DinixColors.primary : DinixColors.textMuted,
        ),
        hintText: widget.hint,
        filled: true,
        fillColor: _focused
            ? Color.lerp(fundo, DinixColors.primary, 0.05)
            : fundo,
        prefixIcon: comRotulo
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 14, right: 10),
                child: Icon(widget.icon, color: _iconColor, size: 20),
              ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: widget.obscureText
            ? IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure ? Phosphor.eyeSlash : Phosphor.eye,
                  size: 20,
                  color: _focused ? DinixColors.primary : DinixColors.textMuted,
                ),
              )
            : null,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: _border(AppColors.red.withValues(alpha: 0.7)),
        focusedErrorBorder: _border(AppColors.red, width: 1.5),
        hintStyle: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: AppFontSizes.verySmall,
          color: DinixColors.textMuted.withValues(alpha: 0.7),
        ),
        errorStyle: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 12,
          color: AppColors.red,
        ),
        contentPadding: comRotulo
            ? const EdgeInsets.fromLTRB(18, 14, 16, 14)
            : const EdgeInsets.symmetric(vertical: 17, horizontal: 16),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: SizedBox(width: widget.width ?? double.infinity, child: campo),
      ),
    );
  }
}

/// Caixa arredondada inteira, mas com o rótulo flutuando dentro dela
/// (como num campo preenchido) em vez de cortar a borda de cima.
class CaixaInputBorder extends InputBorder {
  final BorderRadius borderRadius;

  const CaixaInputBorder({
    super.borderSide = const BorderSide(),
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
  });

  @override
  bool get isOutline => false;

  @override
  CaixaInputBorder copyWith({BorderSide? borderSide}) => CaixaInputBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius,
  );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderSide.width);

  @override
  CaixaInputBorder scale(double t) => CaixaInputBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(borderRadius.toRRect(rect).deflate(borderSide.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(borderRadius.toRRect(rect));

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none) return;
    canvas.drawRRect(
      borderRadius.toRRect(rect).deflate(borderSide.width / 2),
      borderSide.toPaint(),
    );
  }
}
