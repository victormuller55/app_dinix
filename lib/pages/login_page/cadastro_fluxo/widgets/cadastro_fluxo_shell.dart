import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/pages/login_page/cadastro_fluxo/cadastro_fluxo_passo.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:app_dinix/widgets/app_elevated_button.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:app_dinix/widgets/login/auth_layout.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters, appTextButton;

class CadastroFluxoShell extends StatelessWidget {
  final CadastroFluxoPasso passo;
  final Widget child;
  final String botaoTitulo;
  final VoidCallback onContinuar;
  final VoidCallback onVoltar;
  final VoidCallback? onPular;
  final bool carregando;

  /// Define para que lado a etapa desliza.
  final bool avancando;

  const CadastroFluxoShell({
    super.key,
    required this.passo,
    required this.child,
    required this.botaoTitulo,
    required this.onContinuar,
    required this.onVoltar,
    required this.avancando,
    this.onPular,
    this.carregando = false,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: passo.anterior == null,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) onVoltar();
      },
      child: AuthTelaEtapas(
        onVoltar: onVoltar,
        titulo: passo.titulo,
        subtitulo: passo.subtitulo,
        etapaAtual: passo.indice,
        totalEtapas: CadastroFluxoPasso.values.length,
        acaoTopo: AuthAcaoTopo(
          texto: 'Já tem conta?',
          botao: 'Entrar',
          onTap: () => Navigator.of(context).pop(),
        ),
        corpo: TransicaoEtapas(
          chave: passo,
          avancando: avancando,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: child,
          ),
        ),
        rodape: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onPular != null) ...[
              appTextButton(
                text: 'Pular por agora',
                color: CoresFormClaro.apagado,
                onTap: () => onPular!(),
              ),
              appSizedBox(height: AppSpacing.small),
            ],
            carregando
                ? Center(child: appLoadingDinix(size: 22))
                : AuthBotaoDegrade(titulo: botaoTitulo, onTap: onContinuar),
          ],
        ),
      ),
    );
  }
}
