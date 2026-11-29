import 'package:bloc/bloc.dart';
import 'package:app_dinix/cache/cache_keys.dart';
import 'package:app_dinix/cache/list_bloc_helpers.dart';
import 'package:app_dinix/function/service/api_error.dart';
import 'package:app_dinix/function/service/session_expired.dart';
import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/fatura_cartao_model.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartoes_event.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartoes_service.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartoes_state.dart';
import 'package:app_dinix/services/fatura_cartao_service.dart';

class CartoesBloc extends Bloc<CartoesEvent, CartoesState> {
  CartoesBloc() : super(CartoesInitialState()) {
    on<CartoesLoadEvent>(_carregar);
    on<CartoesLoadMoreEvent>(_carregarMais);
  }

  Future<void> _carregar(
    CartoesLoadEvent event,
    Emitter<CartoesState> emit,
  ) async {
    final anterior = state;
    final temLista = anterior is CartoesSuccessState;
    // Mantém os valores na tela enquanto as faturas recarregam.
    final faturas = temLista
        ? anterior.faturas
        : const <String, List<FaturaCartaoModel>>{};

    final cached = await ListBlocHelpers.readCachedPage(
      key: CacheKeys.cartoes,
      fromMap: CartaoCreditoModel.fromMap,
      forceRefresh: event.forceRefresh,
    );
    if (cached != null) {
      emit(
        CartoesSuccessState(
          cartoes: cached.itens,
          faturas: faturas,
          numPag: cached.numPag,
          maxPag: cached.maxPag,
        ),
      );
      await _carregarFaturas(cached.itens, emit);
      return;
    }

    if (ListBlocHelpers.shouldShowFullLoading(
      forceRefresh: event.forceRefresh,
      hasVisibleData: temLista,
    )) {
      emit(CartoesLoadingState());
    }

    try {
      final pagina = await listarCartoes(forceRefresh: event.forceRefresh);
      emit(
        CartoesSuccessState(
          cartoes: pagina.itens,
          faturas: faturas,
          numPag: pagina.numPag,
          maxPag: pagina.maxPag,
        ),
      );
      await _carregarFaturas(pagina.itens, emit);
    } catch (e) {
      if (await tratarSessaoExpirada(e)) return;
      emit(CartoesErrorState(errorModel: errorModelFromException(e)));
    }
  }

  /// A lista aparece antes das faturas, e a falha em um cartão não afeta os
  /// outros: ele só fica sem os valores de fatura.
  Future<void> _carregarFaturas(
    List<CartaoCreditoModel> cartoes,
    Emitter<CartoesState> emit,
  ) async {
    final resultados = await Future.wait(cartoes.map(_faturasDoCartao));
    final atual = state;
    if (emit.isDone || atual is! CartoesSuccessState) return;
    emit(
      atual.copyWith(
        faturas: {
          ...atual.faturas,
          for (final resultado in resultados.nonNulls)
            resultado.id: resultado.faturas,
        },
      ),
    );
  }

  Future<({String id, List<FaturaCartaoModel> faturas})?> _faturasDoCartao(
    CartaoCreditoModel cartao,
  ) async {
    final id = cartao.id;
    if (id == null || id.isEmpty) return null;
    try {
      return (id: id, faturas: await listarFaturasCartao(id));
    } catch (_) {
      return null;
    }
  }

  Future<void> _carregarMais(
    CartoesLoadMoreEvent event,
    Emitter<CartoesState> emit,
  ) async {
    final atual = state;
    if (atual is! CartoesSuccessState) return;
    if (atual.loadingMore || !atual.temProximaPagina) return;
    emit(atual.copyWith(loadingMore: true));
    try {
      final pagina = await listarCartoes(
        forceRefresh: true,
        pagina: atual.numPag + 1,
      );
      emit(
        atual.copyWith(
          cartoes: [...atual.cartoes, ...pagina.itens],
          numPag: pagina.numPag,
          maxPag: pagina.maxPag,
          loadingMore: false,
        ),
      );
      await _carregarFaturas(pagina.itens, emit);
    } catch (e) {
      if (await tratarSessaoExpirada(e)) return;
      emit(atual.copyWith(loadingMore: false));
    }
  }
}
