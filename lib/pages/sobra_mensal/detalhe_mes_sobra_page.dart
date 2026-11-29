import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/pages/sobra_mensal/sobra_mensal_service.dart';
import 'package:app_dinix/widgets/fade_slide_in.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

const _corReceita = Color(0xFF4CAF50);
const _corDespesa = Color(0xFFEF5350);

/// Mostra tudo que compõe a sobra prevista de um mês da simulação.
class DetalheMesSobraPage extends StatelessWidget {
  final MesSobraProjecao mes;
  final String titulo;

  const DetalheMesSobraPage({
    super.key,
    required this.mes,
    required this.titulo,
  });

  Widget _cardSobra() {
    final positiva = mes.sobra >= 0;
    final cor = positiva ? DinixColors.primary : _corDespesa;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DinixColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: cor.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          appText(
            'Quanto sobra em $titulo',
            color: DinixColors.textMuted,
            fontSize: AppFontSizes.verySmall,
          ),
          appSizedBox(height: 8),
          appText(
            formataMoeda(mes.sobra),
            bold: true,
            color: cor,
            fontSize: 28,
          ),
          appSizedBox(height: 14),
          _linhaConta('Entradas', mes.receitas, _corReceita, '+ '),
          _linhaConta('Saídas', mes.totalSaidas, _corDespesa, '- '),
        ],
      ),
    );
  }

  Widget _linhaConta(String titulo, double valor, Color cor, String prefixo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: appText(
              titulo,
              color: DinixColors.textMuted,
              fontSize: AppFontSizes.verySmall,
            ),
          ),
          appText(
            '$prefixo${formataMoeda(valor)}',
            color: cor,
            bold: true,
            fontSize: AppFontSizes.small,
          ),
        ],
      ),
    );
  }

  Widget _secao({
    required String titulo,
    required List<ItemSobraProjecao> itens,
    required double total,
    required Color cor,
    required String prefixo,
    required String vazio,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DinixColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: appText(
                  titulo,
                  bold: true,
                  color: DinixColors.textPrimary,
                  fontSize: AppFontSizes.small,
                ),
              ),
              appText(
                '$prefixo${formataMoeda(total)}',
                bold: true,
                color: cor,
                fontSize: AppFontSizes.small,
              ),
            ],
          ),
          appSizedBox(height: 10),
          if (itens.isEmpty)
            appText(
              vazio,
              color: DinixColors.textMuted,
              fontSize: AppFontSizes.verySmall,
            )
          else
            for (var i = 0; i < itens.length; i++) ...[
              if (i > 0) Divider(height: 1, color: AppColors.grey800),
              _item(itens[i], cor),
            ],
        ],
      ),
    );
  }

  Widget _item(ItemSobraProjecao item, Color cor) {
    final legendas = [
      if (item.dia != null) 'Dia ${item.dia}',
      if ((item.detalhe ?? '').isNotEmpty) item.detalhe!,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                appText(
                  item.nome,
                  color: DinixColors.textPrimary,
                  fontSize: AppFontSizes.verySmall,
                ),
                if (legendas.isNotEmpty) ...[
                  appSizedBox(height: 2),
                  appText(
                    legendas.join(' · '),
                    color: DinixColors.textMuted,
                    fontSize: 11,
                  ),
                ],
              ],
            ),
          ),
          appSizedBox(width: 10),
          appText(
            formataMoeda(item.valor),
            color: cor,
            fontSize: AppFontSizes.verySmall,
            bold: true,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final secoes = [
      _secao(
        titulo: 'Receitas recorrentes',
        itens: mes.itensReceitas,
        total: mes.receitas,
        cor: _corReceita,
        prefixo: '+ ',
        vazio: 'Nenhum recebimento previsto.',
      ),
      _secao(
        titulo: 'Gastos mensais',
        itens: mes.itensGastos,
        total: mes.gastosMensais,
        cor: _corDespesa,
        prefixo: '- ',
        vazio: 'Nenhum gasto mensal em conta previsto.',
      ),
      _secao(
        titulo: 'Assinaturas',
        itens: mes.itensAssinaturas,
        total: mes.assinaturas,
        cor: _corDespesa,
        prefixo: '- ',
        vazio: 'Nenhuma assinatura cobrada em conta.',
      ),
      _secao(
        titulo: 'Faturas de cartão',
        itens: mes.itensFaturas,
        total: mes.faturasCartoes,
        cor: _corDespesa,
        prefixo: '- ',
        vazio: 'Nenhuma fatura em aberto para este mês.',
      ),
    ];

    return scaffold(
      title: titulo,
      centerTitle: true,
      background: DinixColors.background,
      appBarColor: DinixColors.appBar,
      titleColor: DinixColors.onAppBar,
      drawerColor: DinixColors.onAppBar,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          FadeSlideIn(index: 0, child: _cardSobra()),
          for (var i = 0; i < secoes.length; i++) ...[
            appSizedBox(height: 12),
            FadeSlideIn(index: i + 1, child: secoes[i]),
          ],
          appSizedBox(height: 12),
          appText(
            'Gastos e assinaturas pagos no cartão entram pelo valor da fatura, '
            'não aparecem separados.',
            color: DinixColors.textMuted,
            fontSize: 11,
          ),
        ],
      ),
    );
  }
}
