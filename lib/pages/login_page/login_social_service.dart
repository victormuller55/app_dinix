import 'dart:convert';
import 'dart:io';

import 'package:app_dinix/app_config/const/login_social_config.dart';
import 'package:app_dinix/models/usuario_model.dart';
import 'package:app_dinix/services/auth_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Provedores de login social aceitos pela API.
enum ProvedorSocial {
  google('google', 'Google'),
  apple('apple', 'Apple');

  final String rota;
  final String nome;
  const ProvedorSocial(this.rota, this.nome);
}

/// Erro de login social com mensagem pronta para o usuário.
class LoginSocialException implements Exception {
  final String mensagem;
  const LoginSocialException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// O botão da Apple só aparece no iPhone/iPad (no Android exigiria um
/// Service ID e um site de retorno).
bool get appleLoginDisponivel => Platform.isIOS;

bool _googleIniciado = false;

/// Abre o login do provedor e troca o token pela sessão do Dinix.
/// Devolve `null` quando o usuário cancela.
Future<UsuarioModel?> entrarComProvedor(ProvedorSocial provedor) async {
  final credencial = switch (provedor) {
    ProvedorSocial.google => await _tokenGoogle(),
    ProvedorSocial.apple => await _tokenApple(),
  };
  if (credencial == null) return null;

  final response = await postAuthSocial(
    provedor: provedor.rota,
    idToken: credencial.idToken,
    nome: credencial.nome,
  );
  final map = jsonDecode(response.body) as Map<String, dynamic>;
  return UsuarioModel.fromMap(map);
}

typedef _Credencial = ({String idToken, String? nome});

Future<_Credencial?> _tokenGoogle() async {
  if (!googleLoginConfigurado) {
    throw const LoginSocialException(
      'Entrar com Google ainda não está disponível.',
    );
  }
  final google = GoogleSignIn.instance;
  try {
    if (!_googleIniciado) {
      await google.initialize(
        clientId: Platform.isIOS && kGoogleIosClientId.isNotEmpty
            ? kGoogleIosClientId
            : null,
        serverClientId: kGoogleServerClientId.isNotEmpty
            ? kGoogleServerClientId
            : null,
      );
      _googleIniciado = true;
    }
    final conta = await google.authenticate(scopeHint: const ['email']);
    final idToken = conta.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const LoginSocialException(
        'O Google não devolveu a confirmação da conta.',
      );
    }
    return (idToken: idToken, nome: conta.displayName);
  } on GoogleSignInException catch (e) {
    if (e.code == GoogleSignInExceptionCode.canceled ||
        e.code == GoogleSignInExceptionCode.interrupted) {
      return null;
    }
    throw const LoginSocialException('Não foi possível entrar com o Google.');
  }
}

Future<_Credencial?> _tokenApple() async {
  try {
    final credencial = await SignInWithApple.getAppleIDCredential(
      scopes: const [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    final idToken = credencial.identityToken;
    if (idToken == null || idToken.isEmpty) {
      throw const LoginSocialException(
        'A Apple não devolveu a confirmação da conta.',
      );
    }
    // A Apple só manda o nome no primeiro login neste aparelho.
    final nome = [
      credencial.givenName,
      credencial.familyName,
    ].whereType<String>().where((p) => p.trim().isNotEmpty).join(' ');
    return (idToken: idToken, nome: nome.isEmpty ? null : nome);
  } on SignInWithAppleAuthorizationException catch (e) {
    if (e.code == AuthorizationErrorCode.canceled) return null;
    throw const LoginSocialException('Não foi possível entrar com a Apple.');
  }
}
