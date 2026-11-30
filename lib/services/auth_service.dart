import 'package:muller_package/muller_package.dart';
import 'package:app_dinix/app_config/const/app_endpoints.dart';
import 'package:app_dinix/function/service/http_helper.dart';

Future<AppResponse> postAuthEntrar({
  required String email,
  required String senha,
}) {
  return postJson(
    endpoint: AppEndpoints.endpointAuthEntrar,
    body: {'email': email, 'senha': senha},
  );
}

Future<AppResponse> postAuthRegistrar({
  required String nome,
  required String email,
  required String senha,
}) {
  return postJson(
    endpoint: AppEndpoints.endpointAuthRegistrar,
    body: {'nome': nome, 'email': email, 'senha': senha},
  );
}

Future<AppResponse> postAuthEnviarCodigoEmail({required String email}) {
  return postJson(
    endpoint: AppEndpoints.endpointAuthEnviarCodigoEmail,
    body: {'email': email},
  );
}

Future<AppResponse> postAuthVerificarEmail({
  required String email,
  required String codigo,
}) {
  return postJson(
    endpoint: AppEndpoints.endpointAuthVerificarEmail,
    body: {'email': email, 'codigo': codigo},
  );
}

Future<AppResponse> postAuthEsqueciSenhaEnviarCodigo({required String email}) {
  return postJson(
    endpoint: AppEndpoints.endpointAuthEsqueciSenhaEnviarCodigo,
    body: {'email': email},
  );
}

Future<AppResponse> postAuthEsqueciSenhaRedefinir({
  required String email,
  required String codigo,
  required String senha,
}) {
  return postJson(
    endpoint: AppEndpoints.endpointAuthEsqueciSenhaRedefinir,
    body: {'email': email, 'codigo': codigo, 'senha': senha},
  );
}

/// Entra (ou cria a conta) com o ID token do Google ou da Apple.
/// [provedor] é `google` ou `apple`.
Future<AppResponse> postAuthSocial({
  required String provedor,
  required String idToken,
  String? nome,
}) {
  return postJson(
    endpoint: '$api/autenticacao/$provedor',
    body: {
      'id_token': idToken,
      if (nome != null && nome.trim().isNotEmpty) 'nome': nome.trim(),
    },
  );
}
