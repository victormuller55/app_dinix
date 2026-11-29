import 'package:app_dinix/models/local_model.dart';
import 'package:app_dinix/pages/locais/cadastro_local/cadastro_local_event.dart';
import 'package:muller_package/muller_package.dart';

abstract class CadastroLocalState {}

class CadastroLocalInitialState extends CadastroLocalState {}

class CadastroLocalLoadingState extends CadastroLocalState {}

class CadastroLocalReadyState extends CadastroLocalState {
  final CadastroLocalLookups lookups;
  CadastroLocalReadyState({required this.lookups});
}

class CadastroLocalSuccessState extends CadastroLocalState {
  /// Estabelecimento como a API devolveu (com id), quando ela devolve.
  final LocalModel? local;
  CadastroLocalSuccessState({this.local});
}

class CadastroLocalDeletedState extends CadastroLocalState {}

class CadastroLocalErrorState extends CadastroLocalState {
  final ErrorModel errorModel;
  CadastroLocalErrorState({required this.errorModel});
}
