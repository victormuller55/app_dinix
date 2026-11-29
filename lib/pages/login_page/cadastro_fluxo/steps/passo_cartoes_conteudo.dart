import 'package:app_dinix/app_config/bancos_catalogo.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/pages/login_page/cadastro_fluxo/cadastro_fluxo_dados.dart';
import 'package:app_dinix/pages/login_page/cadastro_fluxo/widgets/etapa_extras.dart';
import 'package:app_dinix/widgets/fade_slide_in.dart';
import 'package:app_dinix/widgets/banco_icon.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

class PassoCartoesConteudo extends StatelessWidget {
  final List<BancoOpcao> bancosDisponiveis;
  final List<CartaoFluxoDraft> cartoes;
  final ValueChanged<BancoOpcao> onToggle;
  final void Function(
    CartaoFluxoDraft cartao, {
    double? limite,
    int? diaFechamento,
    int? diaVencimento,
    bool limiteAlterado,
    bool fechamentoAlterado,
    bool vencimentoAlterado,
  })
  onCartaoChanged;

  const PassoCartoesConteudo({
    super.key,
    required this.bancosDisponiveis,
    required this.cartoes,
    required this.onToggle,
    required this.onCartaoChanged,
  });

  CartaoFluxoDraft? _cartaoDe(BancoOpcao banco) {
    for (final cartao in cartoes) {
      if (cartao.banco.nome == banco.nome) return cartao;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (bancosDisponiveis.isEmpty) {
      return appText(
        'Cadastre ao menos uma conta no passo anterior para adicionar cartões.',
        color: CoresFormClaro.apagado,
        textAlign: TextAlign.center,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...bancosDisponiveis.map((banco) {
          final cartao = _cartaoDe(banco);
          final ativo = cartao != null;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: CoresFormClaro.cartao,
              borderRadius: BorderRadius.circular(AppRadius.card),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    value: ativo,
                    activeThumbColor: Colors.white,
                    activeTrackColor: DinixColors.primary,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: CoresFormClaro.borda,
                    trackOutlineColor: const WidgetStatePropertyAll(
                      Colors.transparent,
                    ),
                    title: Row(
                      children: [
                        bancoIcon(
                          banco: banco.nome,
                          size: 32,
                          gradient: banco.gradiente,
                        ),
                        appSizedBox(width: AppSpacing.normal),
                        Expanded(
                          child: appText(
                            'Cartão ${banco.nome}',
                            color: CoresFormClaro.texto,
                            fontSize: AppFontSizes.small,
                          ),
                        ),
                      ],
                    ),
                    onChanged: (_) => onToggle(banco),
                  ),
                  // Abre e fecha o formulário do cartão crescendo de cima para baixo.
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => SizeTransition(
                      sizeFactor: animation,
                      axisAlignment: -1,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: ativo
                        ? _CartaoCampos(
                            key: ValueKey(cartao.banco.nome),
                            cartao: cartao,
                            onChanged: onCartaoChanged,
                          )
                        : const SizedBox(
                            key: ValueKey('fechado'),
                            width: double.infinity,
                          ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 4),
        FadeSlideIn(
          index: 0,
          child: const EtapaDica(
            texto:
                'Você pode adicionar ou editar cartões depois em '
                'Carteiras > Cartões.',
          ),
        ),
      ],
    );
  }
}

class _CartaoCampos extends StatefulWidget {
  final CartaoFluxoDraft cartao;
  final void Function(
    CartaoFluxoDraft cartao, {
    double? limite,
    int? diaFechamento,
    int? diaVencimento,
    bool limiteAlterado,
    bool fechamentoAlterado,
    bool vencimentoAlterado,
  })
  onChanged;

  const _CartaoCampos({
    super.key,
    required this.cartao,
    required this.onChanged,
  });

  @override
  State<_CartaoCampos> createState() => _CartaoCamposState();
}

class _CartaoCamposState extends State<_CartaoCampos> {
  late final TextEditingController _limiteController;
  late final TextEditingController _fechamentoController;
  late final TextEditingController _vencimentoController;

  @override
  void initState() {
    super.initState();
    _limiteController = TextEditingController(
      text: widget.cartao.limite > 0
          ? formataMoedaCampo(widget.cartao.limite)
          : '',
    );
    _fechamentoController = TextEditingController(
      text: widget.cartao.diaFechamento?.toString() ?? '',
    );
    _vencimentoController = TextEditingController(
      text: widget.cartao.diaVencimento?.toString() ?? '',
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: CoresFormClaro.apagado),
      filled: true,
      fillColor: CoresFormClaro.campo,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide(color: CoresFormClaro.borda),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide(color: CoresFormClaro.borda),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide(
          color: DinixColors.primary,
          width: AppBorder.active,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          appText(
            'Limite',
            color: CoresFormClaro.apagado,
            fontSize: AppFontSizes.verySmall,
          ),
          appSizedBox(height: 6),
          TextFormField(
            controller: _limiteController,
            keyboardType: TextInputType.number,
            inputFormatters: [AppFormFormatters.valor],
            style: TextStyle(color: CoresFormClaro.texto),
            decoration: _decoration('0,00').copyWith(prefixText: 'R\$ '),
            onChanged: (v) => widget.onChanged(
              widget.cartao,
              limite: parseValor(v) ?? 0,
              limiteAlterado: true,
            ),
          ),
          appSizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    appText(
                      'Fechamento',
                      color: CoresFormClaro.apagado,
                      fontSize: AppFontSizes.verySmall,
                    ),
                    appSizedBox(height: 6),
                    TextFormField(
                      controller: _fechamentoController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      style: TextStyle(color: CoresFormClaro.texto),
                      decoration: _decoration('Ex: 10'),
                      onChanged: (v) => widget.onChanged(
                        widget.cartao,
                        diaFechamento: v.trim().isEmpty
                            ? null
                            : int.tryParse(v.trim()),
                        fechamentoAlterado: true,
                      ),
                    ),
                  ],
                ),
              ),
              appSizedBox(width: AppSpacing.normal),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    appText(
                      'Vencimento',
                      color: CoresFormClaro.apagado,
                      fontSize: AppFontSizes.verySmall,
                    ),
                    appSizedBox(height: 6),
                    TextFormField(
                      controller: _vencimentoController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      style: TextStyle(color: CoresFormClaro.texto),
                      decoration: _decoration('Ex: 17'),
                      onChanged: (v) => widget.onChanged(
                        widget.cartao,
                        diaVencimento: v.trim().isEmpty
                            ? null
                            : int.tryParse(v.trim()),
                        vencimentoAlterado: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _limiteController.dispose();
    _fechamentoController.dispose();
    _vencimentoController.dispose();
    super.dispose();
  }
}
