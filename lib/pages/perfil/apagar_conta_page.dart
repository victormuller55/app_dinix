import 'package:app_dinix/app_config/app_auth.dart';
import 'package:app_dinix/widgets/dinix_scaffold.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/form_validation.dart';
import 'package:app_dinix/function/service/session_expired.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/pages/login_page/entrar_page.dart';
import 'package:app_dinix/pages/perfil/perfil_service.dart';
import 'package:app_dinix/widgets/app_confirm_dialog.dart';
import 'package:app_dinix/widgets/app_elevated_button.dart';
import 'package:app_dinix/widgets/app_form_field_dinix.dart';
import 'package:app_dinix/widgets/app_form_hint_banner.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

class ApagarContaPage extends StatefulWidget {
  const ApagarContaPage({super.key});

  @override
  State<ApagarContaPage> createState() => _ApagarContaPageState();
}

class _ApagarContaPageState extends State<ApagarContaPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final AppFormField _senhaForm;
  bool _carregando = false;

  /// Conta do Google/Apple não tem senha própria: só confirma no diálogo.
  bool _semSenha = false;

  @override
  void initState() {
    super.initState();
    _senhaForm = criarCampoDinix(
      context: context,
      hint: 'Senha atual',
      icon: Phosphor.lockKey,
      showContent: false,
      validator: validateSenhaLogin,
    );
    getUsuarioLogado().then((usuario) {
      if (mounted && (usuario?.loginSocial ?? false)) {
        setState(() => _semSenha = true);
      }
    });
  }

  Future<void> _apagar() async {
    if (!_semSenha && !validarFormularioComFeedback(_formKey)) return;
    final confirmar = await showAppConfirmDialog(
      context,
      title: 'Apagar conta',
      message:
          'Isso encerra sua conta e você perderá o acesso aos lançamentos. Essa ação não pode ser desfeita.',
      confirmLabel: 'Apagar conta',
      destructive: true,
      icon: Phosphor.trash,
    );
    if (confirmar != true || !mounted) return;

    setState(() => _carregando = true);
    try {
      await apagarContaPerfil(senha: _semSenha ? '' : _senhaForm.value);
      if (!mounted) return;
      showToastSuccess(message: 'Conta encerrada');
      open(screen: const LoginPage(), closePrevious: true);
    } catch (e) {
      if (await tratarSessaoExpirada(e)) return;
      showAppErrorFromException(e);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return dinixScaffold(
      title: 'Apagar conta',
      centerTitle: true,
      background: DinixColors.background,
      appBarColor: DinixColors.appBar,
      titleColor: DinixColors.onAppBar,
      drawerColor: DinixColors.onAppBar,
      body: _carregando
          ? appLoadingDinix()
          : Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                children: [
                  AppFormHintBanner(
                    icon: Phosphor.warning,
                    tint: AppColors.red,
                    message:
                        'Sua conta será encerrada. Compras, ganhos e carteiras deixam de ficar acessíveis neste login.',
                  ),
                  if (!_semSenha) ...[
                    appSizedBox(height: AppSpacing.medium),
                    appText(
                      'Confirme com a senha atual para continuar.',
                      color: DinixColors.textMuted,
                      fontSize: AppFontSizes.verySmall,
                    ),
                    appSizedBox(height: AppSpacing.normal),
                    _senhaForm.formulario,
                  ],
                  appSizedBox(height: AppSpacing.medium),
                  appElevatedButtonDinix(
                    title: 'Apagar conta',
                    invertedStyle: true,
                    onTap: _apagar,
                    height: 52,
                  ),
                ],
              ),
            ),
    );
  }
}
