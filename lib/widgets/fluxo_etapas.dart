import 'package:app_dinix/app_config/const/app_consts.dart';
import 'package:app_dinix/function/haptic.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/widgets/app_elevated_button.dart';
import 'package:app_dinix/widgets/app_loading.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';
import 'package:muller_package/muller_package.dart'
    hide AppRadius, AppFontSizes, AppSpacing, AppFormFormatters;

/// Tempo para ver a opção marcada antes de seguir para a próxima etapa.
const _esperaAvanco = Duration(milliseconds: 260);

class EtapaFluxo {
  /// Identifica a etapa quando a lista muda, como ao escolher crédito.
  final Object chave;
  final String titulo;
  final String explicacao;
  final Widget Function() conteudo;

  /// Linhas desta etapa na revisão: rótulo e valor.
  final Map<String, String> revisao;

  /// Devolve o que falta preencher, ou null quando a etapa pode seguir.
  final String? Function()? validar;

  /// Troca "Continuar" por "Pular".
  final bool pulavel;

  const EtapaFluxo({
    required this.chave,
    required this.titulo,
    required this.explicacao,
    required this.conteudo,
    required this.revisao,
    this.validar,
    this.pulavel = false,
  });
}

/// Cadastro em etapas: uma pergunta por tela e uma revisão no fim. Quem edita
/// entra direto pela revisão e abre uma etapa de cada vez.
class FluxoEtapas extends StatefulWidget {
  final String titulo;

  /// Montadas a cada uso, para a revisão acompanhar o que foi digitado.
  final List<EtapaFluxo> Function() etapas;
  final bool edicao;
  final String tituloRevisao;
  final String tituloSalvar;
  final VoidCallback onSalvar;
  final bool carregando;
  final bool salvando;

  /// Ocupa a tela no lugar do fluxo, para quando as opções não carregam.
  final Widget? erro;
  final String? tituloExcluir;
  final VoidCallback? onExcluir;

  const FluxoEtapas({
    super.key,
    required this.titulo,
    required this.etapas,
    required this.edicao,
    required this.tituloRevisao,
    required this.tituloSalvar,
    required this.onSalvar,
    this.carregando = false,
    this.salvando = false,
    this.erro,
    this.tituloExcluir,
    this.onExcluir,
  });

  @override
  State<FluxoEtapas> createState() => FluxoEtapasState();
}

class FluxoEtapasState extends State<FluxoEtapas> {
  /// Etapa aberta. Sem chave, a tela é a revisão.
  late Object? _chave = widget.edicao ? null : _etapas.first.chave;

  /// Define para que lado a etapa desliza.
  bool _avancando = true;

  /// Depois de chegar à revisão, cada etapa aberta volta direto para ela.
  bool _veioDaRevisao = false;

  List<EtapaFluxo> get _etapas => widget.etapas();

  /// A revisão fica depois da última etapa.
  int get _indice {
    final indice = _etapas.indexWhere((e) => e.chave == _chave);
    return indice < 0 ? _etapas.length : indice;
  }

  bool get _naRevisao => _indice == _etapas.length;
  bool get _podeSair =>
      !_veioDaRevisao && (widget.edicao ? _naRevisao : _indice == 0);

  int get _primeiraPendente =>
      _etapas.indexWhere((e) => e.validar?.call() != null);

  void _irPara(int indice) {
    FocusScope.of(context).unfocus();
    setState(() {
      _avancando = indice > _indice;
      _chave = indice < _etapas.length ? _etapas[indice].chave : null;
      if (_chave == null) _veioDaRevisao = false;
    });
  }

  void _abrirDaRevisao(int indice) {
    _irPara(indice);
    setState(() => _veioDaRevisao = true);
  }

  void _avancar() {
    if (!_veioDaRevisao) {
      _irPara(_indice + 1);
      return;
    }
    // Trocar uma resposta pode abrir outra pergunta, como o cartão do crédito.
    final pendente = _primeiraPendente;
    _irPara(pendente < 0 ? _etapas.length : pendente);
  }

  void _voltar() {
    _irPara(_veioDaRevisao ? _etapas.length : _indice - 1);
  }

  /// Mostra a escolha marcada por um instante antes de seguir.
  void avancarAposEscolha() {
    final chave = _chave;
    Future<void>.delayed(_esperaAvanco, () {
      if (mounted && _chave == chave) _avancar();
    });
  }

  void _avisar(String mensagem) {
    vibrateErrorFeedback();
    showToastWarning(message: mensagem);
  }

  void _continuar() {
    if (_naRevisao) {
      _salvar();
      return;
    }
    final aviso = _etapas[_indice].validar?.call();
    if (aviso != null) {
      _avisar(aviso);
      return;
    }
    _avancar();
  }

  void _salvar() {
    // Só falta algo aqui ao editar um registro antigo ou incompleto.
    final pendente = _primeiraPendente;
    if (pendente >= 0) {
      _avisar('Preencha esta etapa para salvar.');
      _abrirDaRevisao(pendente);
      return;
    }
    widget.onSalvar();
  }

  String get _tituloBotao {
    if (_naRevisao) return widget.tituloSalvar;
    if (_veioDaRevisao) return 'Concluir';
    return _etapas[_indice].pulavel ? 'Pular' : 'Continuar';
  }

  Widget _revisao() {
    final linhas = [
      for (var i = 0; i < _etapas.length; i++)
        for (final linha in _etapas[i].revisao.entries)
          LinhaRevisao(
            rotulo: linha.key,
            valor: linha.value,
            onTap: () => _abrirDaRevisao(i),
          ),
    ];
    final onExcluir = widget.onExcluir;

    return ConteudoEtapa(
      titulo: widget.tituloRevisao,
      explicacao: 'Toque em um item para alterar.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: DinixColors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < linhas.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: corBordaEtapa),
                  linhas[i],
                ],
              ],
            ),
          ),
          if (onExcluir != null) ...[
            appSizedBox(height: AppSpacing.medium),
            appElevatedButtonDinix(
              title: widget.tituloExcluir ?? 'Excluir',
              invertedStyle: true,
              onTap: onExcluir,
              height: 52,
            ),
          ],
        ],
      ),
    );
  }

  Widget _etapaAberta() {
    if (_naRevisao) return _revisao();
    final etapa = _etapas[_indice];
    return ConteudoEtapa(
      titulo: etapa.titulo,
      explicacao: etapa.explicacao,
      child: etapa.conteudo(),
    );
  }

  Widget _rodape() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: DinixColors.background,
        border: Border(top: BorderSide(color: corBordaEtapa)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 52,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: widget.salvando
                ? appLoadingDinix(size: 28)
                : KeyedSubtree(
                    key: ValueKey(_tituloBotao),
                    child: appElevatedButtonDinix(
                      title: _tituloBotao,
                      onTap: _continuar,
                      height: 52,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _fluxo() {
    return IgnorePointer(
      ignoring: widget.salvando,
      child: Column(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            alignment: Alignment.topCenter,
            child: widget.edicao || _veioDaRevisao
                ? const SizedBox(width: double.infinity)
                : SizedBox(
                    width: double.infinity,
                    child: ProgressoEtapas(
                      atual: _indice + 1,
                      total: _etapas.length + 1,
                    ),
                  ),
          ),
          Expanded(
            child: TransicaoEtapas(
              chave: _chave ?? 'revisao',
              avancando: _avancando,
              child: _etapaAberta(),
            ),
          ),
          _rodape(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final travada = widget.carregando || widget.erro != null;

    return PopScope(
      canPop: travada || _podeSair,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _voltar();
      },
      child: Scaffold(
        backgroundColor: DinixColors.background,
        // A seta do scaffold do pacote fecha a tela direto, sem passar pelo
        // PopScope: aqui ela precisa voltar uma etapa.
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          backgroundColor: DinixColors.appBar,
          iconTheme: IconThemeData(color: DinixColors.onAppBar),
          leading: Builder(
            builder: (context) => IconButton(
              tooltip: 'Voltar',
              icon: const Icon(Icons.arrow_back_outlined),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          title: appText(
            widget.titulo.toUpperCase(),
            bold: true,
            color: DinixColors.onAppBar,
            fontSize: AppFontSizes.verySmall,
          ),
        ),
        body: widget.erro ??
            (widget.carregando ? appLoadingDinix() : _fluxo()),
      ),
    );
  }
}
