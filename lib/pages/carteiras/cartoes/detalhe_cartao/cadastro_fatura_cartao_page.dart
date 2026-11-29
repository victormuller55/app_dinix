import 'package:app_dinix/function/app_formatters.dart';
import 'package:app_dinix/function/show_snackbar.dart';
import 'package:app_dinix/function/validators.dart';
import 'package:app_dinix/models/fatura_cartao_model.dart';
import 'package:app_dinix/services/fatura_cartao_service.dart';
import 'package:app_dinix/widgets/app_cadastro_style.dart';
import 'package:app_dinix/widgets/fluxo_etapas.dart';
import 'package:app_dinix/widgets/fluxo_etapas_widgets.dart';
import 'package:flutter/material.dart';

enum _Etapa { mes, valor }

const _nomesMes = [
  '',
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

class CadastroFaturaCartaoPage extends StatefulWidget {
  final String idCartao;
  final FaturaCartaoModel? fatura;
  final int? anoSugerido;
  final int? mesSugerido;

  const CadastroFaturaCartaoPage({
    super.key,
    required this.idCartao,
    this.fatura,
    this.anoSugerido,
    this.mesSugerido,
  });

  @override
  State<CadastroFaturaCartaoPage> createState() =>
      _CadastroFaturaCartaoPageState();
}

class _CadastroFaturaCartaoPageState extends State<CadastroFaturaCartaoPage> {
  final TextEditingController _valorController = TextEditingController();
  late int _ano;
  late int _mes;
  bool _carregando = false;

  bool get _isEdit => widget.fatura?.id != null;

  @override
  void initState() {
    super.initState();
    final agora = DateTime.now();
    _ano = widget.fatura?.ano ?? widget.anoSugerido ?? agora.year;
    _mes = widget.fatura?.mes ?? widget.mesSugerido ?? agora.month;
    _valorController.text = formataMoedaCampo(widget.fatura?.valor ?? 0);
  }

  Future<void> _salvar() async {
    final valor = parseValor(_valorController.text) ?? 0;

    setState(() => _carregando = true);
    try {
      if (_isEdit) {
        await atualizarValorFatura(
          FaturaCartaoModel(id: widget.fatura!.id, valor: valor),
        );
        showToastSuccess(message: 'Fatura atualizada');
      } else {
        await criarFaturaCartao(
          widget.idCartao,
          FaturaCartaoModel(ano: _ano, mes: _mes, valor: valor),
        );
        showToastSuccess(message: 'Fatura adicionada');
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      showAppErrorFromException(e);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  List<EtapaFluxo> _etapas() {
    return [
      // O mês de uma fatura salva não muda: ele vira o título da revisão.
      if (!_isEdit)
        EtapaFluxo(
          chave: _Etapa.mes,
          titulo: 'De qual mês é a fatura?',
          explicacao: 'O mês em que essa fatura vence.',
          conteudo: () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cadastroCampoInteiro(
                titulo: 'Mês',
                valor: _mes,
                min: 1,
                max: 12,
                onChanged: (v) => setState(() => _mes = v),
                rotulo: (v) => _nomesMes[v],
              ),
              cadastroCampoInteiro(
                titulo: 'Ano',
                valor: _ano,
                min: 2020,
                max: 2100,
                onChanged: (v) => setState(() => _ano = v),
              ),
            ],
          ),
          revisao: {'Mês': '${_nomesMes[_mes]} de $_ano'},
        ),
      EtapaFluxo(
        chave: _Etapa.valor,
        titulo: 'Qual é o valor da fatura?',
        explicacao: 'Digite o valor ou use os botões para somar.',
        conteudo: () => ValorEtapa(
          controller: _valorController,
          onChanged: () => setState(() {}),
        ),
        revisao: {
          'Valor da fatura': formataMoeda(parseValor(_valorController.text)),
        },
        validar: () => validateValorOpcional(_valorController.text),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return FluxoEtapas(
      titulo: _isEdit ? 'Editar fatura' : 'Nova fatura',
      etapas: _etapas,
      edicao: _isEdit,
      tituloRevisao: _isEdit
          ? widget.fatura?.rotuloMes ?? ''
          : 'Está tudo certo?',
      tituloSalvar: _isEdit ? 'Salvar' : 'Adicionar fatura',
      onSalvar: _salvar,
      salvando: _carregando,
    );
  }

  @override
  void dispose() {
    _valorController.dispose();
    super.dispose();
  }
}
