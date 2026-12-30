part of 'screens.dart';

// ---------------------------------------------------------------------------
// Busca unificada (2026-12-28): um campo impasto só para
// Conteúdo, Bíblia, Orações e Santos, sobre o índice puro de
// busca.dart. Filtros Tudo/Conteúdo/Bíblia/Orações/Santos em
// pílulas de tinta, resultados agrupados em cards arredondados
// e toque abrindo o destino de verdade (publicação interna,
// capítulo no versículo, oração, perfil do santo).
//
// Regras que esta tela não quebra:
// - Tags e apelidos são internos de ranking: nunca aparecem
//   aqui (nem a seção do Conteúdo, que também é interna).
// - Referência bíblica ("Lucas 1,5", "Juan 3,16") vem pinada
//   pelo índice e ganha botão para ler a referência inteira.
// - Santo só com perfil completo (sem par na base) e oração
//   sem store abrem folha com o texto, em vez de cair numa
//   página errada ou não fazer nada.
// ---------------------------------------------------------------------------

/// Quem integra pode interceptar o toque num resultado:
/// devolver `true` assume a abertura; `false` (ou callback
/// ausente) usa o destino padrão desta tela.
typedef AoAbrirResultadoBusca = bool Function(
  BuildContext context,
  ResultadoBusca resultado,
);

Color _corGrupoBusca(GrupoBusca grupo) => switch (grupo) {
  GrupoBusca.conteudo => ShemaColors.azul,
  GrupoBusca.biblia => ShemaColors.terracota,
  GrupoBusca.estudo => ShemaColors.douradoClaro,
  GrupoBusca.oracoes => ShemaColors.vinho,
  GrupoBusca.santos => ShemaColors.dourado,
};

IconData _iconeGrupoBusca(GrupoBusca grupo) => switch (grupo) {
  GrupoBusca.conteudo => Icons.auto_stories,
  GrupoBusca.biblia => Icons.menu_book,
  GrupoBusca.estudo => Icons.local_drink,
  GrupoBusca.oracoes => Icons.volunteer_activism,
  GrupoBusca.santos => Icons.emoji_events,
};

String _rotuloGrupoBusca(GrupoBusca grupo) => switch (grupo) {
  GrupoBusca.conteudo => textos.navConteudo,
  GrupoBusca.biblia => textos.navBiblia,
  GrupoBusca.estudo => textos.navEstudo,
  GrupoBusca.oracoes => textos.oracoesBusca,
  GrupoBusca.santos => textos.santos,
};

/// Folha de texto arredondada sobre o impasto: destino
/// honesto quando não há página própria para abrir (oração
/// sem store, santo só com perfil completo, item guardado
/// que saiu do catálogo). [blocos] são (rótulo, texto); rótulo
/// vazio mostra só o texto, justificado.
Future<void> _mostrarFolhaTexto(
  BuildContext context, {
  required String titulo,
  String subtitulo = '',
  required List<(String, String)> blocos,
  Color cor = ShemaColors.dourado,
}) {
  final es = emEspanhol;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (contexto) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(contexto).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(contexto).height * .86,
        ),
        child: Vidro(
          cor: ShemaColors.superficieAlta,
          raio: const BorderRadius.vertical(top: Radius.circular(30)),
          alphaTopo: .98,
          alphaBase: .95,
          elevacao: 1.4,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(26),
                ),
                if (subtitulo.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitulo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ShemaColors.areia,
                    ),
                  ),
                ],
                for (final (rotulo, texto) in blocos)
                  if (texto.trim().isNotEmpty) ...[
                    const SizedBox(height: 18),
                    if (rotulo.isNotEmpty) ...[
                      Text(rotulo, style: estiloRotulo()),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      texto.trim(),
                      textAlign: TextAlign.justify,
                      style: const TextStyle(
                        fontSize: 16.5,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                        color: ShemaColors.marfim,
                      ),
                    ),
                  ],
                const SizedBox(height: 24),
                BotaoPrincipal(
                  texto: es ? 'Cerrar' : 'Fechar',
                  icone: Icons.close,
                  altura: 54,
                  cor: cor,
                  onPressed: () => Navigator.of(contexto).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Abre a oração: página própria quando há store; sem store,
/// folha com português e latim inteiros.
void _abrirOracaoDestino(
  BuildContext context,
  Oracao oracao, {
  ShemaStore? store,
}) {
  if (store != null) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OracaoScreen(store: store, oracao: oracao),
      ),
    );
    return;
  }
  final es = emEspanhol;
  unawaited(
    _mostrarFolhaTexto(
      context,
      titulo: oracao.titulo,
      subtitulo: oracao.tituloLatim == oracao.titulo ? '' : oracao.tituloLatim,
      cor: ShemaColors.vinho,
      blocos: [
        (es ? 'Portugués' : 'Português', oracao.portugues),
        (es ? 'Latín' : 'Latim', oracao.latim),
      ],
    ),
  );
}

/// Abre o santo pelo nome tradicional português: perfil
/// próprio quando ele está na base; santo só com perfil
/// completo abre folha com bio, história e oração dele —
/// nunca o perfil de outro santo.
void _abrirSantoDestino(
  BuildContext context,
  String nome, {
  SantoCompleto? completo,
}) {
  if (santoInfoPorNome(nome) != null) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            HistoriaSantoScreen(decoracao: decoracaoDoDia(), santoNome: nome),
      ),
    );
    return;
  }
  final perfil = completo ?? santoCompletoPorNome(nome);
  final es = emEspanhol;
  unawaited(
    _mostrarFolhaTexto(
      context,
      titulo: nome,
      subtitulo: perfil?.localAnos ?? '',
      blocos: [
        ('', perfil?.bio ?? ''),
        (
          es ? 'Historia' : 'História',
          (perfil?.historia ?? const <String>[]).join('\n\n'),
        ),
        (es ? 'Oración' : 'Oração', perfil?.oracao ?? ''),
        (es ? 'Atributos' : 'Atributos', perfil?.atributos ?? ''),
      ],
    ),
  );
}

class BuscaScreen extends StatefulWidget {
  const BuscaScreen({
    super.key,
    this.store,
    this.indice,
    this.aoAbrirResultado,
    this.consultaInicial = '',
    this.autofocus = true,
    this.prepararBiblia = true,
  });

  /// Para abrir oração e leitura da Bíblia nas páginas delas.
  final ShemaStore? store;

  /// Índice injetável (teste/integração); sem ele vale o
  /// compartilhado de busca.dart.
  final IndiceBusca? indice;

  /// Interceptação opcional do toque; ver [AoAbrirResultadoBusca].
  final AoAbrirResultadoBusca? aoAbrirResultado;

  final String consultaInicial;
  final bool autofocus;

  /// Carregar a Bíblia e entregá-la ao índice ao abrir.
  /// Desligar só quando quem integra já entregou a Bíblia ao
  /// índice injetado (ou em teste sem assets).
  final bool prepararBiblia;

  @override
  State<BuscaScreen> createState() => _BuscaScreenState();
}

class _BuscaScreenState extends State<BuscaScreen> {
  late final _controlador = TextEditingController(text: widget.consultaInicial);
  GrupoBusca? _filtro;
  RespostaBusca? _resposta;
  bool _preparando = true;
  bool _bibliaFalhou = false;
  Timer? _debounce;

  IndiceBusca get _indice => widget.indice ?? IndiceBusca.compartilhado;

  @override
  void initState() {
    super.initState();
    unawaited(_preparar());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controlador.dispose();
    super.dispose();
  }

  /// Aquece o índice em fatias (a Bíblia inteira são ~35 mil
  /// versículos) sem travar um quadro. Se a Bíblia não
  /// carregar, a busca segue honesta com os outros grupos.
  Future<void> _preparar() async {
    if (widget.prepararBiblia) {
      try {
        final biblia = await Biblia.carregar();
        _indice.definirBiblia(biblia);
      } catch (_) {
        _bibliaFalhou = true;
      }
    }
    try {
      await _indice.aquecerAssincrono();
    } catch (_) {
      // Índice em memória não deveria falhar; se falhar, a
      // primeira busca força a montagem e mostra o que houver.
    }
    if (!mounted) return;
    setState(() => _preparando = false);
    if (_controlador.text.trim().isNotEmpty) _buscarAgora();
  }

  void _aoMudarTexto(String _) {
    setState(() {}); // botão de limpar acompanha o texto
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 240), _buscarAgora);
  }

  void _buscarAgora() {
    final consulta = _controlador.text.trim();
    if (consulta.isEmpty) {
      if (_resposta != null) setState(() => _resposta = null);
      return;
    }
    // Ainda aquecendo: a consulta fica no campo e roda
    // sozinha quando o índice ficar pronto (_preparar).
    if (_preparando) return;
    final resposta = _indice.buscar(
      consulta,
      tetoPorGrupo: _filtro == null ? 6 : 40,
      grupos: _filtro == null ? null : {_filtro!},
    );
    if (mounted) setState(() => _resposta = resposta);
  }

  void _trocarFiltro(GrupoBusca? filtro) {
    if (_filtro == filtro) return;
    setState(() => _filtro = filtro);
    _debounce?.cancel();
    _buscarAgora();
  }

  void _limpar() {
    _debounce?.cancel();
    _controlador.clear();
    setState(() => _resposta = null);
  }

  void _usarSugestao(String termo) {
    _controlador.text = termo;
    _controlador.selection = TextSelection.collapsed(offset: termo.length);
    setState(() {});
    _debounce?.cancel();
    _buscarAgora();
  }

  void _abrirResultado(ResultadoBusca resultado) {
    if (widget.aoAbrirResultado?.call(context, resultado) == true) return;
    final documento = resultado.documento;
    switch (documento.grupo) {
      case GrupoBusca.conteudo:
        final publicacao = documento.publicacao;
        if (publicacao != null) _abrirPublicacao(context, publicacao);
      case GrupoBusca.biblia:
        final versiculo = documento.versiculo;
        if (versiculo != null) {
          unawaited(_abrirVersiculo(context, versiculo, store: widget.store));
        }
      case GrupoBusca.estudo:
        final etapa = documento.etapaEstudo;
        final store = widget.store;
        if (etapa != null && store != null) {
          final indice = etapasEucaristia.indexOf(etapa);
          unawaited(
            _carregarProgressoEstudo().then((concluidas) {
              if (!mounted) return;
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EtapaEstudoScreen(
                    store: store,
                    indice: indice,
                    concluidas: concluidas,
                    aoMudarProgresso: (novas) =>
                        unawaited(_salvarProgressoEstudo(novas)),
                  ),
                ),
              );
            }),
          );
        }
      case GrupoBusca.oracoes:
        final oracao = documento.oracao;
        if (oracao != null) {
          _abrirOracaoDestino(context, oracao, store: widget.store);
        }
      case GrupoBusca.santos:
        _abrirSantoDestino(
          context,
          documento.titulo,
          completo: documento.santoCompleto,
        );
    }
  }

  void _lerReferencia(RespostaBusca resposta) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LeituraBibliaScreen(
          titulo: resposta.consulta,
          versiculos: resposta.versiculosReferencia,
          store: widget.store,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IdiomaApp>(
      valueListenable: idiomaAtual,
      builder: (context, _, _) {
        final es = emEspanhol;
        return Scaffold(
          body: FundoShema(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Cabecalho(titulo: textos.buscar),
                      const SizedBox(height: 10),
                      _campoBusca(es),
                      const SizedBox(height: 12),
                      _filtros(es),
                    ],
                  ),
                ),
                Expanded(child: _corpo(es)),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Campo impasto em pílula: tinta clara marcada, lupa
  /// dourada e limpar só quando há texto.
  Widget _campoBusca(bool es) {
    final temTexto = _controlador.text.isNotEmpty;
    return Semantics(
      textField: true,
      label: textos.buscar,
      child: Vidro(
        cor: ShemaColors.superficieAlta,
        raio: BorderRadius.circular(999),
        elevacao: 1.1,
        bordaCor: ShemaColors.dourado.withValues(alpha: .55),
        padding: const EdgeInsets.only(left: 18, right: 6),
        child: Row(
          children: [
            const Icon(Icons.search, size: 26, color: ShemaColors.douradoClaro),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                key: const ValueKey('campo-busca'),
                controller: _controlador,
                autofocus: widget.autofocus,
                textInputAction: TextInputAction.search,
                onChanged: _aoMudarTexto,
                onSubmitted: (_) {
                  _debounce?.cancel();
                  _buscarAgora();
                },
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: ShemaColors.marfim,
                ),
                decoration: InputDecoration(
                  hintText: textos.buscarDica,
                  hintStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ShemaColors.areia,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            if (temTexto)
              IconButton(
                key: const ValueKey('limpar-busca'),
                tooltip: es ? 'Limpiar' : 'Limpar',
                onPressed: _limpar,
                icon: const Icon(
                  Icons.close,
                  size: 24,
                  color: ShemaColors.areia,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _filtros(bool es) {
    Widget chip(GrupoBusca? grupo, String texto, IconData icone, Color cor) {
      final selecionado = _filtro == grupo;
      final frente = selecionado ? corTextoSobreVidro(cor) : ShemaColors.marfim;
      final raio = BorderRadius.circular(999);
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Semantics(
          button: true,
          selected: selecionado,
          label: texto,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: ValueKey('filtro-busca-${grupo?.name ?? 'tudo'}'),
              onTap: () => _trocarFiltro(grupo),
              borderRadius: raio,
              child: Ink(
                decoration: decoracaoVidro(
                  cor: selecionado ? cor : ShemaColors.superficie,
                  raio: raio,
                  alphaTopo: selecionado ? .96 : .62,
                  alphaBase: selecionado ? .88 : .5,
                  elevacao: selecionado ? 1.1 : .5,
                  bordaCor: selecionado ? cor : null,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icone, size: 18, color: frente),
                    const SizedBox(width: 7),
                    Text(
                      texto,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: frente,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip(null, textos.tudo, Icons.all_inclusive, ShemaColors.oliva),
          for (final grupo in GrupoBusca.values)
            chip(
              grupo,
              _rotuloGrupoBusca(grupo),
              _iconeGrupoBusca(grupo),
              _corGrupoBusca(grupo),
            ),
        ],
      ),
    );
  }

  Widget _corpo(bool es) {
    final consulta = _controlador.text.trim();
    if (consulta.isEmpty) return _convite(es);
    if (_preparando) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: ShemaColors.douradoClaro),
            const SizedBox(height: 16),
            Text(
              es ? 'Preparando la búsqueda…' : 'Preparando a busca…',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ShemaColors.marfim,
              ),
            ),
          ],
        ),
      );
    }
    final resposta = _resposta;
    if (resposta == null) return _convite(es);
    final gruposComResultado = [
      for (final grupo in GrupoBusca.values)
        if (resposta.grupo(grupo).isNotEmpty) grupo,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, folgaBarraInferior),
      children: [
        if (_bibliaFalhou &&
            (_filtro == null || _filtro == GrupoBusca.biblia)) ...[
          _avisoBiblia(es),
          const SizedBox(height: 14),
        ],
        if (gruposComResultado.isEmpty)
          _semResultado(es, consulta)
        else
          for (final grupo in gruposComResultado) ...[
            _cabecalhoGrupo(es, grupo, resposta),
            const SizedBox(height: 10),
            for (final resultado in resposta.grupo(grupo)) ...[
              _CardResultadoBusca(
                resultado: resultado,
                onTap: () => _abrirResultado(resultado),
              ),
              const SizedBox(height: 10),
            ],
            if (_filtro == null &&
                resposta.totaisPorGrupo[grupo]! >
                    resposta.grupo(grupo).length) ...[
              BotaoPrincipal(
                texto:
                    '${es ? 'Ver todos en' : 'Ver todos em'} '
                    '${_rotuloGrupoBusca(grupo)} '
                    '(${resposta.totaisPorGrupo[grupo]})',
                icone: _iconeGrupoBusca(grupo),
                altura: 50,
                cor: _corGrupoBusca(grupo),
                onPressed: () => _trocarFiltro(grupo),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget _avisoBiblia(bool es) {
    return ShemaCard(
      cor: ShemaColors.pastelTerracota,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          const Icon(
            Icons.menu_book,
            size: 24,
            color: ShemaColors.douradoClaro,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              es
                  ? 'La Biblia no cargó ahora; Contenido, Oraciones '
                        'y Santos siguen en la búsqueda.'
                  : 'A Bíblia não carregou agora; Conteúdo, Orações '
                        'e Santos seguem na busca.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.35,
                fontWeight: FontWeight.w700,
                color: ShemaColors.marfim,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cabecalhoGrupo(bool es, GrupoBusca grupo, RespostaBusca resposta) {
    final cor = _corGrupoBusca(grupo);
    final total = resposta.totaisPorGrupo[grupo] ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: decoracaoVidro(
                cor: cor,
                raio: BorderRadius.circular(999),
                alphaTopo: .94,
                alphaBase: .86,
                elevacao: .6,
              ),
              child: Icon(
                _iconeGrupoBusca(grupo),
                size: 20,
                color: corTextoSobreVidro(cor),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _rotuloGrupoBusca(grupo),
                style: estiloTitulo(21),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Selo(texto: '$total', cor: cor),
          ],
        ),
        if (grupo == GrupoBusca.biblia && resposta.referenciaDetectada) ...[
          const SizedBox(height: 10),
          BotaoPrincipal(
            texto: es ? 'Leer la referencia' : 'Ler a referência',
            icone: Icons.menu_book,
            altura: 52,
            cor: ShemaColors.azul,
            onPressed: () => _lerReferencia(resposta),
          ),
        ],
      ],
    );
  }

  Widget _convite(bool es) {
    final sugestoes = es
        ? const ['Ángelus', 'Salmo 23', 'Ave María', 'San Francisco']
        : const ['Angelus', 'Salmo 23', 'Ave Maria', 'São Francisco'];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, folgaBarraInferior),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SimboloShema(tamanho: 84),
            const SizedBox(height: 18),
            Text(
              es ? '¿Qué buscas?' : 'O que você procura?',
              textAlign: TextAlign.center,
              style: estiloTitulo(24),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final sugestao in sugestoes)
                  _ChipSugestaoBusca(
                    texto: sugestao,
                    onTap: () => _usarSugestao(sugestao),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _semResultado(bool es, String consulta) {
    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: Column(
        children: [
          const Icon(
            Icons.search_off,
            size: 52,
            color: ShemaColors.douradoClaro,
          ),
          const SizedBox(height: 16),
          Text(
            es
                ? 'Nada encontrado para “$consulta”'
                : 'Nada encontrado para “$consulta”',
            textAlign: TextAlign.center,
            style: estiloTitulo(21),
          ),
          const SizedBox(height: 10),
          Text(
            es
                ? 'Prueba otra palabra o una referencia, como Lucas 1,5.'
                : 'Tente outra palavra ou uma referência, como Lucas 1,5.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: ShemaColors.areia,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipSugestaoBusca extends StatelessWidget {
  const _ChipSugestaoBusca({required this.texto, required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(999);
    return Semantics(
      button: true,
      label: texto,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: raio,
          child: Ink(
            decoration: decoracaoVidro(
              cor: ShemaColors.superficie,
              raio: raio,
              alphaTopo: .66,
              alphaBase: .52,
              elevacao: .5,
              bordaCor: ShemaColors.dourado.withValues(alpha: .5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: ShemaColors.marfim,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Card de um resultado: capa real no Conteúdo, medalhão de
/// tinta nos outros grupos, título, linha secundária honesta
/// (data, latim, local do santo — nunca seção nem tag) e o
/// trecho em volta do acerto.
class _CardResultadoBusca extends StatelessWidget {
  const _CardResultadoBusca({required this.resultado, required this.onTap});

  final ResultadoBusca resultado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final documento = resultado.documento;
    final grupo = documento.grupo;
    final cor = _corGrupoBusca(grupo);
    final publicacao = documento.publicacao;

    final titulo = grupo == GrupoBusca.conteudo && emEspanhol
        ? (documento.tituloAlternativo.isNotEmpty
              ? documento.tituloAlternativo
              : documento.titulo)
        : documento.titulo;
    final subtitulo = switch (grupo) {
      // Seção do Conteúdo é interna: a linha secundária é a data.
      GrupoBusca.conteudo => publicacao?.dataFormatada ?? '',
      // Referência já diz o livro; subtítulo seria repetição.
      GrupoBusca.biblia => '',
      GrupoBusca.estudo ||
      GrupoBusca.oracoes ||
      GrupoBusca.santos => documento.subtitulo,
    };
    final trecho = grupo == GrupoBusca.conteudo
        ? (publicacao != null && publicacao.citacaoAtual.isNotEmpty
              ? publicacao.citacaoAtual
              : resultado.trecho)
        : resultado.trecho;

    Widget medalhao() => Container(
      width: 54,
      height: 54,
      decoration: decoracaoVidro(
        cor: cor,
        raio: BorderRadius.circular(18),
        alphaTopo: .94,
        alphaBase: .86,
        elevacao: .6,
      ),
      child: Icon(
        _iconeGrupoBusca(grupo),
        size: 27,
        color: corTextoSobreVidro(cor),
      ),
    );

    return Semantics(
      button: true,
      label: titulo,
      child: ShemaCard(
        key: ValueKey('resultado-busca-${documento.id}'),
        cor: ShemaColors.superficieAlta,
        raio: 24,
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (publicacao != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  publicacao.capa,
                  width: 54,
                  height: 68,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => medalhao(),
                ),
              )
            else
              medalhao(),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                      color: ShemaColors.marfim,
                    ),
                  ),
                  if (subtitulo.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: ShemaColors.areia,
                      ),
                    ),
                  ],
                  if (trecho.trim().isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      trecho.trim(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: ShemaColors.marfim.withValues(alpha: .85),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Icon(
                Icons.arrow_forward_ios,
                size: 17,
                color: ShemaColors.areia,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
