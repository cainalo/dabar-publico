part of 'screens.dart';

// ---------------------------------------------------------------------------
// Bíblia com ferramentas: tocar num versículo abre marcar com cores,
// sublinhar, favoritar, escrever nota, copiar e partilhar a citação.
// Busca, marcações, favoritos, notas e histórico, tudo paginado e salvo
// no aparelho. Sem letrinha explicativa: títulos e ações.
// ---------------------------------------------------------------------------

Color corDaMarcacao(CorMarcacao cor) => switch (cor) {
  CorMarcacao.dourado => ShemaColors.dourado,
  CorMarcacao.tijolo => ShemaColors.tijolo,
  CorMarcacao.oliva => ShemaColors.oliva,
  CorMarcacao.azul => ShemaColors.azul,
  CorMarcacao.vinho => ShemaColors.vinho,
};

void _avisar(BuildContext context, String texto) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
}

/// Linha de páginas: ‹ 2 de 7 ›.
Widget _paginador({
  required int pagina,
  required int total,
  required ValueChanged<int> aoMudar,
}) {
  if (total <= 1) return const SizedBox(height: 48);
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        icon: const Icon(Icons.chevron_left, size: 30),
        tooltip: 'Página anterior',
        onPressed: pagina == 0 ? null : () => aoMudar(pagina - 1),
      ),
      Text('${pagina + 1} de $total'),
      IconButton(
        icon: const Icon(Icons.chevron_right, size: 30),
        tooltip: 'Página seguinte',
        onPressed: pagina >= total - 1 ? null : () => aoMudar(pagina + 1),
      ),
    ],
  );
}

void _abrirCapitulo(
  BuildContext context,
  LivroBiblia livro,
  int capitulo, {
  int? versiculo,
  bool substituir = false,
  ShemaStore? store,
}) {
  final rota = MaterialPageRoute<void>(
    builder: (_) => LeituraBibliaScreen(
      titulo: '${livro.nome} $capitulo',
      versiculos: livro.versiculosDoCapitulo(capitulo),
      livro: livro,
      capitulo: capitulo,
      versiculoInicial: versiculo,
      store: store,
    ),
  );
  if (substituir) {
    Navigator.of(context).pushReplacement(rota);
  } else {
    Navigator.of(context).push(rota);
  }
}

/// Abre o capítulo do versículo, já na página dele. É assim que busca,
/// marcações e histórico voltam ao texto.
Future<void> _abrirVersiculo(
  BuildContext context,
  Versiculo versiculo, {
  ShemaStore? store,
}) async {
  final biblia = await Biblia.carregar();
  final livro = biblia.porCodigo(versiculo.livroCodigo);
  if (livro == null || !context.mounted) return;
  _abrirCapitulo(
    context,
    livro,
    versiculo.capitulo,
    versiculo: versiculo.numero,
    store: store,
  );
}

class BibliaScreen extends StatefulWidget {
  const BibliaScreen({super.key, this.store});

  /// Para abrir a página do canto completa (gravar, gravações)
  /// a partir da folha do versículo.
  final ShemaStore? store;

  @override
  State<BibliaScreen> createState() => _BibliaScreenState();
}

class _BibliaScreenState extends State<BibliaScreen> {
  /// Criado uma vez: recriar o futuro a cada reconstrução fazia o
  /// FutureBuilder voltar a esperar (e reconstruir a grade) à toa.
  late final Future<Biblia> _biblia = Biblia.carregar();

  @override
  void initState() {
    super.initState();
    BibliaMarcacoes.instancia.carregar();
  }

  @override
  Widget build(BuildContext context) {
    final marcacoes = BibliaMarcacoes.instancia;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        seguroTopo: false,
        child: RolagemFlutuante(
          recortarAbaixoCabecalho: true,
          respiroTopo: 2,
          folgaTopoInicial: 188,
          topo: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sem título com o nome da página no topo (Cainã,
              // 25/12/2026 15:37): botões e livros, direto.
              ListenableBuilder(
                listenable: marcacoes,
                builder: (context, _) {
                  final ultima = marcacoes.ultimaLeitura;
                  if (ultima == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BotaoPrincipal(
                      texto: 'Continuar · ${ultima.titulo}',
                      iconeDabar: IconePrincipal.fita,
                      altura: 56,
                      cor: ShemaColors.dourado,
                      onPressed: () => _abrirVersiculo(
                        context,
                        Versiculo(
                          ultima.capitulo,
                          ultima.versiculo,
                          '',
                          livroCodigo: ultima.livroCodigo,
                          livroNome: ultima.livroNome,
                        ),
                        store: widget.store,
                      ),
                    ),
                  );
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Buscar',
                      iconeDabar: IconePrincipal.busca,
                      compacto: true,
                      altura: 52,
                      cor: ShemaColors.azul,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              BuscaBibliaScreen(store: widget.store),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Marcações',
                      iconeDabar: IconePrincipal.fita,
                      compacto: true,
                      altura: 52,
                      cor: ShemaColors.vinho,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MarcacoesScreen(store: widget.store),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Histórico',
                      iconeDabar: IconePrincipal.ampulheta,
                      compacto: true,
                      altura: 52,
                      cor: ShemaColors.oliva,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _HistoricoScreen(store: widget.store),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          builder: (context, folgaTopo, folgaBase) => FutureBuilder<Biblia>(
            future: _biblia,
            builder: (context, foto) {
              if (!foto.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final livros = foto.data!.livros;
              // 46 livros do Antigo Testamento, 27 do Novo.
              final antigo = livros.take(46).toList();
              final novo = livros.skip(46).toList();
              Widget secao(String titulo, List<LivroBiblia> lista) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                    child: Center(child: Text(titulo, style: estiloTitulo(21))),
                  ),
                  for (final livro in lista)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: SizedBox(
                        height: 54,
                        child: ShemaCard(
                          // Teste do Cainã: livro em card
                          // transparente sobre a caverna.
                          alpha: .26,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => _CapitulosScreen(
                                livro: livro,
                                store: widget.store,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Selo(texto: livro.abrev),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  livro.nome,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Text(
                                '${livro.capitulos.length}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: ShemaColors.areia,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
              return ListView(
                // Os livros passam atrás do título e dos
                // botões flutuantes ao rolar.
                padding: EdgeInsets.fromLTRB(
                  18,
                  folgaTopo,
                  18,
                  folgaBarraInferior,
                ),
                children: [
                  secao('Antigo Testamento', antigo),
                  secao('Novo Testamento', novo),
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CapitulosScreen extends StatefulWidget {
  const _CapitulosScreen({required this.livro, this.store});
  final LivroBiblia livro;
  final ShemaStore? store;

  @override
  State<_CapitulosScreen> createState() => _CapitulosScreenState();
}

class _CapitulosScreenState extends State<_CapitulosScreen> {
  int _pagina = 0;

  @override
  void initState() {
    super.initState();
    BibliaMarcacoes.instancia.carregar();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.livro.capitulos.length;
    final marcacoes = BibliaMarcacoes.instancia;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              Cabecalho(titulo: widget.livro.nome),
              Expanded(
                child: ListenableBuilder(
                  listenable: marcacoes,
                  builder: (context, _) => LayoutBuilder(
                    builder: (context, limites) {
                      final colunas = limites.maxWidth > 560 ? 12 : 5;
                      final celula =
                          (limites.maxWidth - (colunas - 1) * 8) / colunas;
                      final linhas = math.max(
                        1,
                        ((limites.maxHeight - 48 + 8) / (celula + 8)).floor(),
                      );
                      final porPagina = colunas * linhas;
                      final paginas = math.max(1, (total / porPagina).ceil());
                      final pagina = _pagina.clamp(0, paginas - 1);
                      final inicio = pagina * porPagina;
                      final fim = math.min(total, inicio + porPagina);
                      return Column(
                        children: [
                          Expanded(
                            child: GridView.count(
                              crossAxisCount: colunas,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              physics: const NeverScrollableScrollPhysics(),
                              children: [
                                for (var c = inicio; c < fim; c++)
                                  ShemaCard(
                                    padding: EdgeInsets.zero,
                                    onTap: () => _abrirCapitulo(
                                      context,
                                      widget.livro,
                                      c + 1,
                                      store: widget.store,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${c + 1}',
                                          style: estiloTitulo(19),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                                marcacoes.capituloTemMarcacao(
                                                  widget.livro.codigo,
                                                  c + 1,
                                                )
                                                ? ShemaColors.dourado
                                                : Colors.transparent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          _paginador(
                            pagina: pagina,
                            total: paginas,
                            aoMudar: (p) => setState(() => _pagina = p),
                          ),
                        ],
                      );
                    },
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

/// Leitura com rolagem: cada capítulo numa página. Tocar num versículo seleciona
/// e abre as ferramentas: cores, sublinhar, favorito, nota, copiar e
/// partilhar a citação. Segurar num versículo começa a seleção de uma
/// faixa (uma leitura completa, por exemplo): tocar noutro versículo
/// estende a faixa até ele e a barra de baixo abre os comentários de
/// todos juntos, em ordem. Serve o capítulo, a Liturgia e a preparação.
class LeituraBibliaScreen extends StatefulWidget {
  const LeituraBibliaScreen({
    super.key,
    required this.titulo,
    required this.versiculos,
    this.livro,
    this.capitulo,
    this.versiculoInicial,
    this.store,
  });
  final String titulo;
  final List<Versiculo> versiculos;

  /// Livro e capítulo, quando a leitura é um capítulo inteiro:
  /// ligam anterior/seguinte capítulo.
  final LivroBiblia? livro;
  final int? capitulo;

  /// Versículo onde abrir (busca, marcações, continuar).
  final int? versiculoInicial;

  /// Para a página do canto aberta pela folha do versículo.
  final ShemaStore? store;

  @override
  State<LeituraBibliaScreen> createState() => _LeituraBibliaScreenState();
}

class _LeituraBibliaScreenState extends State<LeituraBibliaScreen> {
  String? _selecionado;
  bool _registrado = false;
  final _chaveInicial = GlobalKey();

  /// Seleção de faixa: índice onde começou (segurar) e chaves dos
  /// versículos acesos. Tocar noutro versículo estende até ele.
  int? _ancoraFaixa;
  final _faixa = <String>{};

  bool get _selecionandoFaixa => _ancoraFaixa != null;

  List<Versiculo> get _versiculosDaFaixa => [
    for (final versiculo in widget.versiculos)
      if (_faixa.contains(versiculo.chave)) versiculo,
  ];

  BibliaMarcacoes get _marcacoes => BibliaMarcacoes.instancia;

  @override
  void initState() {
    super.initState();
    _marcacoes.carregar();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.versiculos.isNotEmpty && !_registrado) {
        _registrado = true;
        final alvo = widget.versiculos.firstWhere(
          (v) => v.numero == widget.versiculoInicial,
          orElse: () => widget.versiculos.first,
        );
        _marcacoes.registrarLeitura(alvo);
      }
      final contexto = _chaveInicial.currentContext;
      if (contexto != null) {
        Scrollable.ensureVisible(
          contexto,
          alignment: 0.15,
          duration: const Duration(milliseconds: 350),
        );
      }
    });
  }

  Future<void> _tocarVersiculo(Versiculo versiculo) async {
    if (_selecionandoFaixa) {
      _estenderFaixa(versiculo);
      return;
    }
    setState(() => _selecionado = versiculo.chave);
    await _mostrarAcoesVersiculo(context, versiculo, store: widget.store);
  }

  /// Segurar começa a faixa neste versículo.
  void _comecarFaixa(Versiculo versiculo) {
    HapticFeedback.selectionClick();
    setState(() {
      _ancoraFaixa = widget.versiculos.indexOf(versiculo);
      _faixa
        ..clear()
        ..add(versiculo.chave);
      _selecionado = null;
    });
  }

  /// Tocar durante a seleção estende a faixa da âncora até aqui,
  /// para cima ou para baixo, sempre contínua.
  void _estenderFaixa(Versiculo versiculo) {
    final ancora = _ancoraFaixa;
    if (ancora == null) return;
    final alvo = widget.versiculos.indexOf(versiculo);
    final inicio = math.min(ancora, alvo);
    final fim = math.max(ancora, alvo);
    setState(() {
      _faixa
        ..clear()
        ..addAll([
          for (var i = inicio; i <= fim; i++) widget.versiculos[i].chave,
        ]);
    });
  }

  /// A leitura inteira de uma vez: capítulo ou leitura da Liturgia.
  void _selecionarTudo() {
    setState(() {
      _ancoraFaixa = 0;
      _faixa
        ..clear()
        ..addAll([for (final versiculo in widget.versiculos) versiculo.chave]);
    });
  }

  void _cancelarFaixa() {
    setState(() {
      _ancoraFaixa = null;
      _faixa.clear();
    });
  }

  Future<void> _verComentariosDaFaixa() async {
    final selecionados = _versiculosDaFaixa;
    if (selecionados.isEmpty) return;
    await _mostrarComentariosDaFaixa(
      context,
      selecionados,
      store: widget.store,
    );
  }

  /// Barra da seleção: cancelar e Tudo nas extremidades, a faixa ao
  /// centro e Comentários como ação — simétrica, sem letrinha.
  Widget _barraDaFaixa() {
    final selecionados = _versiculosDaFaixa;
    final comentarios = comentariosDaSelecao([
      for (final versiculo in selecionados)
        if (versiculo.temLivro)
          (
            livro: versiculo.livroCodigo,
            capitulo: versiculo.capitulo,
            numero: versiculo.numero,
          ),
    ]);
    return Vidro(
      cor: Color.lerp(ShemaColors.superficie, ShemaColors.dourado, 0.14)!,
      raio: BorderRadius.circular(24),
      alphaTopo: 0.97,
      alphaBase: 0.92,
      elevacao: 1.2,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${referenciaDaFaixa(selecionados)} · '
            '${comentarios.length == 1 ? '1 comentário' : '${comentarios.length} comentários'}',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: estiloTitulo(17, cor: ShemaColors.douradoClaro),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close, size: 28),
                tooltip: 'Cancelar seleção',
                onPressed: _cancelarFaixa,
              ),
              const SizedBox(width: 2),
              Expanded(
                child: _BotaoAcao(
                  texto: 'Tudo',
                  icone: Icons.select_all,
                  onPressed: _selecionarTudo,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: BotaoPrincipal(
                  texto: 'Comentários',
                  icone: Icons.local_fire_department,
                  altura: 54,
                  cor: ShemaColors.dourado,
                  onPressed: _verComentariosDaFaixa,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _blocoVersiculo(Versiculo versiculo) {
    final marcacao = _marcacoes.de(versiculo);
    final cor = marcacao?.cor;
    final fundo = cor == null
        ? Colors.transparent
        : Color.lerp(corDaMarcacao(cor), ShemaColors.noite, 0.52)!;
    final selecionado = _selecionado == versiculo.chave;
    final naFaixa = _faixa.contains(versiculo.chave);
    // Chama dourada: há comentário da passagem. Nota azul: há canto
    // nascido dela. Dá para ver enquanto lê; tocar abre a folha.
    final temComentario =
        versiculo.temLivro &&
        versiculoTemComentario(
          versiculo.livroCodigo,
          versiculo.capitulo,
          versiculo.numero,
        );
    return Padding(
      key: versiculo.numero == widget.versiculoInicial ? _chaveInicial : null,
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _tocarVersiculo(versiculo),
          onLongPress: () => _comecarFaixa(versiculo),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            // Sem anel: o selecionado acende em vidro vivo com halo
            // na cor da marcação (ou dourado); o só marcado fica um
            // véu tingido, sem sombra para não pesar na leitura.
            // Na faixa, todos acendem dourados juntos.
            decoration: naFaixa
                ? decoracaoVidro(
                    cor: ShemaColors.pastelDourado,
                    raio: BorderRadius.circular(16),
                    alphaTopo: 0.92,
                    alphaBase: 0.80,
                    elevacao: 1.15,
                  )
                : selecionado
                ? decoracaoVidro(
                    cor: cor == null
                        ? ShemaColors.pastelDourado
                        : Color.lerp(
                            corDaMarcacao(cor),
                            ShemaColors.noite,
                            0.34,
                          )!,
                    raio: BorderRadius.circular(16),
                    alphaTopo: 0.92,
                    alphaBase: 0.80,
                    elevacao: 1.15,
                  )
                : cor == null
                ? BoxDecoration(borderRadius: BorderRadius.circular(16))
                : decoracaoVidro(
                    cor: fundo,
                    raio: BorderRadius.circular(16),
                    alphaTopo: 0.78,
                    alphaBase: 0.62,
                    sombra: false,
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  textAlign: TextAlign.justify,
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'ShemaSerif',
                      color: ShemaColors.marfim,
                      fontSize: 18,
                      height: 1.55,
                      decoration: marcacao?.sublinhado == true
                          ? TextDecoration.underline
                          : null,
                      decorationColor: ShemaColors.douradoClaro,
                      decorationThickness: 2,
                    ),
                    children: [
                      TextSpan(
                        text: '${versiculo.numero} ',
                        style: const TextStyle(
                          color: ShemaColors.douradoClaro,
                          fontWeight: FontWeight.w900,
                          fontSize: 14.5,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      TextSpan(text: versiculo.texto.trim()),
                      if (temComentario) ...[
                        const TextSpan(text: '\u00A0'),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (temComentario)
                                Tooltip(
                                  message: 'Comentário deste versículo',
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _tocarVersiculo(versiculo),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      child: IconeComentarioVersiculo(),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (marcacao?.favorito == true) ...[
                        const TextSpan(text: ' '),
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            Icons.star,
                            size: 18,
                            color: ShemaColors.dourado,
                          ),
                        ),
                      ],
                      if ((marcacao?.nota.trim() ?? '').isNotEmpty) ...[
                        const TextSpan(text: ' '),
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            Icons.edit_note,
                            size: 19,
                            color: ShemaColors.ceu,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if ((marcacao?.nota.trim() ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5, left: 2),
                    child: Text(
                      marcacao!.nota.trim(),
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontStyle: FontStyle.italic,
                        color: ShemaColors.areia,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final livro = widget.livro;
    final capitulo = widget.capitulo;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        seguroTopo: false,
        child: RolagemFlutuante(
          margem: 20,
          folgaTopoInicial: 90,
          folgaBaseInicial: 110,
          topo: Cabecalho(
            titulo: widget.titulo,
            acao: IconButton(
              icon: const Icon(Icons.bookmark, size: 27),
              tooltip: 'Marcações',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MarcacoesScreen(store: widget.store),
                ),
              ),
            ),
          ),
          base: _selecionandoFaixa
              ? _barraDaFaixa()
              : (livro != null && capitulo != null)
              ? Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Capítulo anterior',
                        altura: 52,
                        cor: ShemaColors.azul,
                        onPressed: capitulo <= 1
                            ? null
                            : () => _abrirCapitulo(
                                context,
                                livro,
                                capitulo - 1,
                                substituir: true,
                                store: widget.store,
                              ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Próximo capítulo',
                        altura: 52,
                        cor: ShemaColors.dourado,
                        onPressed: capitulo >= livro.capitulos.length
                            ? null
                            : () => _abrirCapitulo(
                                context,
                                livro,
                                capitulo + 1,
                                substituir: true,
                                store: widget.store,
                              ),
                      ),
                    ),
                  ],
                )
              : null,
          builder: (context, folgaTopo, folgaBase) => ListenableBuilder(
            listenable: _marcacoes,
            builder: (context, _) => widget.versiculos.isEmpty
                ? const _Vazio(icone: IconePrincipal.biblia, texto: 'Sem texto')
                : SingleChildScrollView(
                    // Texto corrido direto sobre o fundo, sem card
                    // atrás (Cainã, 2026-12-22), passando atrás do
                    // cabeçalho e dos botões flutuantes ao rolar; as
                    // folgas medidas fazem o começo e o fim pararem
                    // inteiros.
                    padding: EdgeInsets.fromLTRB(14, folgaTopo, 14, folgaBase),
                    // Coluna inteira, não lista preguiçosa: abrir
                    // já num versículo (busca, marcações, canto)
                    // precisa dele montado para rolar até ele, e
                    // um capítulo cabe montado de uma vez.
                    child: Column(
                      children: [
                        for (final versiculo in widget.versiculos)
                          _blocoVersiculo(versiculo),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Folha de ferramentas do versículo tocado.
Future<void> _mostrarAcoesVersiculo(
  BuildContext context,
  Versiculo versiculo, {
  ShemaStore? store,
}) async {
  final marcacoes = BibliaMarcacoes.instancia;
  // Abre já; a folha atualiza quando as marcações acabarem de carregar.
  marcacoes.carregar();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (folha) => Vidro(
      cor: Color.lerp(ShemaColors.superficie, ShemaColors.dourado, 0.14)!,
      raio: const BorderRadius.vertical(top: Radius.circular(28)),
      alphaTopo: 0.97,
      alphaBase: 0.92,
      elevacao: 1.4,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: marcacoes,
          builder: (context, _) {
            final marcacao = marcacoes.de(versiculo);
            final comentarios = versiculo.temLivro
                ? comentariosDoVersiculo(
                    versiculo.livroCodigo,
                    versiculo.capitulo,
                    versiculo.numero,
                  )
                : const <ComentarioVersiculo>[];
            final largura = MediaQuery.sizeOf(context).width - 36;
            final colunas = largura > 560 ? 3 : 2;
            final acoes = <Widget>[
              _BotaoAcao(
                texto: 'Sublinhar',
                icone: Icons.format_underlined,
                ativo: marcacao?.sublinhado == true,
                onPressed: () => marcacoes.alternarSublinhado(versiculo),
              ),
              _BotaoAcao(
                texto: 'Favoritar',
                icone: marcacao?.favorito == true
                    ? Icons.star
                    : Icons.star_border,
                ativo: marcacao?.favorito == true,
                onPressed: () => marcacoes.alternarFavorito(versiculo),
              ),
              _BotaoAcao(
                texto: (marcacao?.nota.trim() ?? '').isEmpty
                    ? 'Escrever nota'
                    : 'Editar nota',
                icone: Icons.edit_note,
                ativo: (marcacao?.nota.trim() ?? '').isNotEmpty,
                onPressed: () {
                  Navigator.of(folha).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _NotaScreen(versiculo: versiculo),
                    ),
                  );
                },
              ),
              _BotaoAcao(
                texto: 'Copiar citação',
                icone: Icons.content_copy,
                onPressed: () async {
                  await copiarCitacao(versiculo.citacao);
                  if (folha.mounted) Navigator.of(folha).pop();
                  if (context.mounted) _avisar(context, 'Citação copiada');
                },
              ),
              _BotaoAcao(
                texto: 'Partilhar citação',
                icone: Icons.share,
                onPressed: () async {
                  Navigator.of(folha).pop();
                  final partilhou = await partilharCitacao(versiculo.citacao);
                  if (!partilhou) {
                    await copiarCitacao(versiculo.citacao);
                    if (context.mounted) _avisar(context, 'Citação copiada');
                  }
                },
              ),
              _BotaoAcao(
                texto: 'Limpar marcações',
                icone: Icons.cleaning_services,
                onPressed: marcacao == null
                    ? null
                    : () => marcacoes.remover(marcacao),
              ),
            ];
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.86,
              ),
              child: SingleChildScrollView(
                child: SizedBox(
                  width: largura,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              versiculo.referencia,
                              style: estiloTitulo(
                                23,
                                cor: ShemaColors.douradoClaro,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 28),
                            tooltip: 'Fechar',
                            onPressed: () => Navigator.of(folha).pop(),
                          ),
                        ],
                      ),
                      Text(
                        versiculo.texto.trim(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, height: 1.35),
                      ),
                      for (final comentario in comentarios) ...[
                        const SizedBox(height: 14),
                        _CardComentario(comentario: comentario),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final cor in CorMarcacao.values)
                            _CirculoCor(
                              cor: corDaMarcacao(cor),
                              nome: cor.nome,
                              escolhido: marcacao?.cor == cor,
                              onTap: () => marcacoes.definirCor(
                                versiculo,
                                marcacao?.cor == cor ? null : cor,
                              ),
                            ),
                          _CirculoCor(
                            cor: ShemaColors.superficieAlta,
                            nome: 'Sem cor',
                            escolhido: marcacao?.cor == null,
                            icone: Icons.block,
                            onTap: () => marcacoes.definirCor(versiculo, null),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      for (var i = 0; i < acoes.length; i += colunas) ...[
                        Row(
                          children: [
                            for (var j = i; j < i + colunas; j++) ...[
                              if (j > i) const SizedBox(width: 10),
                              Expanded(
                                child: j < acoes.length
                                    ? acoes[j]
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                        if (i + colunas < acoes.length)
                          const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// Referência de uma faixa selecionada: "Lucas 1,46-55" no mesmo
/// capítulo, "Lucas 1,46–2,7" atravessando capítulos e, entre
/// livros, a primeira e a última referência.
String referenciaDaFaixa(List<Versiculo> versiculos) {
  if (versiculos.isEmpty) return '';
  final primeiro = versiculos.first;
  final ultimo = versiculos.last;
  if (primeiro.chave == ultimo.chave) return primeiro.referencia;
  if (primeiro.livroCodigo == ultimo.livroCodigo &&
      primeiro.livroNome.isNotEmpty) {
    if (primeiro.capitulo == ultimo.capitulo) {
      return '${primeiro.livroNome} ${primeiro.capitulo},'
          '${primeiro.numero}-${ultimo.numero}';
    }
    return '${primeiro.livroNome} ${primeiro.capitulo},${primeiro.numero}'
        '–${ultimo.capitulo},${ultimo.numero}';
  }
  return '${primeiro.referencia} – ${ultimo.referencia}';
}

/// Folha da faixa selecionada: os comentários de todos os versículos
/// juntos, na ordem da leitura, e os cantos nascidos dela.
Future<void> _mostrarComentariosDaFaixa(
  BuildContext context,
  List<Versiculo> selecionados, {
  ShemaStore? store,
}) async {
  final faixa = [
    for (final versiculo in selecionados)
      if (versiculo.temLivro)
        (
          livro: versiculo.livroCodigo,
          capitulo: versiculo.capitulo,
          numero: versiculo.numero,
        ),
  ];
  final comentarios = comentariosDaSelecao(faixa);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (folha) => Vidro(
      cor: Color.lerp(ShemaColors.superficie, ShemaColors.dourado, 0.14)!,
      raio: const BorderRadius.vertical(top: Radius.circular(28)),
      alphaTopo: 0.97,
      alphaBase: 0.92,
      elevacao: 1.4,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.86,
          ),
          child: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width - 36,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 48),
                      Expanded(
                        child: Text(
                          referenciaDaFaixa(selecionados),
                          textAlign: TextAlign.center,
                          style: estiloTitulo(
                            23,
                            cor: ShemaColors.douradoClaro,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 28),
                        tooltip: 'Fechar',
                        onPressed: () => Navigator.of(folha).pop(),
                      ),
                    ],
                  ),
                  if (comentarios.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 22),
                      child: Text(
                        'Ainda sem comentário nesta passagem',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16.5, height: 1.4),
                      ),
                    ),
                  for (final comentario in comentarios) ...[
                    const SizedBox(height: 14),
                    _CardComentario(comentario: comentario),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Comentário da passagem na folha do versículo: chama, título,
/// texto e quem assina, direto sobre o fundo da folha, sem card
/// atrás (Cainã, 2026-12-22).
class _CardComentario extends StatelessWidget {
  const _CardComentario({required this.comentario});

  final ComentarioVersiculo comentario;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const IconeComentarioVersiculo(tamanho: 27),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                comentario.titulo,
                style: estiloTitulo(20, cor: ShemaColors.douradoClaro),
              ),
            ),
            Text(
              comentario.referencia,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: ShemaColors.areia,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          comentario.texto,
          textAlign: TextAlign.justify,
          style: const TextStyle(
            fontSize: 16.5,
            height: 1.48,
            color: ShemaColors.marfim,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          comentario.autor,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
            color: ShemaColors.douradoClaro,
          ),
        ),
      ],
    );
  }
}

class _CirculoCor extends StatelessWidget {
  const _CirculoCor({
    required this.cor,
    required this.nome,
    required this.escolhido,
    required this.onTap,
    this.icone,
  });

  final Color cor;
  final String nome;
  final bool escolhido;
  final VoidCallback onTap;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: nome,
      child: Tooltip(
        message: nome,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          // Sem anel: o escolhido cresce um fio, acende o halo na
          // própria cor e mostra o check; os outros flutuam baixos.
          child: AnimatedScale(
            scale: escolhido ? 1.14 : 1,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: Container(
              width: 48,
              height: 48,
              decoration: decoracaoVidro(
                cor: cor,
                raio: BorderRadius.circular(999),
                alphaTopo: escolhido ? 1 : 0.94,
                alphaBase: escolhido ? 0.94 : 0.86,
                elevacao: escolhido ? 1.5 : 0.55,
              ),
              child: Icon(
                icone ?? (escolhido ? Icons.check : null),
                color: corTextoSobre(cor),
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotaoAcao extends StatelessWidget {
  const _BotaoAcao({
    required this.texto,
    required this.icone,
    required this.onPressed,
    this.ativo = false,
  });

  final String texto;
  final IconData icone;
  final VoidCallback? onPressed;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      // Ativo acende dourado vivo; inativo é vidro escuro flutuante.
      child: _BotaoVidro(
        texto: texto,
        icone: icone,
        onPressed: onPressed,
        cor: ativo ? ShemaColors.dourado : ShemaColors.superficieAlta,
        frente: ativo ? ShemaColors.tinta : ShemaColors.marfim,
      ),
    );
  }
}

/// Botão secundário preenchido de vidro, sem borda: pílula
/// translúcida com sombra macia na própria cor. Desligado apaga o
/// vidro e o texto, sem perder o lugar.
class _BotaoVidro extends StatelessWidget {
  const _BotaoVidro({
    required this.texto,
    required this.onPressed,
    required this.cor,
    required this.frente,
    this.icone,
  });

  final String texto;
  final VoidCallback? onPressed;
  final Color cor;
  final Color frente;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final ativo = onPressed != null;
    final frenteEfetiva = ativo ? frente : frente.withValues(alpha: 0.45);
    return Semantics(
      button: true,
      enabled: ativo,
      child: Vidro(
        cor: cor,
        raio: BorderRadius.circular(999),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: onPressed,
        alphaTopo: ativo ? 0.96 : 0.42,
        alphaBase: ativo ? 0.88 : 0.34,
        elevacao: ativo ? 0.85 : 0.3,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icone != null) ...[
              Icon(icone, size: 22, color: frenteEfetiva),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  texto,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: frenteEfetiva,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Escrever no versículo: nota guardada junto dele.
class _NotaScreen extends StatefulWidget {
  const _NotaScreen({required this.versiculo});
  final Versiculo versiculo;

  @override
  State<_NotaScreen> createState() => _NotaScreenState();
}

class _NotaScreenState extends State<_NotaScreen> {
  late final TextEditingController _controlador = TextEditingController(
    text: BibliaMarcacoes.instancia.de(widget.versiculo)?.nota ?? '',
  );

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _salvar(String nota) {
    final mensageiro = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    BibliaMarcacoes.instancia.definirNota(widget.versiculo, nota);
    mensageiro.showSnackBar(
      SnackBar(
        content: Text(nota.trim().isEmpty ? 'Nota apagada' : 'Nota salva'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tinhaNota = _controlador.text.trim().isNotEmpty;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Cabecalho(titulo: 'Nota · ${widget.versiculo.referencia}'),
              // Versículo direto sobre o fundo, sem card atrás.
              Text(
                widget.versiculo.texto.trim(),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16.5, height: 1.4),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: _controlador,
                  autofocus: true,
                  expands: true,
                  maxLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(fontSize: 17, height: 1.4),
                  decoration: _decoracaoCampo('Escreva sua nota'),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (tinhaNota) ...[
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: _BotaoVidro(
                          texto: 'Apagar nota',
                          icone: Icons.delete_outline,
                          onPressed: () => _salvar(''),
                          cor: ShemaColors.tijolo,
                          frente: corTextoSobre(ShemaColors.tijolo),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Salvar nota',
                      icone: Icons.check,
                      altura: 56,
                      cor: ShemaColors.dourado,
                      onPressed: () => _salvar(_controlador.text),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Busca por palavra ou referência ("amor", "Lucas 1,5", "Sl 23").
class BuscaBibliaScreen extends StatefulWidget {
  const BuscaBibliaScreen({super.key, this.store});
  final ShemaStore? store;

  @override
  State<BuscaBibliaScreen> createState() => BuscaBibliaScreenState();
}

enum _FiltroTestamento { todos, antigo, novo }

class BuscaBibliaScreenState extends State<BuscaBibliaScreen> {
  final _controlador = TextEditingController();
  List<Versiculo>? _resultados;
  Biblia? _biblia;
  int _total = 0;
  bool _ehReferencia = false;
  String _termo = '';
  int _pagina = 0;
  bool _buscando = false;
  _FiltroTestamento _testamento = _FiltroTestamento.todos;
  List<String> _recentes = const [];

  static const _chaveRecentes = 'busca_biblia_recentes';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(
          () => _recentes = prefs.getStringList(_chaveRecentes) ?? const [],
        );
      }
    });
  }

  Future<void> _guardarRecente(String termo) async {
    final recentes = [
      termo,
      ..._recentes.where((r) => r.toLowerCase() != termo.toLowerCase()),
    ].take(6).toList();
    if (mounted) setState(() => _recentes = recentes);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_chaveRecentes, recentes);
  }

  /// Resultados já filtrados pelo Testamento escolhido.
  List<Versiculo> get _filtrados {
    final resultados = _resultados ?? const <Versiculo>[];
    final biblia = _biblia;
    if (_testamento == _FiltroTestamento.todos || biblia == null) {
      return resultados;
    }
    return [
      for (final v in resultados)
        if ((_testamento == _FiltroTestamento.antigo) ==
            (biblia.indiceDoLivro(v.livroCodigo) < 46))
          v,
    ];
  }

  /// Texto do resultado com a palavra procurada em dourado.
  TextSpan _destacar(String texto) {
    const estilo = TextStyle(fontSize: 15, height: 1.3);
    final palavras = normalizarTexto(_termo)
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.length >= 2)
        .toList();
    if (palavras.isEmpty || _ehReferencia) {
      return TextSpan(text: texto, style: estilo);
    }
    final normalizado = normalizarTexto(texto);
    // Intervalos de cada palavra procurada, sem sobrepor.
    final intervalos = <(int, int)>[];
    for (final palavra in palavras) {
      var inicio = 0;
      while (true) {
        final achado = normalizado.indexOf(palavra, inicio);
        if (achado < 0) break;
        intervalos.add((achado, achado + palavra.length));
        inicio = achado + palavra.length;
      }
    }
    intervalos.sort((a, b) => a.$1.compareTo(b.$1));
    final trechos = <TextSpan>[];
    var inicio = 0;
    for (final (de, ate) in intervalos) {
      if (de < inicio) continue;
      if (de > inicio) {
        trechos.add(TextSpan(text: texto.substring(inicio, de)));
      }
      trechos.add(
        TextSpan(
          text: texto.substring(de, ate),
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: ShemaColors.douradoClaro,
          ),
        ),
      );
      inicio = ate;
    }
    if (trechos.isEmpty) return TextSpan(text: texto, style: estilo);
    if (inicio < texto.length) {
      trechos.add(TextSpan(text: texto.substring(inicio)));
    }
    return TextSpan(style: estilo, children: trechos);
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    final termo = _controlador.text.trim();
    if (termo.isEmpty || _buscando) return;
    setState(() => _buscando = true);
    unawaited(_guardarRecente(termo));
    final biblia = await Biblia.carregar();
    _biblia = biblia;
    final referencia = termo.contains(RegExp(r'\d'))
        ? biblia.resolver(termo)
        : const <Versiculo>[];
    if (!mounted) return;
    setState(() {
      _buscando = false;
      _termo = termo;
      _pagina = 0;
      if (referencia.isNotEmpty) {
        _ehReferencia = true;
        _resultados = referencia;
        _total = referencia.length;
      } else {
        _ehReferencia = false;
        final busca = biblia.buscarTexto(termo);
        _resultados = busca.versiculos;
        _total = busca.total;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final resultados = _resultados == null ? null : _filtrados;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Cabecalho(titulo: 'Buscar na Bíblia'),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controlador,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _buscar(),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: _decoracaoCampo('Palavra ou referência'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 118,
                    child: BotaoPrincipal(
                      texto: 'Buscar',
                      iconeDabar: IconePrincipal.busca,
                      altura: 56,
                      cor: ShemaColors.dourado,
                      onPressed: _buscando ? null : _buscar,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (resultados != null && !_ehReferencia) ...[
                Row(
                  children: [
                    for (final (filtro, rotulo) in const [
                      (_FiltroTestamento.todos, 'Toda a Bíblia'),
                      (_FiltroTestamento.antigo, 'Antigo'),
                      (_FiltroTestamento.novo, 'Novo'),
                    ]) ...[
                      if (filtro != _FiltroTestamento.todos)
                        const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: _BotaoVidro(
                            texto: rotulo,
                            onPressed: () => setState(() {
                              _testamento = filtro;
                              _pagina = 0;
                            }),
                            cor: _testamento == filtro
                                ? ShemaColors.dourado
                                : ShemaColors.superficieAlta,
                            frente: _testamento == filtro
                                ? ShemaColors.tinta
                                : ShemaColors.marfim,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: resultados == null
                    ? _recentes.isEmpty
                          ? const _Vazio(
                              icone: IconePrincipal.busca,
                              texto: 'O que você procura?',
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Buscas recentes',
                                  style: estiloTitulo(
                                    20,
                                    cor: ShemaColors.douradoClaro,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final recente in _recentes)
                                      _ChipSecao(
                                        rotulo: recente,
                                        ativo: false,
                                        aoTocar: () {
                                          _controlador.text = recente;
                                          _buscar();
                                        },
                                      ),
                                  ],
                                ),
                              ],
                            )
                    : resultados.isEmpty
                    ? const _Vazio(
                        icone: IconePrincipal.busca,
                        texto: 'Nada encontrado',
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _ehReferencia
                                ? 'Referência · $_total '
                                      '${_total == 1 ? 'versículo' : 'versículos'}'
                                : _testamento == _FiltroTestamento.todos
                                ? '$_total '
                                      '${_total == 1 ? 'resultado' : 'resultados'}'
                                      '${_total > resultados.length ? ' · primeiros ${resultados.length}' : ''}'
                                : '${resultados.length} '
                                      '${resultados.length == 1 ? 'resultado' : 'resultados'}',
                            style: estiloTitulo(
                              20,
                              cor: ShemaColors.douradoClaro,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (_ehReferencia) ...[
                            BotaoPrincipal(
                              texto: 'Ler a referência',
                              icone: Icons.menu_book,
                              altura: 52,
                              cor: ShemaColors.azul,
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => LeituraBibliaScreen(
                                    titulo: _termo,
                                    versiculos: resultados,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, limites) {
                                const alturaCard = 92.0;
                                final porPagina = math.max(
                                  1,
                                  ((limites.maxHeight - 48 + 8) /
                                          (alturaCard + 8))
                                      .floor(),
                                );
                                final paginas = math.max(
                                  1,
                                  (resultados.length / porPagina).ceil(),
                                );
                                final pagina = _pagina.clamp(0, paginas - 1);
                                final visiveis = resultados
                                    .skip(pagina * porPagina)
                                    .take(porPagina)
                                    .toList();
                                return Column(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          for (final versiculo in visiveis)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 8,
                                              ),
                                              child: SizedBox(
                                                height: alturaCard,
                                                child: ShemaCard(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 10,
                                                      ),
                                                  onTap: () => _abrirVersiculo(
                                                    context,
                                                    versiculo,
                                                    store: widget.store,
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        versiculo.referencia,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          fontSize: 15.5,
                                                          color: ShemaColors
                                                              .douradoClaro,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Text.rich(
                                                        _destacar(
                                                          versiculo.texto
                                                              .trim(),
                                                        ),
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    _paginador(
                                      pagina: pagina,
                                      total: paginas,
                                      aoMudar: (p) =>
                                          setState(() => _pagina = p),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _FiltroMarcacoes { todas, favoritos, notas, marcadas }

/// Marcações, favoritos e notas, paginados. Tocar volta ao versículo.
class MarcacoesScreen extends StatefulWidget {
  const MarcacoesScreen({super.key, this.store});
  final ShemaStore? store;

  @override
  State<MarcacoesScreen> createState() => MarcacoesScreenState();
}

class MarcacoesScreenState extends State<MarcacoesScreen> {
  _FiltroMarcacoes _filtro = _FiltroMarcacoes.todas;
  int _pagina = 0;
  final _busca = TextEditingController();
  CorMarcacao? _cor;
  bool _porLivro = false;

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  /// Mesma regra dos Cantos: filtros escondidos, botão redondo
  /// embaixo à esquerda mostra/esconde no topo abaixo do título.
  bool _filtrosVisiveis = false;

  @override
  void initState() {
    super.initState();
    BibliaMarcacoes.instancia.carregar();
  }

  Widget _circuloFiltroCor(CorMarcacao? cor) {
    final ativa = _cor == cor;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Tooltip(
        message: cor?.nome ?? 'Todas as cores',
        child: GestureDetector(
          onTap: () => setState(() {
            _cor = cor;
            _pagina = 0;
          }),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cor == null
                  ? ShemaColors.superficieAlta
                  : corDaMarcacao(cor),
              border: Border.all(
                color: ativa
                    ? ShemaColors.marfim
                    : ShemaColors.marfim.withValues(alpha: .3),
                width: ativa ? 3 : 1.5,
              ),
            ),
            child: cor == null
                ? const Icon(Icons.close, size: 20, color: ShemaColors.marfim)
                : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final marcacoes = BibliaMarcacoes.instancia;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Cabecalho(titulo: 'Marcações'),
                  if (_filtrosVisiveis) ...[
                    Row(
                      children: [
                        for (final (filtro, rotulo) in const [
                          (_FiltroMarcacoes.todas, 'Todas'),
                          (_FiltroMarcacoes.favoritos, 'Favoritos'),
                          (_FiltroMarcacoes.notas, 'Notas'),
                          (_FiltroMarcacoes.marcadas, 'Marcadas'),
                        ]) ...[
                          if (filtro != _FiltroMarcacoes.todas)
                            const SizedBox(width: 8),
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              // Escolhido dourado vivo com halo; os outros,
                              // vidro escuro — seleção sem anel.
                              child: _BotaoVidro(
                                texto: rotulo,
                                onPressed: () => setState(() {
                                  _filtro = filtro;
                                  _pagina = 0;
                                }),
                                cor: _filtro == filtro
                                    ? ShemaColors.dourado
                                    : ShemaColors.superficieAlta,
                                frente: _filtro == filtro
                                    ? ShemaColors.tinta
                                    : ShemaColors.marfim,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _busca,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() => _pagina = 0),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: _decoracaoCampo('Palavra, nota ou livro'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _circuloFiltroCor(null),
                        for (final cor in CorMarcacao.values)
                          _circuloFiltroCor(cor),
                        const Spacer(),
                        SizedBox(
                          width: 104,
                          child: _BotaoVidro(
                            texto: _porLivro ? 'Por livro' : 'Recentes',
                            onPressed: () => setState(() {
                              _porLivro = !_porLivro;
                              _pagina = 0;
                            }),
                            cor: _porLivro
                                ? ShemaColors.dourado
                                : ShemaColors.superficieAlta,
                            frente: _porLivro
                                ? ShemaColors.tinta
                                : ShemaColors.marfim,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  Expanded(
                    child: ListenableBuilder(
                      listenable: marcacoes,
                      builder: (context, _) {
                        final base = switch (_filtro) {
                          _FiltroMarcacoes.todas => marcacoes.todas,
                          _FiltroMarcacoes.favoritos => marcacoes.favoritos,
                          _FiltroMarcacoes.notas => marcacoes.comNota,
                          _FiltroMarcacoes.marcadas => marcacoes.marcadas,
                        };
                        var lista = filtrarMarcacoes(
                          base,
                          busca: _busca.text,
                          cor: _cor,
                        );
                        if (_porLivro) {
                          lista = [
                            for (final grupo in agruparMarcacoesPorLivro(lista))
                              ...grupo.$2,
                          ];
                        }
                        if (lista.isEmpty) {
                          return _Vazio(
                            icone: IconePrincipal.fita,
                            texto: switch (_filtro) {
                              _FiltroMarcacoes.favoritos => 'Sem favoritos',
                              _FiltroMarcacoes.notas => 'Sem notas',
                              _ => 'Sem marcações',
                            },
                          );
                        }
                        return LayoutBuilder(
                          builder: (context, limites) {
                            const alturaCard = 116.0;
                            final porPagina = math.max(
                              1,
                              ((limites.maxHeight - 48 + 8) / (alturaCard + 8))
                                  .floor(),
                            );
                            final paginas = math.max(
                              1,
                              (lista.length / porPagina).ceil(),
                            );
                            final pagina = _pagina.clamp(0, paginas - 1);
                            final visiveis = lista
                                .skip(pagina * porPagina)
                                .take(porPagina)
                                .toList();
                            return Column(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      for (final marcacao in visiveis)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: SizedBox(
                                            height: alturaCard,
                                            child: ShemaCard(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    14,
                                                    10,
                                                    6,
                                                    10,
                                                  ),
                                              onTap: () => _abrirVersiculo(
                                                context,
                                                marcacao.versiculo,
                                                store: widget.store,
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Row(
                                                          children: [
                                                            if (marcacao.cor !=
                                                                null) ...[
                                                              Container(
                                                                width: 14,
                                                                height: 14,
                                                                decoration: BoxDecoration(
                                                                  color:
                                                                      corDaMarcacao(
                                                                        marcacao
                                                                            .cor!,
                                                                      ),
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  boxShadow: [
                                                                    BoxShadow(
                                                                      color: corDaMarcacao(
                                                                        marcacao
                                                                            .cor!,
                                                                      ).withValues(alpha: 0.65),
                                                                      blurRadius:
                                                                          7,
                                                                      spreadRadius:
                                                                          1,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                width: 7,
                                                              ),
                                                            ],
                                                            Flexible(
                                                              child: Text(
                                                                marcacao
                                                                    .referencia,
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w900,
                                                                  fontSize:
                                                                      15.5,
                                                                  color: ShemaColors
                                                                      .douradoClaro,
                                                                  decoration:
                                                                      marcacao
                                                                          .sublinhado
                                                                      ? TextDecoration
                                                                            .underline
                                                                      : null,
                                                                  decorationColor:
                                                                      ShemaColors
                                                                          .douradoClaro,
                                                                  decorationThickness:
                                                                      2,
                                                                ),
                                                              ),
                                                            ),
                                                            if (marcacao
                                                                .favorito)
                                                              const Padding(
                                                                padding:
                                                                    EdgeInsets.only(
                                                                      left: 6,
                                                                    ),
                                                                child: Icon(
                                                                  Icons.star,
                                                                  size: 18,
                                                                  color: ShemaColors
                                                                      .dourado,
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                        const SizedBox(
                                                          height: 3,
                                                        ),
                                                        Text(
                                                          marcacao.texto.trim(),
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 14.5,
                                                                height: 1.28,
                                                              ),
                                                        ),
                                                        if (marcacao.nota
                                                            .trim()
                                                            .isNotEmpty)
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets.only(
                                                                  top: 3,
                                                                ),
                                                            child: Text(
                                                              marcacao.nota
                                                                  .trim(),
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: const TextStyle(
                                                                fontSize: 14.5,
                                                                fontStyle:
                                                                    FontStyle
                                                                        .italic,
                                                                color:
                                                                    ShemaColors
                                                                        .areia,
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.delete_outline,
                                                      size: 25,
                                                    ),
                                                    tooltip: 'Apagar marcação',
                                                    onPressed: () {
                                                      marcacoes.remover(
                                                        marcacao,
                                                      );
                                                      _avisar(
                                                        context,
                                                        'Marcação apagada',
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                _paginador(
                                  pagina: pagina,
                                  total: paginas,
                                  aoMudar: (p) => setState(() => _pagina = p),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 18,
              bottom: 18,
              child: BotaoFiltrosRedondo(
                visiveis: _filtrosVisiveis,
                onTap: () =>
                    setState(() => _filtrosVisiveis = !_filtrosVisiveis),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Histórico de leitura: continuar de onde parou, capítulo a capítulo.
class _HistoricoScreen extends StatefulWidget {
  const _HistoricoScreen({this.store});
  final ShemaStore? store;

  @override
  State<_HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<_HistoricoScreen> {
  int _pagina = 0;

  @override
  void initState() {
    super.initState();
    BibliaMarcacoes.instancia.carregar();
  }

  Future<void> _limpar() async {
    final marcacoes = BibliaMarcacoes.instancia;
    final limpar = await showDialog<bool>(
      context: context,
      builder: (context) => ModalDabar(
        titulo: 'Limpar o histórico?',
        icone: Icons.delete_sweep_outlined,
        corIcone: ShemaColors.tijolo,
        acoes: [
          BotaoPrincipal(
            texto: 'Limpar',
            icone: Icons.delete_outline,
            altura: 54,
            cor: ShemaColors.tijolo,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 6),
          Center(
            child: BotaoModalTexto(
              texto: 'Voltar',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
    if (limpar == true) await marcacoes.limparHistorico();
  }

  @override
  Widget build(BuildContext context) {
    final marcacoes = BibliaMarcacoes.instancia;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListenableBuilder(
                listenable: marcacoes,
                builder: (context, _) => Cabecalho(
                  titulo: 'Histórico',
                  acao: marcacoes.historico.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.delete_sweep, size: 28),
                          tooltip: 'Limpar histórico',
                          onPressed: _limpar,
                        ),
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: marcacoes,
                  builder: (context, _) {
                    final historico = marcacoes.historico;
                    if (historico.isEmpty) {
                      return const _Vazio(
                        icone: IconePrincipal.ampulheta,
                        texto: 'Sem leituras ainda',
                      );
                    }
                    return LayoutBuilder(
                      builder: (context, limites) {
                        const alturaCard = 80.0;
                        final porPagina = math.max(
                          1,
                          ((limites.maxHeight - 48 + 8) / (alturaCard + 8))
                              .floor(),
                        );
                        final paginas = math.max(
                          1,
                          (historico.length / porPagina).ceil(),
                        );
                        final pagina = _pagina.clamp(0, paginas - 1);
                        final visiveis = historico
                            .skip(pagina * porPagina)
                            .take(porPagina)
                            .toList();
                        return Column(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  for (final registro in visiveis)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: SizedBox(
                                        height: alturaCard,
                                        child: ShemaCard(
                                          padding: const EdgeInsets.fromLTRB(
                                            14,
                                            10,
                                            6,
                                            10,
                                          ),
                                          onTap: () => _abrirVersiculo(
                                            context,
                                            Versiculo(
                                              registro.capitulo,
                                              registro.versiculo,
                                              '',
                                              livroCodigo: registro.livroCodigo,
                                              livroNome: registro.livroNome,
                                            ),
                                            store: widget.store,
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.menu_book,
                                                size: 30,
                                                color: ShemaColors.douradoClaro,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      registro.titulo,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: estiloTitulo(19),
                                                    ),
                                                    Text(
                                                      'Versículo ${registro.versiculo}',
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color:
                                                            ShemaColors.areia,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.close,
                                                  size: 25,
                                                ),
                                                tooltip: 'Tirar do histórico',
                                                onPressed: () => marcacoes
                                                    .removerDoHistorico(
                                                      registro,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            _paginador(
                              pagina: pagina,
                              total: paginas,
                              aoMudar: (p) => setState(() => _pagina = p),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CreditosScreen extends StatelessWidget {
  const CreditosScreen({super.key});

  static const _itens = <(String, String)>[
    (
      'Bíblia',
      'Bíblia Portuguesa Mundial, eBible.org. Domínio público. '
          'Rascunho ainda em revisão, sem aprovação eclesiástica '
          'verificada: pode diferir da tradução oficial da CNBB.',
    ),
    (
      'Liturgia Diária',
      'Referências do Lecionário romano no Brasil. O texto oficial '
          'é o da Liturgia Diária das Edições CNBB.',
    ),
    (
      'Comentários e textos',
      'Redação própria do Dabar, na tradição e na doutrina da Igreja.',
    ),
    (
      'Imagens',
      'Capas e ilustrações geradas para o Dabar. Pinturas clássicas '
          'dos santos e dos mistérios: obras em domínio público.',
    ),
    ('Vozes e sons', 'Vozes geradas e trilha sintetizada para o Dabar.'),
    (
      'Fonte',
      'Noto Serif, licença aberta OFL 1.1.',
    ),
    (
      'Bibliotecas',
      'Flutter e bibliotecas de código aberto (BSD e MIT). '
          'A lista completa está no arquivo CREDITOS.md do projeto.',
    ),
    (
      'Privacidade',
      'Sem conta e sem rastreamento. Marcações, notas e lembretes '
          'ficam só neste aparelho.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 36),
            children: [
              const Cabecalho(titulo: 'Créditos'),
              const SizedBox(height: 18),
              for (final (titulo, texto) in _itens) ...[
                Text(
                  titulo,
                  style: estiloTitulo(19, cor: ShemaColors.douradoClaro),
                ),
                const SizedBox(height: 6),
                Text(
                  texto,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Escolha da leitura na Bíblia: livro, capítulo, versículos, com
/// trechos de vários capítulos e livros na mesma leitura.
/// Devolve referência e texto completos.
class EscolhaLeitura {
  const EscolhaLeitura(this.referencia, this.texto);
  final String referencia;
  final String texto;
}

class EscolherLeituraScreen extends StatefulWidget {
  const EscolherLeituraScreen({super.key});

  @override
  State<EscolherLeituraScreen> createState() => _EscolherLeituraScreenState();
}

class _EscolherLeituraScreenState extends State<EscolherLeituraScreen> {
  int _pagina = 0;
  final _selecao = SelecaoLeitura();
  late final Future<Biblia> _biblia = Biblia.carregar();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Escolher leitura'),
              if (!_selecao.vazia) ...[
                Selo(
                  texto: _selecao.referencia,
                  cor: ShemaColors.dourado,
                  icone: Icons.bookmark,
                ),
                const SizedBox(height: 10),
              ],
              Expanded(
                child: FutureBuilder<Biblia>(
                  future: _biblia,
                  builder: (context, foto) {
                    if (!foto.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final livros = foto.data!.livros;
                    return LayoutBuilder(
                      builder: (context, limites) {
                        final colunas = limites.maxWidth > 560 ? 4 : 2;
                        final larguraCelula =
                            (limites.maxWidth - (colunas - 1) * 8) / colunas;
                        final alturaCelula = larguraCelula / 2.6;
                        final linhas =
                            ((limites.maxHeight - 48 + 8) / (alturaCelula + 8))
                                .floor()
                                .clamp(1, 12);
                        final porPagina = colunas * linhas;
                        final paginas = (livros.length / porPagina).ceil();
                        final pagina = _pagina.clamp(0, paginas - 1);
                        final visiveis = livros
                            .skip(pagina * porPagina)
                            .take(porPagina)
                            .toList();
                        return Column(
                          children: [
                            Expanded(
                              child: GridView.count(
                                crossAxisCount: colunas,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 2.6,
                                physics: const NeverScrollableScrollPhysics(),
                                children: [
                                  for (final livro in visiveis)
                                    ShemaCard(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      onTap: () async {
                                        final escolha =
                                            await Navigator.of(
                                              context,
                                            ).push<EscolhaLeitura>(
                                              MaterialPageRoute<EscolhaLeitura>(
                                                builder: (_) =>
                                                    _EscolherCapituloScreen(
                                                      livro: livro,
                                                      selecao: _selecao,
                                                    ),
                                              ),
                                            );
                                        if (!context.mounted) return;
                                        if (escolha != null &&
                                            escolha.referencia.isNotEmpty) {
                                          Navigator.of(context).pop(escolha);
                                        } else {
                                          // "Outro trecho": volta aos livros
                                          // com o que já foi escolhido.
                                          setState(() {});
                                        }
                                      },
                                      child: Row(
                                        children: [
                                          Selo(texto: livro.abrev),
                                          const SizedBox(width: 9),
                                          Expanded(
                                            child: Text(
                                              livro.nome,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            _paginador(
                              pagina: pagina,
                              total: paginas,
                              aoMudar: (p) => setState(() => _pagina = p),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EscolherCapituloScreen extends StatefulWidget {
  const _EscolherCapituloScreen({required this.livro, required this.selecao});
  final LivroBiblia livro;
  final SelecaoLeitura selecao;

  @override
  State<_EscolherCapituloScreen> createState() =>
      _EscolherCapituloScreenState();
}

class _EscolherCapituloScreenState extends State<_EscolherCapituloScreen> {
  int _pagina = 0;

  @override
  Widget build(BuildContext context) {
    final total = widget.livro.capitulos.length;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              Cabecalho(titulo: widget.livro.nome),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, limites) {
                    final colunas = limites.maxWidth > 560 ? 10 : 5;
                    final celula =
                        (limites.maxWidth - (colunas - 1) * 8) / colunas;
                    final linhas = ((limites.maxHeight + 8) / (celula + 8))
                        .floor()
                        .clamp(1, 10);
                    final porPagina = colunas * linhas;
                    final paginas = (total / porPagina).ceil();
                    final pagina = _pagina.clamp(0, paginas - 1);
                    final inicio = pagina * porPagina;
                    final fim = math.min(total, inicio + porPagina);
                    return Column(
                      children: [
                        Expanded(
                          child: GridView.count(
                            crossAxisCount: colunas,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              for (var c = inicio; c < fim; c++)
                                ShemaCard(
                                  padding: EdgeInsets.zero,
                                  onTap: () async {
                                    final escolha = await Navigator.of(context)
                                        .push<EscolhaLeitura>(
                                          MaterialPageRoute<EscolhaLeitura>(
                                            builder: (_) =>
                                                _EscolherVersiculosScreen(
                                                  livro: widget.livro,
                                                  capitulo: c + 1,
                                                  selecao: widget.selecao,
                                                ),
                                          ),
                                        );
                                    if (escolha != null && context.mounted) {
                                      Navigator.of(context).pop(escolha);
                                    }
                                  },
                                  child: Center(
                                    child: Text(
                                      '${c + 1}',
                                      style: estiloTitulo(19),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        _paginador(
                          pagina: pagina,
                          total: paginas,
                          aoMudar: (p) => setState(() => _pagina = p),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EscolherVersiculosScreen extends StatefulWidget {
  const _EscolherVersiculosScreen({
    required this.livro,
    required this.capitulo,
    required this.selecao,
  });
  final LivroBiblia livro;
  final int capitulo;
  final SelecaoLeitura selecao;

  @override
  State<_EscolherVersiculosScreen> createState() =>
      _EscolherVersiculosScreenState();
}

class _EscolherVersiculosScreenState extends State<_EscolherVersiculosScreen> {
  final _escolhidos = <int>{};
  final _rolagem = ScrollController();
  late int _capitulo = widget.capitulo;

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  TrechoLeitura get _trechoAtual {
    final versiculos = widget.livro.versiculosDoCapitulo(_capitulo);
    return TrechoLeitura(
      livroAbrev: widget.livro.abrev,
      capitulo: _capitulo,
      textos: {
        for (final v in versiculos)
          if (_escolhidos.contains(v.numero)) v.numero: v.texto,
      },
    );
  }

  /// Referência de tudo, incluindo o capítulo aberto agora.
  String get _referencia {
    final previa = SelecaoLeitura()
      ..trechos.addAll([
        for (final t in widget.selecao.trechos)
          TrechoLeitura(
            livroAbrev: t.livroAbrev,
            capitulo: t.capitulo,
            textos: Map.of(t.textos),
          ),
      ])
      ..adicionar(_trechoAtual);
    return previa.referencia;
  }

  bool get _temAlgo => _escolhidos.isNotEmpty || !widget.selecao.vazia;

  void _guardarTrecho() {
    widget.selecao.adicionar(_trechoAtual);
    _escolhidos.clear();
  }

  void _mudarCapitulo(int capitulo) {
    setState(() {
      _guardarTrecho();
      _capitulo = capitulo;
    });
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final versiculos = widget.livro.versiculosDoCapitulo(_capitulo);
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        seguroTopo: false,
        child: RolagemFlutuante(
          margem: 20,
          folgaTopoInicial: 110,
          folgaBaseInicial: 160,
          topo: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Cabecalho(titulo: '${widget.livro.nome} $_capitulo'),
              if (!widget.selecao.vazia) ...[
                Selo(
                  texto: widget.selecao.referencia,
                  cor: ShemaColors.dourado,
                  icone: Icons.bookmark,
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
          base: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _BotaoVidro(
                      texto: 'Capítulo anterior',
                      icone: Icons.chevron_left,
                      onPressed: _capitulo > 1
                          ? () => _mudarCapitulo(_capitulo - 1)
                          : null,
                      cor: ShemaColors.superficieAlta,
                      frente: ShemaColors.marfim,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BotaoVidro(
                      texto: 'Capítulo seguinte',
                      icone: Icons.chevron_right,
                      onPressed: _capitulo < widget.livro.capitulos.length
                          ? () => _mudarCapitulo(_capitulo + 1)
                          : null,
                      cor: ShemaColors.superficieAlta,
                      frente: ShemaColors.marfim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Outro trecho',
                      icone: Icons.add,
                      altura: 54,
                      cor: ShemaColors.azul,
                      onPressed: _temAlgo
                          ? () {
                              _guardarTrecho();
                              // Referência vazia = voltar aos livros
                              // para escolher outro trecho.
                              Navigator.of(context)
                                  .pop(const EscolhaLeitura('', ''));
                            }
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: BotaoPrincipal(
                      texto: _temAlgo
                          ? 'Confirmar · $_referencia'
                          : 'Toque nos versículos',
                      icone: Icons.check,
                      altura: 54,
                      cor: ShemaColors.dourado,
                      onPressed: _temAlgo
                          ? () {
                              _guardarTrecho();
                              Navigator.of(context).pop(
                                EscolhaLeitura(
                                  widget.selecao.referencia,
                                  widget.selecao.texto,
                                ),
                              );
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
          builder: (context, folgaTopo, folgaBase) => ListView(
            controller: _rolagem,
            padding: EdgeInsets.fromLTRB(20, folgaTopo, 20, folgaBase),
            children: [
              // Texto direto sobre o fundo, sem card atrás.
              Column(
                children: [
                  for (final versiculo in versiculos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: Key('versiculo-${versiculo.numero}'),
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => setState(() {
                            if (!_escolhidos.remove(versiculo.numero)) {
                              _escolhidos.add(versiculo.numero);
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            // Sem anel: escolhido acende em vidro
                            // dourado com halo e ganha o check no
                            // fim do versículo.
                            decoration: _escolhidos.contains(versiculo.numero)
                                ? decoracaoVidro(
                                    cor: Color.lerp(
                                      ShemaColors.dourado,
                                      ShemaColors.noite,
                                      0.38,
                                    )!,
                                    raio: BorderRadius.circular(16),
                                    alphaTopo: 0.94,
                                    alphaBase: 0.84,
                                    elevacao: 1.1,
                                  )
                                : BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                            child: RichText(
                              textAlign: TextAlign.justify,
                              text: TextSpan(
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  color: ShemaColors.marfim,
                                  fontSize: 17,
                                  height: 1.45,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${versiculo.numero} ',
                                    style: const TextStyle(
                                      color: ShemaColors.douradoClaro,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  TextSpan(text: versiculo.texto.trim()),
                                  if (_escolhidos.contains(
                                    versiculo.numero,
                                  )) ...[
                                    const TextSpan(text: ' '),
                                    const WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Icon(
                                        Icons.check_circle,
                                        size: 19,
                                        color: ShemaColors.douradoClaro,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
