import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/haptic.dart';
import 'package:app_dinix/function/service/api_error.dart';
import 'package:app_dinix/widgets/dinix_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing;

enum _SnackTipo { sucesso, erro, aviso }

void showToastSuccess({required String message}) {
  _mostrar(message: message, tipo: _SnackTipo.sucesso);
}

void showToastError({String? message}) {
  vibrateErrorFeedback();
  _mostrar(message: message ?? 'Ocorreu um erro', tipo: _SnackTipo.erro);
}

void showToastWarning({required String message}) {
  _mostrar(message: message, tipo: _SnackTipo.aviso);
}

void showAppErrorSnackbar(ErrorModel errorModel) {
  final message = errorModel.mensagem?.trim();
  if (message == null || message.isEmpty) return;
  vibrateErrorFeedback();
  _mostrar(message: message, tipo: _SnackTipo.erro);
}

void showAppErrorFromException(Object error) {
  showAppErrorSnackbar(errorModelFromException(error));
}

/// Aviso atual na tela; um novo substitui o anterior.
OverlayEntry? _avisoAtual;

/// Mostra o aviso descendo do topo, como uma notificação. No rodapé ele
/// ficava por cima dos botões fixos (Continuar, Salvar, Entrar...).
void _mostrar({required String message, required _SnackTipo tipo}) {
  final accent = switch (tipo) {
    _SnackTipo.sucesso => const Color(0xFF4CAF50),
    _SnackTipo.erro => const Color(0xFFEF5350),
    _SnackTipo.aviso => DinixColors.primary,
  };
  final icon = switch (tipo) {
    _SnackTipo.sucesso => Phosphor.checkCircle,
    _SnackTipo.erro => Phosphor.warningCircle,
    _SnackTipo.aviso => Phosphor.warning,
  };

  final overlay = AppContext.navigatorKey.currentState?.overlay;
  if (overlay == null) return;

  _avisoAtual?.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _AvisoTopo(
      message: message,
      accent: accent,
      icon: icon,
      onFechado: () {
        if (_avisoAtual == entry) _avisoAtual = null;
        if (entry.mounted) entry.remove();
      },
    ),
  );
  _avisoAtual = entry;
  overlay.insert(entry);
}

class _AvisoTopo extends StatefulWidget {
  final String message;
  final Color accent;
  final IconData icon;
  final VoidCallback onFechado;

  const _AvisoTopo({
    required this.message,
    required this.accent,
    required this.icon,
    required this.onFechado,
  });

  @override
  State<_AvisoTopo> createState() => _AvisoTopoState();
}

class _AvisoTopoState extends State<_AvisoTopo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 220),
  );
  bool _fechando = false;

  @override
  void initState() {
    super.initState();
    _anim.forward();
    Future.delayed(const Duration(seconds: 3), _fechar);
  }

  Future<void> _fechar() async {
    if (_fechando || !mounted) return;
    _fechando = true;
    await _anim.reverse();
    widget.onFechado();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curva = CurvedAnimation(
      parent: _anim,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    );
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, -1.4),
            end: Offset.zero,
          ).animate(curva),
          child: FadeTransition(
            opacity: _anim,
            child: Padding(
              // Abaixo da barra do Dinix, para não cobrir título e botões.
              padding: const EdgeInsets.fromLTRB(
                16,
                kDinixAppBarAltura + 8,
                16,
                0,
              ),
              child: GestureDetector(
                onTap: _fechar,
                // Arrastar para cima fecha o aviso.
                onVerticalDragUpdate: (d) {
                  if (d.delta.dy < -4) _fechar();
                },
                child: Material(
                  color: Colors.transparent,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F1F22),
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: widget.accent.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              widget.icon,
                              color: widget.accent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: appText(
                              widget.message,
                              color: Colors.white,
                              fontSize: AppFontSizes.verySmall,
                              bold: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
