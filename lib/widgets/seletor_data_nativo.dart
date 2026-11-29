import 'package:app_dinix/app_config/app_platform.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('app_dinix/native_ui');

String _paraIso(DateTime data) {
  final mes = data.month.toString().padLeft(2, '0');
  final dia = data.day.toString().padLeft(2, '0');
  return '${data.year.toString().padLeft(4, '0')}-$mes-$dia';
}

/// [inicial] dentro do intervalo: os seletores não abrem fora dele.
DateTime dataNoIntervalo(DateTime inicial, DateTime primeira, DateTime ultima) {
  if (inicial.isBefore(primeira)) return primeira;
  if (inicial.isAfter(ultima)) return ultima;
  return inicial;
}

/// Abre o seletor de data do sistema (iOS ou Android). Nulo se cancelar. Fora
/// deles, como nos testes, usa o seletor do Flutter.
Future<DateTime?> escolherDataNativa(
  BuildContext context, {
  required DateTime inicial,
  required DateTime primeira,
  required DateTime ultima,
  String titulo = 'Escolher data',
}) async {
  final data = dataNoIntervalo(inicial, primeira, ultima);
  if (!isIOSPlatform && !isAndroidPlatform) {
    return showDatePicker(
      context: context,
      initialDate: data,
      firstDate: primeira,
      lastDate: ultima,
      helpText: titulo,
    );
  }

  final escolhida = await _channel.invokeMethod<String>('showDatePicker', {
    'initial': _paraIso(data),
    'first': _paraIso(primeira),
    'last': _paraIso(ultima),
    'title': titulo,
    'dark': Theme.of(context).brightness == Brightness.dark,
  });
  return escolhida == null ? null : DateTime.parse(escolhida);
}
