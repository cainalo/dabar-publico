part of 'screens.dart';

// ---------------------------------------------------------------------------
// Estudo da Eucaristia (Cainã, 2026-12-29): trilha guiada em
// 12 etapas — origem, desenvolvimento, teologia,
// transubstanciação, celebração atual, forma de comungar e
// requisitos — com progresso salvo no aparelho. Documentos
// só completos: aqui é estudo guiado honesto, com
// referências exatas para ler integral nas fontes oficiais;
// nenhum texto protegido é fingido de documento completo.
// Sem áudio: não há gravação Serena/Forte do estudo, e voz
// do aparelho nunca entra.
// ---------------------------------------------------------------------------

const _chaveProgressoEstudo = 'vld_estudo_eucaristia_v1';

Future<Set<String>> _carregarProgressoEstudo() async {
  final prefs = await SharedPreferences.getInstance();
  return (prefs.getStringList(_chaveProgressoEstudo) ?? const []).toSet();
}

Future<void> _salvarProgressoEstudo(Set<String> concluidas) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(_chaveProgressoEstudo, concluidas.toList());
}

const _coresEtapa = <Color>[
  ShemaColors.pastelDourado,
  ShemaColors.pastelAzul,
  ShemaColors.pastelVinho,
  ShemaColors.pastelOliva,
  ShemaColors.pastelTerracota,
  ShemaColors.pastelTijolo,
];

BoxDecoration _decoracaoImpasto(Color cor, {double raio = 24}) => BoxDecoration(
  image: DecorationImage(
    image: const AssetImage('assets/capas/impasto-clara-1.webp'),
    fit: BoxFit.cover,
    colorFilter: filtroTintaForte(cor),
  ),
  borderRadius: BorderRadius.circular(raio),
  boxShadow: sombrasFlutuantes(cor, elevacao: .7),
);

class EstudoScreen extends StatefulWidget {
  const EstudoScreen({super.key, required this.store});
  final ShemaStore store;
  @override
  State<EstudoScreen> createState() => _EstudoScreenState();
}

class _EstudoScreenState extends State<EstudoScreen> {
  Set<String> _concluidas = {};
  bool _carregado = false;

  @override
  void initState() {
    super.initState();
    _carregarProgressoEstudo().then((valor) {
      if (!mounted) return;
      setState(() {
        _concluidas = valor;
        _carregado = true;
      });
    });
  }

  int get _proxima {
    for (var i = 0; i < etapasEucaristia.length; i++) {
      if (!_concluidas.contains(etapasEucaristia[i].id)) return i;
    }
    return etapasEucaristia.length - 1;
  }

  Future<void> _abrirEtapa(int indice) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EtapaEstudoScreen(
          store: widget.store,
          indice: indice,
          concluidas: _concluidas,
          aoMudarProgresso: (novas) {
            setState(() => _concluidas = novas);
            unawaited(_salvarProgressoEstudo(novas));
          },
        ),
      ),
    );
    final valor = await _carregarProgressoEstudo();
    if (mounted) setState(() => _concluidas = valor);
  }

  Future<void> _reiniciar() async {
    final es = emEspanhol;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(es ? '¿Reiniciar el estudio?' : 'Reiniciar o estudo?'),
        content: Text(
          es
              ? 'Se borra el progreso guardado en este aparato.'
              : 'Apaga o progresso guardado neste aparelho.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(es ? 'Cancelar' : 'Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(es ? 'Reiniciar' : 'Reiniciar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    setState(() => _concluidas = {});
    await _salvarProgressoEstudo({});
  }

  @override
  Widget build(BuildContext context) {
    return _ReageIdioma(
      builder: (context) {
        final es = emEspanhol;
        final total = etapasEucaristia.length;
        final feitas = _concluidas.length;
        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(
                18,
                14,
                18,
                folgaBarraInferior,
              ),
              children: [
                Container(
                  decoration: _decoracaoImpasto(ShemaColors.pastelDourado),
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                  child: Column(
                    children: [
                      const IconePrincipalDesenho(
                        icone: IconePrincipal.estudo,
                        cor: ShemaColors.douradoClaro,
                        tamanho: 54,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        es ? 'La Eucaristía' : 'A Eucaristia',
                        textAlign: TextAlign.center,
                        style: estiloTitulo(30),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        es
                            ? 'Origen, historia, teología y vida'
                            : 'Origem, história, teologia e vida',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: ShemaColors.areia,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : feitas / total,
                          minHeight: 10,
                          backgroundColor: ShemaColors.creme,
                          valueColor: const AlwaysStoppedAnimation(
                            ShemaColors.douradoClaro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        es
                            ? '$feitas de $total etapas'
                            : '$feitas de $total etapas',
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: ShemaColors.marfim,
                        ),
                      ),
                      const SizedBox(height: 14),
                      BotaoPrincipal(
                        texto: feitas == 0
                            ? (es ? 'Empezar la etapa 1' : 'Começar a etapa 1')
                            : feitas >= total
                            ? (es ? 'Releer la síntesis' : 'Reler a síntese')
                            : (es
                                  ? 'Continuar en la etapa ${_proxima + 1}'
                                  : 'Continuar na etapa ${_proxima + 1}'),
                        icone: Icons.play_arrow,
                        altura: 56,
                        cor: ShemaColors.dourado,
                        onPressed: _carregado
                            ? () => unawaited(_abrirEtapa(_proxima))
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < etapasEucaristia.length; i++) ...[
                  _cartaoEtapa(i),
                  const SizedBox(height: 10),
                ],
                Container(
                  decoration: _decoracaoImpasto(ShemaColors.superficie),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Text(
                    es
                        ? 'Estudio guiado: cada etapa indica las referencias '
                              'exactas para leer los documentos íntegros en '
                              'las fuentes oficiales. Los textos completos '
                              'protegidos no se reproducen aquí como si '
                              'fueran el documento.'
                        : 'Estudo guiado: cada etapa indica as referências '
                              'exatas para ler os documentos integrais nas '
                              'fontes oficiais. Textos completos protegidos '
                              'não são reproduzidos aqui como se fossem o '
                              'documento.',
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                      fontSize: 15.5,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                      color: ShemaColors.marfim,
                    ),
                  ),
                ),
              ],
            ),
            BarraAuxiliarAbinhas(
              rotulo: es ? 'Estudio' : 'Estudo',
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => unawaited(_abrirEtapa(_proxima)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.play_arrow,
                            size: 24,
                            color: Color(0xFFFFF3DC),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            es ? 'Continuar' : 'Continuar',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFF3DC),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BuscaScreen(store: widget.store),
                      ),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(
                        Icons.search,
                        size: 24,
                        color: Color(0xFFFFF3DC),
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => unawaited(_reiniciar()),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(
                        Icons.restart_alt,
                        size: 24,
                        color: Color(0xFFFFF3DC),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _cartaoEtapa(int i) {
    final etapa = etapasEucaristia[i];
    final feita = _concluidas.contains(etapa.id);
    final cor = _coresEtapa[i % _coresEtapa.length];
    return Semantics(
      button: true,
      label: etapa.titulo,
      child: GestureDetector(
        onTap: () => unawaited(_abrirEtapa(i)),
        child: Container(
          decoration: _decoracaoImpasto(cor),
          padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: feita ? ShemaColors.douradoClaro : ShemaColors.creme,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: feita
                      ? const Icon(
                          Icons.check,
                          size: 26,
                          color: ShemaColors.creme,
                        )
                      : Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: ShemaColors.marfim,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(etapa.titulo, style: estiloTitulo(19)),
                    const SizedBox(height: 4),
                    Text(
                      '${etapa.referenciaLocal} · ${etapa.minutos} min',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ShemaColors.areia,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 28,
                color: ShemaColors.areia,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EtapaEstudoScreen extends StatefulWidget {
  const EtapaEstudoScreen({
    super.key,
    required this.store,
    required this.indice,
    required this.concluidas,
    required this.aoMudarProgresso,
  });
  final ShemaStore store;
  final int indice;
  final Set<String> concluidas;
  final ValueChanged<Set<String>> aoMudarProgresso;
  @override
  State<EtapaEstudoScreen> createState() => _EtapaEstudoScreenState();
}

class _EtapaEstudoScreenState extends State<EtapaEstudoScreen> {
  late final Set<String> _concluidas = {...widget.concluidas};

  EtapaEstudo get etapa => etapasEucaristia[widget.indice];
  bool get _feita => _concluidas.contains(etapa.id);

  void _alternarFeita() {
    setState(() {
      if (_feita) {
        _concluidas.remove(etapa.id);
      } else {
        _concluidas.add(etapa.id);
      }
    });
    widget.aoMudarProgresso({..._concluidas});
  }

  void _irPara(int indice) {
    if (indice < 0 || indice >= etapasEucaristia.length) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => EtapaEstudoScreen(
          store: widget.store,
          indice: indice,
          concluidas: _concluidas,
          aoMudarProgresso: widget.aoMudarProgresso,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ReageIdioma(
      builder: (context) {
        final es = emEspanhol;
        final cor = _coresEtapa[widget.indice % _coresEtapa.length];
        const texto = TextStyle(
          fontSize: 17,
          height: 1.55,
          color: ShemaColors.marfim,
        );
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              ListView(
                padding: EdgeInsets.fromLTRB(
                  18,
                  MediaQuery.paddingOf(context).top + 14,
                  18,
                  folgaBarraInferior,
                ),
                children: [
                  Container(
                    decoration: _decoracaoImpasto(cor),
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                    child: Column(
                      children: [
                        Text(
                          es
                              ? 'ETAPA ${widget.indice + 1} DE ${etapasEucaristia.length}'
                              : 'ETAPA ${widget.indice + 1} DE ${etapasEucaristia.length}',
                          style: estiloRotulo(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          etapa.titulo,
                          textAlign: TextAlign.center,
                          style: estiloTitulo(27),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${etapa.referenciaLocal} · ${etapa.minutos} min',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: ShemaColors.areia,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _cartaoTexto(etapa.abertura, texto),
                  for (final secao in etapa.secoes) ...[
                    const SizedBox(height: 12),
                    Container(
                      decoration: _decoracaoImpasto(ShemaColors.superficieAlta),
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(secao.titulo, style: estiloTitulo(20)),
                          const SizedBox(height: 10),
                          Text(
                            secao.texto,
                            textAlign: TextAlign.justify,
                            style: texto,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    decoration: _decoracaoImpasto(ShemaColors.pastelDourado),
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          es ? 'Para reparar' : 'Para reparar',
                          style: estiloTitulo(20),
                        ),
                        const SizedBox(height: 10),
                        for (final item in etapa.reparar)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 7),
                                  child: SizedBox(
                                    width: 10,
                                    height: 10,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: ShemaColors.douradoClaro,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text(item, style: texto)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: _decoracaoImpasto(ShemaColors.azulBarra),
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
                    child: Column(
                      children: [
                        Text(
                          etapa.citacao,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 19,
                            height: 1.45,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w700,
                            color: ShemaColors.creme,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          etapa.citacaoFonte,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: ShemaColors.dourado,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _cartaoTexto(
                    '${es ? 'Para la oración' : 'Para a oração'}: ${etapa.pergunta}',
                    texto,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: _decoracaoImpasto(ShemaColors.superficie),
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          es ? 'Leer íntegro' : 'Ler integral',
                          style: estiloTitulo(20),
                        ),
                        const SizedBox(height: 10),
                        for (final fonte in etapa.fontes)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.menu_book,
                                    size: 19,
                                    color: ShemaColors.douradoClaro,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text(fonte, style: texto)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  BotaoPrincipal(
                    texto: _feita
                        ? (es ? 'Etapa concluida' : 'Etapa concluída')
                        : (es
                              ? 'Marcar como concluida'
                              : 'Marcar como concluída'),
                    icone: _feita ? Icons.check_circle : Icons.check,
                    altura: 58,
                    cor: _feita ? ShemaColors.oliva : ShemaColors.dourado,
                    onPressed: _alternarFeita,
                  ),
                  if (widget.indice > 0) ...[
                    const SizedBox(height: 10),
                    BotaoPrincipal(
                      texto: es
                          ? 'Etapa ${widget.indice}: ${etapasEucaristia[widget.indice - 1].titulo}'
                          : 'Etapa ${widget.indice}: ${etapasEucaristia[widget.indice - 1].titulo}',
                      icone: Icons.arrow_back,
                      altura: 58,
                      cor: ShemaColors.pastelAzul,
                      onPressed: () => _irPara(widget.indice - 1),
                    ),
                  ],
                  if (widget.indice + 1 < etapasEucaristia.length) ...[
                    const SizedBox(height: 10),
                    BotaoPrincipal(
                      texto: es
                          ? 'Etapa ${widget.indice + 2}: ${etapasEucaristia[widget.indice + 1].titulo}'
                          : 'Etapa ${widget.indice + 2}: ${etapasEucaristia[widget.indice + 1].titulo}',
                      icone: Icons.arrow_forward,
                      altura: 58,
                      cor: ShemaColors.ceu,
                      onPressed: () => _irPara(widget.indice + 1),
                    ),
                  ],
                ],
              ),
              const BotaoVoltarSobreposto(),
            ],
          ),
        );
      },
    );
  }

  Widget _cartaoTexto(String valor, TextStyle estilo) => Container(
    decoration: _decoracaoImpasto(ShemaColors.superficieAlta),
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
    child: Text(valor, textAlign: TextAlign.justify, style: estilo),
  );
}
