import 'package:app_dinix/models/cartao_credito_model.dart';

/// Uma opção de bandeira ou nível: o código salvo na API e o nome exibido.
class OpcaoCartao {
  final String codigo;
  final String nome;

  const OpcaoCartao(this.codigo, this.nome);
}

/// Bandeiras mais usadas no Brasil.
class CartaoBandeiras {
  CartaoBandeiras._();

  static const List<OpcaoCartao> todas = [
    OpcaoCartao('VISA', 'Visa'),
    OpcaoCartao('MASTERCARD', 'Mastercard'),
    OpcaoCartao('ELO', 'Elo'),
    OpcaoCartao('AMEX', 'American Express'),
    OpcaoCartao('HIPERCARD', 'Hipercard'),
  ];

  static String? nome(String? codigo) => _nome(todas, codigo);
}

/// Níveis (categorias) mais conhecidos dos cartões.
class CartaoNiveis {
  CartaoNiveis._();

  static const List<OpcaoCartao> todos = [
    OpcaoCartao('GOLD', 'Gold'),
    OpcaoCartao('PLATINUM', 'Platinum'),
    OpcaoCartao('BLACK', 'Black'),
    OpcaoCartao('INFINITE', 'Infinite'),
  ];

  static String? nome(String? codigo) => _nome(todos, codigo);
}

String? _nome(List<OpcaoCartao> opcoes, String? codigo) {
  if (codigo == null || codigo.isEmpty) return null;
  for (final opcao in opcoes) {
    if (opcao.codigo == codigo.toUpperCase()) return opcao.nome;
  }
  // Código que o app ainda não conhece: mostra como veio.
  return codigo;
}

/// Ex.: "Visa Platinum •••• 1234". Nulo quando nada foi informado.
String? descricaoCartao(CartaoCreditoModel cartao) {
  final partes = [
    CartaoBandeiras.nome(cartao.bandeira),
    CartaoNiveis.nome(cartao.nivel),
  ].whereType<String>().toList();
  final digitos = cartao.ultimosDigitos;
  if (digitos != null && digitos.isNotEmpty) partes.add('•••• $digitos');
  return partes.isEmpty ? null : partes.join(' ');
}
