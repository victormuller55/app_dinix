import 'package:app_dinix/pages/login_page/login_social_service.dart';

abstract class EntrarEvent {}

class EntrarLoginEvent extends EntrarEvent {
  String email;
  String senha;
  EntrarLoginEvent(this.email, this.senha);
}

/// Entrar (ou criar a conta) com Google ou Apple.
class EntrarSocialEvent extends EntrarEvent {
  final ProvedorSocial provedor;
  EntrarSocialEvent(this.provedor);
}
