import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/app_config/theme/dinix_theme_scope.dart';
import 'package:app_dinix/widgets/dinix_app_bar.dart';
import 'package:app_dinix/widgets/dinix_drawer.dart';
import 'package:app_dinix/widgets/espaco_barra_inferior.dart';
import 'package:flutter/material.dart';

/// Indica se algum drawer Dinix está aberto (ex.: para esconder a CNTabBar no iOS).
final ValueNotifier<bool> dinixDrawerAberto = ValueNotifier<bool>(false);

/// Nome das rotas abertas pelo drawer: define se a AppBar mostra a logo (abre o
/// drawer) ou a seta de voltar (telas abertas por atalho).
const String kRotaDrawer = 'dinix/drawer';

/// Marca as abas da tela inicial: nelas o botão da barra é sempre o menu,
/// mesmo quando a rota da Home pode voltar (ex.: aberta depois do login).
class DinixAbaDoMenu extends InheritedWidget {
  const DinixAbaDoMenu({super.key, required super.child});

  @override
  bool updateShouldNotify(DinixAbaDoMenu oldWidget) => false;
}

/// Rota da tela atual veio do drawer (ou é uma aba raiz, sem para onde voltar).
bool _abertoPeloDrawer(BuildContext context) {
  if (context.getInheritedWidgetOfExactType<DinixAbaDoMenu>() != null) {
    return true;
  }
  final rota = ModalRoute.of(context);
  if (rota == null) return true;
  return rota.settings.name == kRotaDrawer || !rota.canPop;
}

/// Scaffold das abas do menu: botão do menu (ou voltar) à esquerda, título
/// e ações à direita, na barra própria do Dinix.
Widget dinixMenuScaffold({
  required String title,
  required Widget body,
  List<Widget>? actions,
  VoidCallback? onAdd,
  String addTooltip = 'Adicionar',
  Widget? floatingActionButton,
  Widget? bottomNavigationBar,
  bool extendBody = false,
  bool showDrawer = true,
}) {
  return Builder(
    builder: (context) {
      DinixThemeScope.depend(context);

      final acoes = <Widget>[
        ...?actions?.map(dinixAcaoDaBarra),
        if (onAdd != null)
          DinixAppBarBotao(
            icone: Phosphor.plus,
            onTap: onAdd,
            tooltip: addTooltip,
            destaque: true,
          ),
      ];

      return Scaffold(
        backgroundColor: DinixColors.background,
        extendBody: extendBody,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
        // O drawer cobre a barra de vidro: usa o espaço real do fim da tela.
        drawer: showDrawer
            ? EspacoBarraInferior.semBarra(context, const DinixAppDrawer())
            : null,
        drawerScrimColor: Colors.black.withValues(alpha: 0.55),
        drawerEnableOpenDragGesture: true,
        onDrawerChanged: showDrawer
            ? (aberto) => dinixDrawerAberto.value = aberto
            : null,
        appBar: DinixAppBar(
          title: title,
          leading: Builder(
            builder: (context) {
              final peloDrawer = !showDrawer || _abertoPeloDrawer(context);
              return DinixAppBarBotao(
                icone: peloDrawer ? Phosphor.list : Phosphor.caretLeft,
                tooltip: peloDrawer ? 'Menu' : 'Voltar',
                onTap: !showDrawer
                    ? null
                    : peloDrawer
                    ? () => Scaffold.of(context).openDrawer()
                    : () => Navigator.of(context).maybePop(),
              );
            },
          ),
          actions: acoes,
        ),
        // Nas abas do iOS a barra de vidro flutua sobre o conteúdo: ele vai até
        // o fim da tela (atrás dela) e só as listas ganham espaço no final.
        body: SafeArea(
          top: false,
          bottom: EspacoBarraInferior.of(context) == 0,
          child: body,
        ),
      );
    },
  );
}

/// Scaffold das telas abertas por cima (detalhes, perfil...): seta de voltar,
/// título e ações na barra do Dinix. Aceita os mesmos parâmetros do
/// `scaffold` do pacote para trocar um pelo outro sem mexer nas telas.
Widget dinixScaffold({
  required String title,
  required Widget body,
  List<Widget>? actions,
  bool? hideBackIcon,
  bool? showAppBar,
  bool? extendBody,
  Widget? bottomNavigationBar,
  Widget? floatingActionButton,
  Widget? drawer,
  GlobalKey? key,
  // Mantidos só por compatibilidade: a barra tem cores fixas.
  bool? centerTitle,
  Color? background,
  Color? appBarColor,
  Color? titleColor,
  Color? drawerColor,
}) {
  return Builder(
    builder: (context) {
      final podeVoltar =
          !(hideBackIcon ?? false) && (ModalRoute.of(context)?.canPop ?? false);
      return Scaffold(
        key: key,
        backgroundColor: DinixColors.background,
        extendBody: extendBody ?? false,
        drawer: drawer,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        appBar: (showAppBar ?? true)
            ? DinixAppBar(
                title: title,
                leading: podeVoltar
                    ? DinixAppBarBotao(
                        icone: Phosphor.caretLeft,
                        tooltip: 'Voltar',
                        onTap: () => Navigator.of(context).maybePop(),
                      )
                    : null,
                actions: [...?actions?.map(dinixAcaoDaBarra)],
              )
            : null,
        body: SafeArea(top: !(showAppBar ?? true), child: body),
      );
    },
  );
}

Widget dinixAddAction({
  required VoidCallback onTap,
  String tooltip = 'Adicionar',
}) {
  return DinixAppBarBotao(
    icone: Phosphor.plus,
    onTap: onTap,
    tooltip: tooltip,
    destaque: true,
  );
}
