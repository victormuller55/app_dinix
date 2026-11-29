import 'package:bloc/bloc.dart';
import 'package:app_dinix/cache/cache_keys.dart';
import 'package:app_dinix/cache/list_bloc_helpers.dart';
import 'package:app_dinix/function/service/api_error.dart';
import 'package:app_dinix/function/service/session_expired.dart';
import 'package:app_dinix/models/banco_resumo_model.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/pages/carteiras/carteiras_event.dart';
import 'package:app_dinix/pages/carteiras/carteiras_resumo.dart';
import 'package:app_dinix/pages/carteiras/carteiras_service.dart';
import 'package:app_dinix/pages/carteiras/carteiras_state.dart';
import 'package:app_dinix/services/banco_service.dart';

class CarteirasBloc extends Bloc<CarteirasEvent, CarteirasState> {
  CarteirasBloc() : super(CarteirasInitialState()) {
    on<CarteirasLoadEvent>(_carregar);
    on<CarteirasLoadMoreEvent>(_carregarMais);
    on<CarteirasDeleteEvent>(_excluir);
  }

  Future<void> _carregar(
    CarteirasLoadEvent event,
    Emitter<CarteirasState> emit,
  ) async {
    final anterior = state;
    final temLista = anterior is CarteirasSuccessState;
    // Mantém os valores na tela enquanto os resumos recarregam.
    final resumos = temLista
        ? anterior.resumos
        : const <String, BancoResumoModel>{};

    final cached = await ListBlocHelpers.readCachedPage(
      key: CacheKeys.contas,
      fromMap: ContaModel.fromMap,
      forceRefresh: event.forceRefresh,
    );
    if (cached != null) {
      emit(
        CarteirasSuccessState(
          contas: cached.itens,
          resumos: resumos,
          numPag: cached.numPag,
          maxPag: cached.maxPag,
          maxItens: cached.maxItens,
        ),
      );
      await _carregarResumos(cached.itens, emit);
      return;
    }

    if (ListBlocHelpers.shouldShowFullLoading(
      forceRefresh: event.forceRefresh,
      hasVisibleData: temLista,
    )) {
      emit(CarteirasLoadingState());
    }

    try {
      final pagina = await listarContas(forceRefresh: event.forceRefresh);
      emit(
        CarteirasSuccessState(
          contas: pagina.itens,
          resumos: resumos,
          numPag: pagina.numPag,
          maxPag: pagina.maxPag,
          maxItens: pagina.maxItens,
        ),
      );
      await _carregarResumos(pagina.itens, emit);
    } catch (e) {
      if (await tratarSessaoExpirada(e)) return;
      emit(CarteirasErrorState(errorModel: errorModelFromException(e)));
    }
  }

  /// A lista aparece antes dos resumos, e a falha em um banco não afeta os
  /// outros: ele só fica sem as informações extras.
  Future<void> _carregarResumos(
    List<ContaModel> contas,
    Emitter<CarteirasState> emit,
  ) async {
    final resultados = await Future.wait(
      contasPorBanco(contas).map(_resumoDoBanco),
    );
    final atual = state;
    if (emit.isDone || atual is! CarteirasSuccessState) return;
    emit(
      atual.copyWith(
        resumos: {
          ...atual.resumos,
          for (final resultado in resultados.nonNulls)
            resultado.chave: resultado.resumo,
        },
      ),
    );
  }

  Future<({String chave, BancoResumoModel resumo})?> _resumoDoBanco(
    ContaModel conta,
  ) async {
    final id = conta.id;
    if (id == null || id.isEmpty) return null;
    try {
      return (chave: chaveBanco(conta), resumo: await buscarResumoBanco(id));
    } catch (_) {
      return null;
    }
  }

  Future<void> _carregarMais(
    CarteirasLoadMoreEvent event,
    Emitter<CarteirasState> emit,
  ) async {
    final atual = state;
    if (atual is! CarteirasSuccessState) return;
    if (atual.loadingMore || !atual.temProximaPagina) return;

    emit(atual.copyWith(loadingMore: true));
    try {
      final pagina = await listarContas(
        forceRefresh: true,
        pagina: atual.numPag + 1,
      );
      emit(
        atual.copyWith(
          contas: [...atual.contas, ...pagina.itens],
          numPag: pagina.numPag,
          maxPag: pagina.maxPag,
          maxItens: pagina.maxItens,
          loadingMore: false,
        ),
      );
      await _carregarResumos(pagina.itens, emit);
    } catch (e) {
      if (await tratarSessaoExpirada(e)) return;
      emit(atual.copyWith(loadingMore: false));
    }
  }

  Future<void> _excluir(
    CarteirasDeleteEvent event,
    Emitter<CarteirasState> emit,
  ) async {
    emit(CarteirasLoadingState());
    try {
      await excluirConta(event.id);
      final pagina = await listarContas(forceRefresh: true);
      emit(
        CarteirasSuccessState(
          contas: pagina.itens,
          numPag: pagina.numPag,
          maxPag: pagina.maxPag,
          maxItens: pagina.maxItens,
        ),
      );
      await _carregarResumos(pagina.itens, emit);
    } catch (e) {
      if (await tratarSessaoExpirada(e)) return;
      emit(CarteirasErrorState(errorModel: errorModelFromException(e)));
    }
  }
}
