import 'package:app_dinix/app_config/app_platform.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Loading nativo: Cupertino no iOS, Material no Android.
Widget appLoadingDinix({Color? color, double? size}) {
  final dimension = size ?? 28.0;
  final Widget indicator;
  if (isIOSPlatform) {
    indicator = CupertinoActivityIndicator(
      color: _corSpinner,
      radius: (dimension / 2).clamp(8, 14),
    );
  } else {
    indicator = SizedBox(
      width: dimension,
      height: dimension,
      child: CircularProgressIndicator(
        strokeWidth: dimension <= 20 ? 2 : 2.6,
        color: _corSpinner,
      ),
    );
  }

  if (size != null) return indicator;

  return ColoredBox(
    color: color ?? DinixColors.background,
    child: Center(child: indicator),
  );
}

/// Branco sobre o tema escuro, laranja sobre o claro.
Color get _corSpinner => DinixColors.background.computeLuminance() > 0.5
    ? DinixColors.primary
    : Colors.white;
