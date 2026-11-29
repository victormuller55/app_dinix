import 'dart:math' as math;

import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/models/fatura_cartao_model.dart';
import 'package:app_dinix/pages/carteiras/cartoes/cartao_resumo.dart';
import 'package:app_dinix/widgets/banco_icon.dart';
import 'package:flutter/material.dart';

const double _alturaBarra = 12;
const double _espacoEntreTrechos = 2;

/// Contraste mínimo para o trecho não sumir no fundo do card.
const double _contrasteMinimo = 2;

/// Cinza se confunde com o trilho da barra, que também é cinza, então precisa
/// de mais contraste que uma cor com matiz.
const double _contrasteMinimoCinza = 4.5;
const double _saturacaoMaximaCinza = 0.15;

/// A cor segue o mês, não a posição na lista: ao fechar a fatura atual, os
/// outros meses continuam com a mesma cor.
Color corDaFatura(FaturaCartaoModel fatura) {
  final cores = DinixColors.series;
  return cores[fatura.indiceMes % cores.length];
}

double _contraste(Color a, Color b) {
  final luminanciaA = a.computeLuminance();
  final luminanciaB = b.computeLuminance();
  return (math.max(luminanciaA, luminanciaB) + 0.05) /
      (math.min(luminanciaA, luminanciaB) + 0.05);
}

/// Mantém a cor quando ela aparece em [fundo]. Senão, ajusta só a luminosidade:
/// C6 e XP são quase pretos e sumiriam no tema escuro.
Color corVisivelSobre(Color cor, Color fundo) {
  var hsl = HSLColor.fromColor(cor);
  final minimo = hsl.saturation < _saturacaoMaximaCinza
      ? _contrasteMinimoCinza
      : _contrasteMinimo;
  if (_contraste(cor, fundo) >= minimo) return cor;
  final passo = fundo.computeLuminance() < 0.5 ? 0.02 : -0.02;
  while (_contraste(hsl.toColor(), fundo) < minimo) {
    final luminosidade = hsl.lightness + passo;
    if (luminosidade < 0 || luminosidade > 1) break;
    hsl = hsl.withLightness(luminosidade);
  }
  return hsl.toColor();
}

/// Cor do banco para barras e legendas sobre o card.
Color corDoBanco(String? banco, {String? fallback, Color? fundo}) {
  final cor =
      bancoCatalogoDe(banco, fallback: fallback)?.corColor ??
      DinixColors.primary;
  return corVisivelSobre(cor, fundo ?? DinixColors.surfaceElevated);
}

/// Percentual de [valor] sobre [limite] (ex.: `4,2%`). Nulo sem limite.
String? formataPercentualLimite(double valor, double limite) {
  if (limite <= 0) return null;
  final percentual = valor / limite * 100;
  var arredondado = (percentual * 10).round() / 10;
  // O arredondamento não pode mostrar 100% com limite ainda sobrando.
  if (arredondado >= 100 && percentual < 100) arredondado = 99.9;
  final texto = arredondado == arredondado.roundToDouble()
      ? arredondado.toStringAsFixed(0)
      : arredondado.toStringAsFixed(1).replaceAll('.', ',');
  return '$texto%';
}

/// Barra do limite dividida em trechos coloridos. O trecho sem cor no fim é o
/// limite que sobra.
class _BarraSegmentada extends StatelessWidget {
  final double limite;
  final List<({double valor, Color cor})> trechos;
  final String descricao;

  /// Fundo do card onde a barra fica: o vão entre os trechos mostra essa cor.
  final Color? fundo;

  const _BarraSegmentada({
    required this.limite,
    required this.trechos,
    required this.descricao,
    this.fundo,
  });

  @override
  Widget build(BuildContext context) {
    final total = trechos.fold<double>(0, (soma, t) => soma + t.valor);
    // Acima do limite, a barra passa a representar o total usado.
    final escala = math.max(limite, total);
    final escuro =
        (fundo ?? DinixColors.surfaceElevated).computeLuminance() < 0.2;

    return Semantics(
      label: descricao,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_alturaBarra / 2),
          child: Container(
            height: _alturaBarra,
            color: escuro
                ? Colors.white.withValues(alpha: 0.12)
                : DinixColors.textMuted.withValues(alpha: 0.2),
            child: escala <= 0
                ? null
                // Os trechos enchem a partir do zero ao aparecer.
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (_, progresso, _) => LayoutBuilder(
                      builder: (_, constraints) {
                        final largura = constraints.maxWidth * progresso;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final trecho in trechos)
                              Container(
                                width: trecho.valor / escala * largura,
                                padding: const EdgeInsets.only(
                                  right: _espacoEntreTrechos,
                                ),
                                // O vão mostra a superfície do card, não o trilho.
                                color: fundo ?? DinixColors.surfaceElevated,
                                child: ColoredBox(color: trecho.cor),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Limite total do cartão dividido pelo quanto cada mês em aberto consome.
class BarraLimiteCartao extends StatelessWidget {
  final double limite;
  final List<FaturaCartaoModel> faturas;
  final Color? fundo;

  const BarraLimiteCartao({
    super.key,
    required this.limite,
    required this.faturas,
    this.fundo,
  });

  @override
  Widget build(BuildContext context) {
    final abertas = faturas
        .where((f) => !f.isPaga && (f.valor ?? 0) > 0)
        .toList();

    return _BarraSegmentada(
      fundo: fundo,
      limite: limite,
      trechos: [
        for (final fatura in abertas)
          (valor: fatura.valor!, cor: corDaFatura(fatura)),
      ],
      descricao: _descricao(abertas),
    );
  }

  String _descricao(List<FaturaCartaoModel> abertas) {
    if (abertas.isEmpty) return 'Nenhum limite usado';
    final meses = abertas
        .map((f) => '${f.rotuloMes}: ${formataMoeda(f.valor)}')
        .join(', ');
    return 'Limite usado por mês. $meses';
  }
}

/// Limite somado de todos os cartões, dividido pelo quanto cada banco usa.
class BarraLimiteBancos extends StatelessWidget {
  final double limite;
  final List<UsoBanco> usos;
  final Color? fundo;

  const BarraLimiteBancos({
    super.key,
    required this.limite,
    required this.usos,
    this.fundo,
  });

  @override
  Widget build(BuildContext context) {
    return _BarraSegmentada(
      fundo: fundo,
      limite: limite,
      trechos: [
        for (final uso in usos)
          (valor: uso.usado, cor: corDoBanco(uso.banco, fundo: fundo)),
      ],
      descricao: _descricao(),
    );
  }

  String _descricao() {
    if (usos.isEmpty) return 'Nenhum limite usado';
    final bancos = usos
        .map((uso) => '${uso.banco}: ${formataMoeda(uso.usado)}')
        .join(', ');
    return 'Limite usado por banco. $bancos';
  }
}
