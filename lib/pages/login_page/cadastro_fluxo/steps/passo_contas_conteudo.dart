import 'package:app_dinix/app_config/bancos_catalogo.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/widgets/banco_icon.dart';
import 'package:app_dinix/widgets/login/login_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing;

class PassoContasConteudo extends StatelessWidget {
  final List<BancoOpcao> selecionados;
  final ValueChanged<BancoOpcao> onToggle;

  const PassoContasConteudo({
    super.key,
    required this.selecionados,
    required this.onToggle,
  });

  bool _selecionado(BancoOpcao banco) =>
      selecionados.any((b) => b.nome == banco.nome);

  @override
  Widget build(BuildContext context) {
    final bancos = BancosCatalogo.populares.take(12).toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.92,
      ),
      itemCount: bancos.length,
      itemBuilder: (_, index) {
        final banco = bancos[index];
        final ativo = _selecionado(banco);
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 280 + (index * 40)),
          curve: Curves.easeOutBack,
          builder: (_, value, child) =>
              Transform.scale(scale: value, child: child),
          child: _CartaoBanco(
            banco: banco,
            ativo: ativo,
            onTap: () => onToggle(banco),
          ),
        );
      },
    );
  }
}

/// Cartão de banco selecionável: afunda ao tocar, troca cor e borda com
/// animação e mostra o check no canto, sem mudar de tamanho.
class _CartaoBanco extends StatefulWidget {
  final BancoOpcao banco;
  final bool ativo;
  final VoidCallback onTap;

  const _CartaoBanco({
    required this.banco,
    required this.ativo,
    required this.onTap,
  });

  @override
  State<_CartaoBanco> createState() => _CartaoBancoState();
}

class _CartaoBancoState extends State<_CartaoBanco> {
  static const _duracao = Duration(milliseconds: 220);
  bool _pressionado = false;

  void _pressionar(bool valor) {
    if (_pressionado != valor) setState(() => _pressionado = valor);
  }

  @override
  Widget build(BuildContext context) {
    final banco = widget.banco;
    final ativo = widget.ativo;
    final raio = BorderRadius.circular(AppRadius.card);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _pressionar(true),
      onTapCancel: () => _pressionar(false),
      onTapUp: (_) => _pressionar(false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressionado ? 0.93 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: _duracao,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: ativo
                ? banco.corColor.withValues(alpha: 0.12)
                : CoresFormClaro.cartao,
            borderRadius: raio,
            border: Border.all(
              color: ativo ? banco.corColor : CoresFormClaro.borda,
              width: 1.5,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedScale(
                        scale: ativo ? 1.08 : 1,
                        duration: _duracao,
                        curve: Curves.easeOutBack,
                        child: bancoIcon(
                          banco: banco.nome,
                          size: 36,
                          gradient: banco.gradiente,
                        ),
                      ),
                      appSizedBox(height: AppSpacing.small),
                      appText(
                        banco.nome,
                        color: CoresFormClaro.texto,
                        fontSize: AppFontSizes.verySmall,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: true,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: AnimatedScale(
                  scale: ativo ? 1 : 0,
                  duration: _duracao,
                  curve: Curves.easeOutBack,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: banco.corColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
