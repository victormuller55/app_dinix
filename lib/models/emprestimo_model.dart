import 'package:app_dinix/function/app_formatters.dart';

class EmprestimoModel {
  String? id;
  String? idConta;
  String? nome;
  double? valorParcela;
  int? totalParcelas;
  int? parcelasPagas;
  int? parcelasRestantes;
  double? valorTotal;
  double? valorRestante;
  int? diaVencimento;

  EmprestimoModel({
    this.id,
    this.idConta,
    this.nome,
    this.valorParcela,
    this.totalParcelas,
    this.parcelasPagas,
    this.parcelasRestantes,
    this.valorTotal,
    this.valorRestante,
    this.diaVencimento,
  });

  factory EmprestimoModel.fromMap(Map<String, dynamic> json) {
    return EmprestimoModel(
      id: json['id']?.toString(),
      idConta: json['id_conta']?.toString(),
      nome: json['nome']?.toString(),
      valorParcela: parseDecimal(json['valor_parcela']),
      totalParcelas: _asInt(json['total_parcelas']),
      parcelasPagas: _asInt(json['parcelas_pagas']),
      parcelasRestantes: _asInt(json['parcelas_restantes']),
      valorTotal: parseDecimal(json['valor_total']),
      valorRestante: parseDecimal(json['valor_restante']),
      diaVencimento: _asInt(json['dia_vencimento']),
    );
  }

  /// Fração já quitada, de 0 a 1.
  double get progresso {
    final total = totalParcelas ?? 0;
    if (total <= 0) return 0;
    return ((parcelasPagas ?? 0) / total).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJsonCadastro() {
    return {
      'nome': nome ?? '',
      'id_conta': idConta,
      'valor_parcela': (valorParcela ?? 0).toStringAsFixed(2),
      'total_parcelas': totalParcelas ?? 1,
      'parcelas_pagas': parcelasPagas ?? 0,
      'dia_vencimento': diaVencimento ?? 1,
    };
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value == null) return null;
    return int.tryParse(value.toString());
  }
}
