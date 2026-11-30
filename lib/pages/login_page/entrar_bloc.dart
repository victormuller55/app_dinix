import 'package:bloc/bloc.dart';
import 'package:muller_package/muller_package.dart';
import 'package:app_dinix/app_config/app_auth.dart';
import 'package:app_dinix/cache/reference_data_prefetch.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/models/usuario_model.dart';
import 'package:app_dinix/pages/login_page/biometria_permissao_page.dart';
import 'package:app_dinix/pages/login_page/entrar_event.dart';
import 'package:app_dinix/pages/login_page/entrar_service.dart';
import 'package:app_dinix/pages/login_page/entrar_state.dart';
import 'package:app_dinix/pages/login_page/login_social_service.dart';

class EntrarBloc extends Bloc<EntrarEvent, EntrarState> {
  EntrarBloc() : super(EntrarInitialState()) {
    on<EntrarLoginEvent>(_login);
    on<EntrarSocialEvent>(_loginSocial);
  }

  Future<void> _login(EntrarLoginEvent event, Emitter<EntrarState> emit) async {
    emit(EntrarLoadingState());
    try {
      final usuarioModel = await loginDinix(
        email: event.email,
        senha: event.senha,
      );
      await _concluir(usuarioModel, emit);
    } catch (e) {
      showAppErrorFromException(e);
      emit(EntrarInitialState());
    }
  }

  /// A tela de login do Google/Apple abre por cima do app; o carregamento só
  /// aparece depois que o usuário confirma a conta.
  Future<void> _loginSocial(
    EntrarSocialEvent event,
    Emitter<EntrarState> emit,
  ) async {
    try {
      final usuarioModel = await entrarComProvedor(event.provedor);
      if (usuarioModel == null) return;
      emit(EntrarLoadingState());
      await _concluir(usuarioModel, emit);
    } on LoginSocialException catch (e) {
      showToastError(message: e.mensagem);
      emit(EntrarInitialState());
    } catch (e) {
      showAppErrorFromException(e);
      emit(EntrarInitialState());
    }
  }

  Future<void> _concluir(
    UsuarioModel usuarioModel,
    Emitter<EntrarState> emit,
  ) async {
    if (usuarioModel.token != null && usuarioModel.token!.isNotEmpty) {
      await saveToken(usuarioModel.token!);
      await saveUsuarioLogado(usuarioModel);
    }
    showToastSuccess(message: AppStrings.loginEfetuadoComSucesso);
    emit(EntrarSuccessState(usuarioModel: usuarioModel));
    ReferenceDataPrefetch.agendarDownloadPosLogin();
    await navegarAposAutenticacao();
  }
}
