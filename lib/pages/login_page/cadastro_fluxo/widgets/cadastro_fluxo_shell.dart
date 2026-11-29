import 'package:app_dinix/app_config/app_theme.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/pages/login_page/cadastro_fluxo/cadastro_fluxo_passo.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:app_dinix/widgets/app_elevated_button.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: kAppSystemUiOverlay,
        child: Scaffold(
          backgroundColor: DinixColors.background,
          appBar: AppBar(
            backgroundColor: DinixColors.appBar,
            elevation: 0,
            leading: IconButton(
              onPressed: onVoltar,
              icon: Icon(Phosphor.arrowLeft, color: DinixColors.onAppBar),
            ),
            title: appText(
              'CADASTRO',
              color: DinixColors.onAppBar,
              fontSize: AppFontSizes.verySmall,
              bold: true,
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                ProgressoEtapas(
                  atual: passo.indice + 1,
                  total: CadastroFluxoPasso.values.length,
                ),
                Expanded(
                  child: TransicaoEtapas(
                    chave: passo,
                    avancando: avancando,
                    child: ConteudoEtapa(
                      titulo: passo.titulo,
                      explicacao: passo.subtitulo,
                      child: child,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  decoration: BoxDecoration(
                    color: DinixColors.background,
                    border: Border(top: BorderSide(color: corBordaEtapa)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (onPular != null) ...[
                        appTextButton(
                          text: 'Pular por agora',
                          color: DinixColors.textMuted,
                          onTap: () => onPular!(),
                        ),
                        appSizedBox(height: AppSpacing.small),
                      ],
                      carregando
                          ? Center(child: appLoadingDinix(size: 22))
                          : appElevatedButtonDinix(
                              title: botaoTitulo,
                              onTap: onContinuar,
                              height: 52,
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
