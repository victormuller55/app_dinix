import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/function/app_formatters.dart';

class InvestimentoModel {
  String? id;
  String? nome;
  String? instituicao;
  String? tipo;
  double? valorAtual;
  double? totalInvestido;
  double? lucroPrejuizo;
  double? percentualRentabilidade;

  InvestimentoModel({
    this.id,
    this.nome,
    this.instituicao,
    this.tipo,
    this.valorAtual,
    this.totalInvestido,
    this.lucroPrejuizo,
    this.percentualRentabilidade,
  });

  factory InvestimentoModel.fromMap(Map<String, dynamic> json) {
    return InvestimentoModel(
      id: json['id']?.toString(),
      nome: json['nome']?.toString(),
      instituicao: json['instituicao']?.toString(),
      tipo: json['tipo']?.toString(),
      valorAtual: parseDecimal(json['valor_atual']),
      totalInvestido: parseDecimal(json['total_investido']),
      lucroPrejuizo: parseDecimal(json['lucro_prejuizo']),
      percentualRentabilidade: parseDecimal(json['percentual_rentabilidade']),
    );
  }

  String get rotuloTipo => TipoInvestimento.rotulo(tipo);

  Map<String, dynamic> toJsonCadastro() {
    return {
      'nome': nome ?? '',
      'instituicao': instituicao,
      'tipo': tipo ?? TipoInvestimento.outro,
      'valor_inicial': (valorAtual ?? 0).toStringAsFixed(2),
    };
  }

  Map<String, dynamic> toJsonAlterar() {
    return {
      'nome': nome ?? '',
      'tipo': tipo ?? TipoInvestimento.outro,
      'valor_atual': (valorAtual ?? 0).toStringAsFixed(2),
    };
  }
}
