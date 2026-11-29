import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:app_dinix/widgets/app_logo.dart';
import 'package:app_dinix/widgets/login/auth_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing;

const _corApagada = Color(0xFF9CA3AF);

/// Barras do sistema sobre o fundo preto: ícones claros em cima e embaixo.
const _overlayPreto = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: kAuthTopoPreto,
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarDividerColor: kAuthTopoPreto,
);

/// Tela de espera da autenticação/biometria: fundo preto com a grade das
/// telas de acesso, logo no centro e loading laranja abaixo.
Widget appBiometriaLockScreen({
  String? mensagem,
  VoidCallback? onTentarNovamente,
  VoidCallback? onUsarSenha,
}) {
  return AnnotatedRegion<SystemUiOverlayStyle>(
    value: _overlayPreto,
    child: Scaffold(
      backgroundColor: kAuthTopoPreto,
      body: AuthFundoGrade(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  appLogoDinix(height: 72, showTagline: true),
                  appSizedBox(height: AppSpacing.giant),
                  appLoadingDinix(size: 28, color: DinixColors.primary),
                  if (mensagem != null && mensagem.isNotEmpty) ...[
                    appSizedBox(height: AppSpacing.big),
                    appText(
                      mensagem,
                      color: _corApagada,
                      fontSize: AppFontSizes.verySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (onTentarNovamente != null || onUsarSenha != null) ...[
                    appSizedBox(height: AppSpacing.big),
                    if (onTentarNovamente != null)
                      TextButton(
                        onPressed: onTentarNovamente,
                        child: appText(
                          'Tentar novamente',
                          color: DinixColors.primary,
                          bold: true,
                        ),
                      ),
                    if (onUsarSenha != null)
                      TextButton(
                        onPressed: onUsarSenha,
                        child: appText('Entrar com senha', color: _corApagada),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
