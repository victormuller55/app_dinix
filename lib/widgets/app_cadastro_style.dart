import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/widgets/seletor_data_nativo.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

const kCadastroValorMinimo = 0.01;
const kCadastroValorMaximo = 99999999.99;

void aplicarTextoValor(TextEditingController controller, double valor) {
  final texto = formataMoedaCampo(valor);
  if (controller.text == texto) return;
  controller.value = TextEditingValue(
    text: texto,
    selection: TextSelection.collapsed(offset: texto.length),
  );
}

void ajustarValorCampo(
  TextEditingController controller, {
  required double delta,
  double min = kCadastroValorMinimo,
  double max = kCadastroValorMaximo,
  double padrao = 0,
}) {
  final atual = parseValor(controller.text) ?? padrao;
  final novo = (atual + delta).clamp(min, max).toDouble();
  aplicarTextoValor(controller, novo);
}

/// Sem título quando a própria etapa já faz a pergunta.
Widget cadastroSecao(String? titulo, Widget child) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titulo != null) ...[
          appText(
            titulo,
            color: DinixColors.textMuted,
            fontSize: AppFontSizes.verySmall,
            bold: true,
          ),
          appSizedBox(height: 8),
        ],
        child,
      ],
    ),
  );
}

Widget cadastroBotaoSeletor({
  required String tituloVazio,
  required String? valor,
  required Widget? leading,
  required VoidCallback onTap,
  VoidCallback? onClear,
}) {
  final preenchido = valor != null && valor.isNotEmpty;
  return Material(
    color: DinixColors.surfaceElevated,
    borderRadius: BorderRadius.circular(AppRadius.card),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: preenchido ? DinixColors.primary : DinixColors.border,
            width: preenchido ? AppBorder.active : 1,
          ),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading,
              appSizedBox(width: AppSpacing.normal),
            ],
            Expanded(
              child: appText(
                preenchido ? valor : tituloVazio,
                bold: preenchido,
                color: preenchido
                    ? DinixColors.textPrimary
                    : DinixColors.textMuted,
                fontSize: AppFontSizes.small,
              ),
            ),
            if (preenchido && onClear != null)
              IconButton(
                onPressed: onClear,
                visualDensity: VisualDensity.compact,
                icon: Icon(Phosphor.x, color: DinixColors.textMuted, size: 18),
              )
            else
              Icon(Phosphor.caretDown, color: DinixColors.textMuted, size: 18),
          ],
        ),
      ),
    ),
  );
}

Widget cadastroBotaoStepper({
  required IconData icon,
  required VoidCallback onTap,
}) {
  return Material(
    color: DinixColors.surfaceElevated,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 56,
        height: 56,
        child: Icon(icon, color: DinixColors.primary, size: 28),
      ),
    ),
  );
}

String rotuloMesFinal(DateTime? mes) {
  if (mes == null) return 'Sem mês limite';
  return '${mes.month.toString().padLeft(2, '0')}/${mes.year}';
}

Widget cadastroCampoMesFinal({
  required DateTime? mes,
  required ValueChanged<DateTime?> onChanged,
}) {
  return Builder(
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cadastroSecao(
          'Mês final (opcional)',
          cadastroBotaoSeletor(
            tituloVazio: rotuloMesFinal(null),
            valor: mes == null ? null : rotuloMesFinal(mes),
            leading: Icon(Phosphor.calendarBlank, color: DinixColors.primary),
            onTap: () async {
              final agora = DateTime.now();
              final escolhido = await escolherDataNativa(
                context,
                inicial: mes ?? agora,
                primeira: DateTime(agora.year - 1),
                ultima: DateTime(agora.year + 20),
                titulo: 'Escolha o mês final',
              );
              if (escolhido == null) return;
              onChanged(DateTime(escolhido.year, escolhido.month, 1));
            },
            onClear: mes == null ? null : () => onChanged(null),
          ),
        ),
      ],
    ),
  );
}

Widget cadastroCampoInteiro({
  String? titulo,
  required int valor,
  required int min,
  required int max,
  required ValueChanged<int> onChanged,
  String Function(int)? rotulo,
}) {
  return cadastroSecao(
    titulo,
    Row(
      children: [
        cadastroBotaoStepper(
          icon: Phosphor.minus,
          onTap: () {
            if (valor <= min) return;
            onChanged(valor - 1);
          },
        ),
        Expanded(
          child: Center(
            child: appText(
              rotulo?.call(valor) ?? '$valor',
              bold: true,
              color: DinixColors.textPrimary,
              fontSize: AppFontSizes.big,
            ),
          ),
        ),
        cadastroBotaoStepper(
          icon: Phosphor.plus,
          onTap: () {
            if (valor >= max) return;
            onChanged(valor + 1);
          },
        ),
      ],
    ),
  );
}

Widget cadastroSwitch({
  required String titulo,
  required String? subtitulo,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: value,
      activeThumbColor: DinixColors.primary,
      title: appText(titulo, color: DinixColors.textPrimary),
      subtitle: subtitulo == null
          ? null
          : appText(
              subtitulo,
              color: DinixColors.textMuted,
              fontSize: AppFontSizes.verySmall,
            ),
      onChanged: onChanged,
    ),
  );
}
