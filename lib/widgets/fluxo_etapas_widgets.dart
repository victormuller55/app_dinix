import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/widgets/app_cadastro_style.dart';
import 'package:app_dinix/widgets/fade_slide_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

const _duracao = Duration(milliseconds: 220);
const _curva = Curves.easeOutCubic;
const _atalhosValor = [10, 50, 100, 500];

/// Borda discreta nos dois temas.
Color get corBordaEtapa => DinixColors.textMuted.withValues(alpha: 0.3);

/// Encolhe de leve enquanto está pressionado.
class ToqueAnimado extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;

  const ToqueAnimado({super.key, required this.onTap, required this.child});

  @override
  State<ToqueAnimado> createState() => _ToqueAnimadoState();
}

class _ToqueAnimadoState extends State<ToqueAnimado> {
  bool _pressionado = false;

  void _pressionar(bool valor) => setState(() => _pressionado = valor);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _pressionar(true),
        onTapUp: (_) => _pressionar(false),
        onTapCancel: () => _pressionar(false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _pressionado ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          curve: _curva,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Barra de progresso e contagem das etapas.
class ProgressoEtapas extends StatelessWidget {
  final int atual;
  final int total;

  const ProgressoEtapas({super.key, required this.atual, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        // Sem esticar, a largura da coluna acompanharia a do progresso.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          appText(
            'Etapa $atual de $total',
            color: DinixColors.textMuted,
            fontSize: AppFontSizes.verySmall,
          ),
          appSizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 4,
              color: DinixColors.textMuted.withValues(alpha: 0.2),
              child: AnimatedFractionallySizedBox(
                duration: _duracao,
                curve: _curva,
                alignment: Alignment.centerLeft,
                widthFactor: atual / total,
                child: ColoredBox(color: DinixColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Estrutura de cada etapa: título, explicação e o conteúdo logo abaixo.
class ConteudoEtapa extends StatelessWidget {
  final String titulo;
  final String explicacao;
  final Widget child;

  const ConteudoEtapa({
    super.key,
    required this.titulo,
    required this.explicacao,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          appText(
            titulo,
            bold: true,
            color: DinixColors.textPrimary,
            fontSize: 26,
          ),
          appSizedBox(height: 8),
          appText(
            explicacao,
            color: DinixColors.textMuted,
            fontSize: AppFontSizes.small,
          ),
          appSizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}

/// Opção de linha inteira, com check animado na escolhida.
class OpcaoEtapa extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final Widget? leading;
  final bool selecionada;
  final VoidCallback onTap;

  const OpcaoEtapa({
    super.key,
    required this.titulo,
    required this.onTap,
    this.subtitulo,
    this.leading,
    this.selecionada = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ToqueAnimado(
        onTap: onTap,
        child: AnimatedContainer(
          duration: _duracao,
          curve: _curva,
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selecionada
                ? DinixColors.primary.withValues(alpha: 0.16)
                : DinixColors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: selecionada ? DinixColors.primary : corBordaEtapa,
            ),
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, appSizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    appText(
                      titulo,
                      bold: true,
                      color: DinixColors.textPrimary,
                      fontSize: AppFontSizes.small,
                    ),
                    if (subtitulo != null) ...[
                      appSizedBox(height: 2),
                      appText(
                        subtitulo!,
                        color: DinixColors.textMuted,
                        fontSize: AppFontSizes.verySmall,
                      ),
                    ],
                  ],
                ),
              ),
              appSizedBox(width: 8),
              AnimatedScale(
                scale: selecionada ? 1 : 0,
                duration: _duracao,
                curve: Curves.easeOutBack,
                child: Icon(
                  Phosphor.checkCircle,
                  size: 22,
                  color: DinixColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opções que entram em sequência ao abrir a etapa.
class ListaOpcoes extends StatelessWidget {
  final List<Widget> opcoes;

  const ListaOpcoes({super.key, required this.opcoes});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < opcoes.length; i++)
          FadeSlideIn(index: i, child: opcoes[i]),
      ],
    );
  }
}

/// Linha da revisão: tocar leva de volta à etapa daquele item.
class LinhaRevisao extends StatelessWidget {
  final String rotulo;
  final String valor;
  final VoidCallback onTap;

  const LinhaRevisao({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ToqueAnimado(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  appText(
                    rotulo,
                    color: DinixColors.textMuted,
                    fontSize: AppFontSizes.verySmall,
                  ),
                  appSizedBox(height: 2),
                  appText(
                    valor,
                    bold: true,
                    color: DinixColors.textPrimary,
                    fontSize: AppFontSizes.small,
                  ),
                ],
              ),
            ),
            appSizedBox(width: 8),
            Icon(
              Phosphor.caretRight,
              size: 16,
              color: DinixColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Desliza a etapa nova para o lado em que o usuário está andando.
class TransicaoEtapas extends StatelessWidget {
  final Object chave;
  final bool avancando;
  final Widget child;

  const TransicaoEtapas({
    super.key,
    required this.chave,
    required this.avancando,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final inicio = avancando ? 0.25 : -0.25;

    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (atual, anteriores) => Stack(
          fit: StackFit.expand,
          children: [...anteriores, ?atual],
        ),
        transitionBuilder: (child, animacao) => FadeTransition(
          opacity: animacao,
          child: SlideTransition(
            position: Tween(
              begin: Offset(inicio, 0),
              end: Offset.zero,
            ).animate(animacao),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(chave), child: child),
      ),
    );
  }
}

/// Valor em destaque, com atalhos para somar sem abrir o teclado.
class ValorEtapa extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onChanged;

  const ValorEtapa({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  State<ValorEtapa> createState() => _ValorEtapaState();
}

class _ValorEtapaState extends State<ValorEtapa>
    with SingleTickerProviderStateMixin {
  final FocusNode _foco = FocusNode();
  late final AnimationController _pulso = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  late final Animation<double> _escala = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.08), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.08, end: 1), weight: 65),
  ]).animate(CurvedAnimation(parent: _pulso, curve: Curves.easeOut));

  @override
  void initState() {
    super.initState();
    _foco.addListener(() => setState(() {}));
  }

  void _somar(int valor) {
    ajustarValorCampo(
      widget.controller,
      delta: valor.toDouble(),
      padrao: 0,
    );
    _pulso.forward(from: 0);
    widget.onChanged();
  }

  void _limpar() {
    widget.controller.clear();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final preenchido = widget.controller.text.isNotEmpty;
    // Valores grandes usam uma fonte menor para caber em uma linha.
    final tamanho = widget.controller.text.length > 9 ? 30.0 : 42.0;
    final estilo = TextStyle(
      fontFamily: AppFonts.family,
      fontSize: tamanho,
      fontWeight: FontWeight.w700,
      color: DinixColors.primary,
    );

    return Column(
      children: [
        ScaleTransition(
          scale: _escala,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('R\$ ', style: estilo.copyWith(fontSize: tamanho * 0.5)),
              Flexible(
                child: IntrinsicWidth(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _foco,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      MoedaInputFormatter(max: kCadastroValorMaximo),
                    ],
                    style: estilo,
                    cursorColor: DinixColors.primary,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: '0,00',
                      hintStyle: estilo.copyWith(color: DinixColors.textMuted),
                    ),
                    onChanged: (_) => widget.onChanged(),
                  ),
                ),
              ),
            ],
          ),
        ),
        appSizedBox(height: 6),
        AnimatedContainer(
          duration: _duracao,
          curve: _curva,
          width: _foco.hasFocus ? 160 : 48,
          height: 2,
          decoration: BoxDecoration(
            color: _foco.hasFocus
                ? DinixColors.primary
                : corBordaEtapa,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        appSizedBox(height: 24),
        Row(
          children: [
            for (var i = 0; i < _atalhosValor.length; i++) ...[
              if (i > 0) appSizedBox(width: 8),
              Expanded(child: _atalho(_atalhosValor[i])),
            ],
            AnimatedSize(
              duration: _duracao,
              curve: _curva,
              child: preenchido
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Semantics(
                        label: 'Limpar valor',
                        child: ToqueAnimado(
                          onTap: _limpar,
                          child: SizedBox(
                            width: 36,
                            height: 44,
                            child: Icon(
                              Phosphor.x,
                              size: 18,
                              color: DinixColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _atalho(int valor) {
    return ToqueAnimado(
      onTap: () => _somar(valor),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: DinixColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: corBordaEtapa),
        ),
        child: appText(
          '+$valor',
          color: DinixColors.textPrimary,
          fontSize: AppFontSizes.verySmall,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _foco.dispose();
    _pulso.dispose();
    super.dispose();
  }
}
