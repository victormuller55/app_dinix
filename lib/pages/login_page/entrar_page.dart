import 'package:app_dinix/app_config/app_theme.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/form_validation.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/pages/login_page/cadastro_fluxo/cadastro_fluxo_page.dart';
import 'package:app_dinix/pages/login_page/entrar_bloc.dart';
import 'package:app_dinix/pages/login_page/entrar_event.dart';
import 'package:app_dinix/pages/login_page/entrar_state.dart';
import 'package:app_dinix/pages/login_page/esqueci_senha/esqueci_senha_page.dart';
import 'package:app_dinix/pages/login_page/login_social_service.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:app_dinix/widgets/app_logo.dart';
import 'package:app_dinix/widgets/login/auth_layout.dart';
import 'package:app_dinix/widgets/login/botoes_login_social.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:app_dinix/widgets/politica_privacidade_aceite.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters, appTextButton;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final EntrarBloc bloc = EntrarBloc();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final LoginFormField _loginForm;
  late final LoginFormField _passwordForm;
  bool _aceitouPolitica = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(kAppSystemUiOverlay);
    _criarCampos();
  }

  void _criarCampos() {
    _loginForm = LoginFormField(
      hint: 'E-mail',
      claro: true,
      icon: Phosphor.envelope,
      validator: validateEmail,
    );

    _passwordForm = LoginFormField(
      hint: 'Senha',
      claro: true,
      icon: Phosphor.lock,
      obscureText: true,
      validator: validateSenhaLogin,
    );
  }

  bool _validarFormulario() {
    return validarFormularioComFeedback(_formKey);
  }

  void _salvarLogin() {
    if (!_validarFormulario()) return;
    if (!_aceitouPolitica) {
      showToastWarning(
        message: 'Aceite a Política de Privacidade para continuar',
      );
      return;
    }
    bloc.add(EntrarLoginEvent(_loginForm.value.trim(), _passwordForm.value));
  }

  void _entrarCom(ProvedorSocial provedor) {
    if (!_aceitouPolitica) {
      showToastWarning(
        message: 'Aceite a Política de Privacidade para continuar',
      );
      return;
    }
    bloc.add(EntrarSocialEvent(provedor));
  }

  void _abrirCadastro() {
    open(screen: const CadastroFluxoPage());
  }

  void _abrirEsqueciSenha() {
    open(screen: const EsqueciSenhaPage());
  }

  Widget _topo() {
    final topo = MediaQuery.paddingOf(context).top;
    return AuthFundoGrade(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, topo + 28, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            appLogoDinix(height: 30, alignment: Alignment.centerLeft),
            appSizedBox(height: 36),
            appText(
              'Entre na sua\nconta',
              bold: true,
              color: Colors.white,
              fontSize: 32,
            ),
            appSizedBox(height: 14),
            Row(
              children: [
                appText(
                  'Não tem conta?',
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: AppFontSizes.verySmall,
                ),
                appSizedBox(width: 6),
                GestureDetector(
                  onTap: _abrirCadastro,
                  child: Text(
                    'Criar conta',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: AppFontSizes.verySmall,
                      fontWeight: FontWeight.w700,
                      color: DinixColors.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: DinixColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _formulario() {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _loginForm.formulario,
          _passwordForm.formulario,
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _abrirEsqueciSenha,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                foregroundColor: DinixColors.primary,
              ),
              child: appText(
                'Esqueceu a senha?',
                bold: true,
                color: DinixColors.primary,
                fontSize: AppFontSizes.verySmall,
              ),
            ),
          ),
          appSizedBox(height: 12),
          AuthBotaoDegrade(titulo: AppStrings.entrar, onTap: _salvarLogin),
          appSizedBox(height: 20),
          const DivisorOu(),
          appSizedBox(height: 20),
          if (appleLoginDisponivel) ...[
            BotaoApple(onTap: () => _entrarCom(ProvedorSocial.apple)),
            appSizedBox(height: 12),
          ],
          BotaoGoogle(onTap: () => _entrarCom(ProvedorSocial.google)),
          appSizedBox(height: 20),
          PoliticaPrivacidadeAceite(
            aceito: _aceitouPolitica,
            corTexto: CoresFormClaro.apagado,
            onChanged: (aceito) => setState(() => _aceitouPolitica = aceito),
          ),
        ],
      ),
    );
  }

  Widget _loading() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            appLogoDinix(height: 56),
            appSizedBox(height: AppSpacing.big),
            appLoadingDinix(size: 28),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kAppSystemUiOverlay,
      child: Scaffold(
        backgroundColor: CoresFormClaro.fundo,
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _topo(),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  12,
                  24,
                  MediaQuery.paddingOf(context).bottom + 24,
                ),
                child: _formulario(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bodyBuilder() {
    return BlocBuilder<EntrarBloc, EntrarState>(
      bloc: bloc,
      builder: (context, state) {
        if (state is EntrarLoadingState) {
          return _loading();
        }
        return _body();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kAppSystemUiOverlay,
      child: _bodyBuilder(),
    );
  }

  @override
  void dispose() {
    _loginForm.controller.dispose();
    _loginForm.focusNode.dispose();
    _passwordForm.controller.dispose();
    _passwordForm.focusNode.dispose();
    bloc.close();
    super.dispose();
  }
}
