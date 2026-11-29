import 'package:app_dinix/app_config/app_enums.dart';
import 'package:app_dinix/app_config/bancos_catalogo.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/models/cartao_credito_model.dart';
import 'package:app_dinix/models/conta_model.dart';
import 'package:app_dinix/widgets/banco_icon.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:app_dinix/widgets/seletor_data_nativo.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

/// Uma opção por valor, como as formas de pagamento.
Widget opcoesEtapa<T>({
  required List<T> valores,
  required T? selecionado,
  required String Function(T) rotulo,
  required ValueChanged<T> onEscolher,
}) {
  return ListaOpcoes(
    opcoes: [
      for (final valor in valores)
        OpcaoEtapa(
          titulo: rotulo(valor),
          selecionada: valor == selecionado,
          onTap: () => onEscolher(valor),
        ),
    ],
  );
}

Widget opcoesBanco({
  required BancoOpcao? selecionado,
  required ValueChanged<BancoOpcao> onEscolher,
}) {
  return ListaOpcoes(
    opcoes: [
      for (final banco in BancosCatalogo.populares)
        OpcaoEtapa(
          titulo: banco.nome,
          leading: bancoIcon(
            banco: banco.nome,
            size: 32,
            gradient: banco.gradiente,
          ),
          selecionada: banco.nome == selecionado?.nome,
          onTap: () => onEscolher(banco),
        ),
    ],
  );
}

/// Hoje ou outro dia escolhido no calendário.
Widget opcoesData({
  required DateTime data,
  required ValueChanged<DateTime> onEscolher,
}) {
  return Builder(
    builder: (context) {
      final agora = DateTime.now();
      final hoje = DateTime(agora.year, agora.month, agora.day);
      final outroDia = data != hoje;

      return ListaOpcoes(
        opcoes: [
          OpcaoEtapa(
            titulo: 'Hoje',
            subtitulo: isoParaBr(dateTimeParaIso(hoje)),
            selecionada: !outroDia,
            onTap: () => onEscolher(hoje),
          ),
          OpcaoEtapa(
            titulo: 'Outro dia',
            subtitulo: outroDia
                ? isoParaBr(dateTimeParaIso(data))
                : 'Escolher no calendário',
            leading: Icon(
              Phosphor.calendarBlank,
              size: 24,
              color: DinixColors.primary,
            ),
            selecionada: outroDia,
            onTap: () async {
              final escolhido = await escolherDataNativa(
                context,
                inicial: data,
                primeira: DateTime(2020),
                ultima: DateTime(agora.year + 5),
                titulo: 'Escolher dia',
              );
              if (escolhido == null) return;
              onEscolher(
                DateTime(escolhido.year, escolhido.month, escolhido.day),
              );
            },
          ),
        ],
      );
    },
  );
}

Widget opcoesConta({
  required List<ContaModel> contas,
  required String? idSelecionado,
  required ValueChanged<String?> onEscolher,
  String textoVazio = 'Cadastre uma conta em Carteiras antes.',
}) {
  if (contas.isEmpty) return appText(textoVazio, color: DinixColors.textMuted);
  return ListaOpcoes(
    opcoes: [
      for (final conta in contas)
        OpcaoEtapa(
          titulo: conta.nome ?? 'Conta',
          subtitulo: TipoConta.rotulo(conta.tipoConta),
          leading: bancoIcon(banco: conta.nomeBanco ?? conta.nome, size: 32),
          selecionada: conta.id == idSelecionado,
          onTap: () => onEscolher(conta.id),
        ),
    ],
  );
}

Widget opcoesCartao({
  required List<CartaoCreditoModel> cartoes,
  required String? idSelecionado,
  required ValueChanged<String?> onEscolher,
}) {
  if (cartoes.isEmpty) {
    return appText(
      'Cadastre um cartão em Carteiras antes.',
      color: DinixColors.textMuted,
    );
  }
  return ListaOpcoes(
    opcoes: [
      for (final cartao in cartoes)
        OpcaoEtapa(
          titulo: cartao.nome ?? 'Cartão',
          subtitulo: cartao.banco,
          leading: bancoIcon(banco: cartao.banco ?? cartao.nome, size: 32),
          selecionada: cartao.id == idSelecionado,
          onTap: () => onEscolher(cartao.id),
        ),
    ],
  );
}
