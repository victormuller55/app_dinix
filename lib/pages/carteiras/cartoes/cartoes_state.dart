import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/fatura_cartao_model.dart';
import 'package:muller_package/muller_package.dart';

abstract class CartoesState {}

class CartoesInitialState extends CartoesState {}

class CartoesLoadingState extends CartoesState {}

class CartoesSuccessState extends CartoesState {
  final List<CartaoCreditoModel> cartoes;

  /// Faturas por id do cartão. Chegam depois da lista: um cartão fora do mapa
  /// ainda não carregou ou falhou ao carregar.
  final Map<String, List<FaturaCartaoModel>> faturas;
  final int numPag;
  final int maxPag;
  final bool loadingMore;

  CartoesSuccessState({
    required this.cartoes,
    this.faturas = const {},
    this.numPag = 1,
    this.maxPag = 1,
    this.loadingMore = false,
  });

  bool get temProximaPagina => maxPag > 0 && numPag < maxPag;

  CartoesSuccessState copyWith({
    List<CartaoCreditoModel>? cartoes,
    Map<String, List<FaturaCartaoModel>>? faturas,
    int? numPag,
    int? maxPag,
    bool? loadingMore,
  }) {
    return CartoesSuccessState(
      cartoes: cartoes ?? this.cartoes,
      faturas: faturas ?? this.faturas,
      numPag: numPag ?? this.numPag,
      maxPag: maxPag ?? this.maxPag,
      loadingMore: loadingMore ?? this.loadingMore,
    );
  }
}

class CartoesErrorState extends CartoesState {
  final ErrorModel errorModel;
  CartoesErrorState({required this.errorModel});
}
