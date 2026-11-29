import 'package:app_dinix/app_config/app_platform.dart';
import 'package:app_dinix/app_config/app_theme.dart';
import 'package:app_dinix/app_config/apple_intelligence_bridge.dart';
import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/app_config/theme/dinix_theme_scope.dart';
import 'package:app_dinix/cache/reference_data_prefetch.dart';
import 'package:app_dinix/pages/assinaturas/assinaturas_page.dart';
import 'package:app_dinix/pages/carteiras/carteiras_page.dart';
import 'package:app_dinix/pages/compras/compras_page.dart';
import 'package:app_dinix/pages/gastos_mensais/gastos_mensais_page.dart';
import 'package:app_dinix/pages/painel/painel_page.dart';
import 'package:app_dinix/pages/perfil/perfil_page.dart';
import 'package:app_dinix/pages/receitas/receitas_page.dart';
import 'package:app_dinix/widgets/dinix_scaffold.dart';
import 'package:app_dinix/widgets/espaco_barra_inferior.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing;
import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _HomeNavItem {
  final String id;
  final String label;
  final IconData iconOutlined;
  final IconData iconSelected;
  final CNSymbol sfIcon;
  final CNSymbol sfIconSelected;
  final Widget page;

  const _HomeNavItem({
    required this.id,
    required this.label,
    required this.iconOutlined,
    required this.iconSelected,
    required this.sfIcon,
    required this.sfIconSelected,
    required this.page,
  });
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  static _HomeShellState? _ativo;

  static void irParaInicio() {
    _ativo?._selectTab(0);
  }

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  // Instância (não static): hot reload atualiza os ícones da barra.
  final List<_HomeNavItem> _items = [
    _HomeNavItem(
      id: 'painel',
      label: 'Início',
      iconOutlined: Phosphor.house,
      iconSelected: PhosphorFill.house,
      sfIcon: CNSymbol('house', size: 16),
      sfIconSelected: CNSymbol('house.fill', size: 16),
      page: PainelPage(),
    ),
    _HomeNavItem(
      id: 'compras',
      label: 'Compras',
      iconOutlined: Phosphor.receipt,
      iconSelected: PhosphorFill.receipt,
      sfIcon: CNSymbol('receipt', size: 16),
      sfIconSelected: CNSymbol('receipt.fill', size: 16),
      page: ComprasPage(),
    ),
    _HomeNavItem(
      id: 'carteiras',
      label: 'Carteiras',
      iconOutlined: Phosphor.wallet,
      iconSelected: PhosphorFill.wallet,
      sfIcon: CNSymbol('wallet.pass', size: 16),
      sfIconSelected: CNSymbol('wallet.pass.fill', size: 16),
      page: CarteirasPage(),
    ),
    _HomeNavItem(
      id: 'entradas',
      label: 'Entradas',
      iconOutlined: Phosphor.trendUp,
      iconSelected: PhosphorFill.trendUp,
      sfIcon: CNSymbol('chart.line.uptrend.xyaxis', size: 16),
      sfIconSelected: CNSymbol('chart.line.uptrend.xyaxis', size: 16),
      page: ReceitasPage(isMenuTab: true),
    ),
    _HomeNavItem(
      id: 'perfil',
      label: 'Perfil',
      iconOutlined: Phosphor.user,
      iconSelected: PhosphorFill.user,
      sfIcon: CNSymbol('person', size: 16),
      sfIconSelected: CNSymbol('person.fill', size: 16),
      page: PerfilPage(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    HomeShell._ativo = this;
    ReferenceDataPrefetch.sincronizar(forcar: false, mostrarProgresso: false);
    _abrirRotaPendenteSiri();
  }

  Future<void> _abrirRotaPendenteSiri() async {
    if (!isIOSPlatform) return;
    final rota = await consumeAppleIntelligencePendingRoute();
    if (!mounted || rota.isEmpty) return;
    switch (rota['route']) {
      case 'compra':
        _selectTab(1);
        break;
      case 'receita':
        _selectTab(3);
        break;
      case 'assinatura':
        open(screen: const AssinaturasPage());
        break;
      case 'gasto_mensal':
        open(screen: const GastosMensaisPage());
        break;
    }
  }

  @override
  void dispose() {
    if (HomeShell._ativo == this) {
      HomeShell._ativo = null;
    }
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
  }

  /// Item da barra do Android: ícone com uma pílula laranja clara atrás
  /// quando selecionado e o nome da aba embaixo.
  Widget _navItemButton({
    required _HomeNavItem item,
    required bool selected,
    required VoidCallback onTap,
  }) {
    const duracao = Duration(milliseconds: 220);
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: duracao,
            curve: Curves.easeOutCubic,
            width: selected ? 56 : 40,
            height: 30,
            decoration: BoxDecoration(
              color: selected
                  ? DinixColors.primary.withValues(alpha: 0.14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              selected ? item.iconSelected : item.iconOutlined,
              color: selected ? DinixColors.primary : DinixColors.textMuted,
              size: 22,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: duracao,
            style: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? DinixColors.textPrimary : DinixColors.textMuted,
            ),
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// Barra de abas do Android: branca e reta como a barra de cima, com uma
  /// linha fina separando do conteúdo.
  Widget _androidBar({
    required List<_HomeNavItem> items,
    required int currentIndex,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DinixColors.surfaceElevated,
        border: Border(top: BorderSide(color: DinixColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(items.length, (index) {
              return Expanded(
                child: _navItemButton(
                  item: items[index],
                  selected: currentIndex == index,
                  onTap: () => _selectTab(index),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _iosLiquidGlassBar({
    required List<_HomeNavItem> items,
    required int currentIndex,
  }) {
    return CNTabBar(
      items: [
        for (final item in items)
          CNTabBarItem(
            label: item.label,
            icon: item.sfIcon,
            activeIcon: item.sfIconSelected,
          ),
      ],
      currentIndex: currentIndex,
      onTap: _selectTab,
      tint: DinixColors.primary,
      backgroundColor: Colors.transparent,
      iconSize: 16,
      labelFontSize: 9,
      labelFontFamily: AppFonts.family,
    );
  }

  Widget _body() {
    final safeIndex = _currentIndex.clamp(0, _items.length - 1);
    final themeGen = DinixThemeScope.maybeOf(context)?.generation ?? 0;

    return DinixAbaDoMenu(
      child: IndexedStack(
        index: safeIndex,
        children: [
          for (final item in _items)
            KeyedSubtree(
              // Recria a aba ao trocar tema — as pages ficam na mesma instância
              // e o Flutter não rebuilda widgets idênticos no IndexedStack.
              key: ValueKey('${item.id}-theme-$themeGen'),
              child: item.page,
            ),
        ],
      ),
    );
  }

  /// No iOS a barra flutua sobre as abas: reserva o espaço dela no fim
  /// das listas e no padding de baixo, para nada ficar atrás do vidro.
  Widget _bodyComEspacoDaBarra(BuildContext context) {
    const alturaBarra = 72.0;
    final media = MediaQuery.of(context);
    return EspacoBarraInferior(
      // Fim das listas: a barra mais a área do indicador de início do iPhone.
      altura: alturaBarra + media.padding.bottom,
      acrescimo: alturaBarra,
      child: MediaQuery(
        data: media.copyWith(
          padding: media.padding.copyWith(
            bottom: media.padding.bottom + alturaBarra,
          ),
          viewPadding: media.viewPadding.copyWith(
            bottom: media.viewPadding.bottom + alturaBarra,
          ),
        ),
        child: _body(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    DinixThemeScope.depend(context);
    final brightness = Theme.of(context).brightness;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemUiOverlayFor(brightness),
      child: Scaffold(
        backgroundColor: DinixColors.background,
        extendBody: isIOSPlatform,
        body: isIOSPlatform
            ? Stack(
                children: [
                  _bodyComEspacoDaBarra(context),
                  ValueListenableBuilder<bool>(
                    valueListenable: dinixDrawerAberto,
                    builder: (_, drawerAberto, _) {
                      if (drawerAberto) return const SizedBox.shrink();
                      return Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _iosLiquidGlassBar(
                          items: _items,
                          currentIndex: _currentIndex,
                        ),
                      );
                    },
                  ),
                ],
              )
            : _body(),
        bottomNavigationBar: isIOSPlatform
            ? null
            : _androidBar(items: _items, currentIndex: _currentIndex),
      ),
    );
  }
}
