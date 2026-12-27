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

/// Título pintado à mão, parte do desenho do fundo
/// (Cainã, 2026-12-27): lettering gerada em pincel grosso,
/// caligrafia cursiva com textura de tinta impasto,
/// recortada com fundo transparente e assentada direto na
/// textura — sem fonte, sem card, sem selo atrás. Amostra
/// aprovada em andamento: Antigo Testamento, Pentateuco,
/// Gênesis e Capítulo 1; os demais títulos ainda caem na
/// serifada antiga até a lettering deles ser gerada.
/// Regra da produção em massa (Cainã, 2026-12-27): cada
/// livro inteiro na MESMA cor do card dele — capítulos com
/// imagem própria do acontecimento, sempre na mesma paleta
/// do livro (claro bege/marrom ou escuro azul/amarelo),
/// pincelada grossa marcada, nível de detalhe do Conteúdo.
// Livros de card escuro (azul/amarelo); os demais são
// claros (bege/marrom). O livro inteiro segue a cor do
// card, capítulos e arte de compartilhar inclusive.
const livrosBibliaEscuros = {
  '1MA',
  '2CH',
  '2CO',
  '2JN',
  '2KI',
  '2PE',
  '2SA',
  '2TH',
  '2TI',
  'BAR',
  'COL',
  'DAG',
  'EPH',
  'EXO',
  'HAB',
  'HAG',
  'JAS',
  'JDT',
  'JER',
  'JHN',
  'JOB',
  'JOL',
  'JOS',
  'JUD',
  'MAL',
  'MIC',
  'MRK',
  'NEH',
  'NUM',
  'OBA',
  'PHM',
  'PRO',
  'ROM',
  'RUT',
  'SIR',
  'SNG',
};

class _TituloTinta extends StatelessWidget {
  const _TituloTinta(
    this.texto, {
    this.tamanho = 24,
    this.claro = false,
    this.largura,
  });
  final String texto;
  final double tamanho;

  /// Sobre pintura escura, a tinta é creme/dourada; sobre o
  /// impasto claro do fundo, a lettering marrom/dourada
  /// original aparece como foi pintada.
  final bool claro;

  /// Largura da lettering pintada; sem ela, deriva do
  /// tamanho pedido.
  final double? largura;

  static const _pintados = <String, String>{
    'Antigo Testamento': 'assets/titulos/antigo-testamento.webp',
    'Pentateuco': 'assets/titulos/pentateuco.webp',
    'Gênesis': 'assets/titulos/genesis.webp',
    'Capítulo 1': 'assets/titulos/capitulo-1.webp',
    'Livros históricos': 'assets/titulos/livros-historicos.webp',
    'Juízes': 'assets/titulos/juizes.webp',
    'Capítulo 21': 'assets/titulos/capitulo-21.webp',
  };

  @override
  Widget build(BuildContext context) {
    final pintado = _pintados[texto];
    if (pintado != null) {
      final larguraFinal = largura ?? tamanho * 9.2;
      Widget arte = Image.asset(
        pintado,
        width: larguraFinal,
        fit: BoxFit.contain,
        semanticLabel: texto,
      );
      if (claro) {
        // Mesma pincelada, tinta creme sobre pintura escura:
        // a máscara é a própria lettering.
        arte = ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF6E3), Color(0xFFFFC21F)],
          ).createShader(rect),
          blendMode: BlendMode.srcIn,
          child: arte,
        );
      }
      return Semantics(
        label: texto,
        image: true,
        child: ExcludeSemantics(child: arte),
      );
    }
    return ShaderMask(
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: claro
            ? const [Color(0xFFFFF6E3), Color(0xFFFFC21F)]
            : const [Color(0xFF4A2E12), Color(0xFF9A6200)],
      ).createShader(rect),
      blendMode: BlendMode.srcIn,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 3, 0, 5),
        child: Text(
          texto,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'ShemaSerif',
            fontWeight: FontWeight.w900,
            fontSize: tamanho,
            height: 1.15,
            letterSpacing: 0.2,
            color: Colors.white,
            shadows: claro
                ? const [
                    Shadow(
                      color: Color(0xE6000000),
                      offset: Offset(1.5, 2),
                      blurRadius: 3,
                    ),
                    Shadow(
                      color: Color(0x99000000),
                      offset: Offset(-1, 1),
                      blurRadius: 6,
                    ),
                  ]
                : const [
                    Shadow(
                      color: Color(0x59FFF6E3),
                      offset: Offset(1, 1.5),
                      blurRadius: 2,
                    ),
                    Shadow(
                      color: Color(0x409A6200),
                      offset: Offset(-1, 1),
                      blurRadius: 5,
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}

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

  final ShemaStore? store;

  @override
  State<BibliaScreen> createState() => _BibliaScreenState();
}

class _BibliaScreenState extends State<BibliaScreen> {
  bool _menuAberto = false;

  /// Bíblia em duas páginas (Cainã, 2026-12-27): Antigo
  /// Testamento e Novo Testamento, passando pro lado pelo
  /// botão lateral ou arrastando. O fundo fica; só os
  /// elementos trocam de página.
  final _paginasTestamentos = PageController();
  int _testamento = 0;

  @override
  void dispose() {
    _paginasTestamentos.dispose();
    super.dispose();
  }

  void _passarTestamento(int pagina) {
    _paginasTestamentos.animateToPage(
      pagina,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  /// Botão de passar pro lado: círculo azul de tinta na
  /// lateral, seta dourada apontando pra outra página.
  Widget _botaoPassarLado() {
    final paraNovo = _testamento == 0;
    return Positioned(
      left: paraNovo ? null : 10,
      right: paraNovo ? 10 : null,
      top: 0,
      bottom: 0,
      child: Center(
        child: Semantics(
          button: true,
          label: paraNovo
              ? 'Passar para o Novo Testamento'
              : 'Voltar para o Antigo Testamento',
          child: Vidro(
            cor: ShemaColors.azulBarra,
            raio: BorderRadius.circular(999),
            elevacao: 1.1,
            desfoque: 10,
            bordaCor: ShemaColors.dourado.withValues(alpha: .55),
            onTap: () => _passarTestamento(paraNovo ? 1 : 0),
            child: SizedBox(
              width: 58,
              height: 58,
              child: Icon(
                paraNovo ? Icons.chevron_right : Icons.chevron_left,
                size: 38,
                color: ShemaColors.dourado,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _abrirMenu(Widget tela) {
    setState(() => _menuAberto = false);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));
  }

  /// Menu flutuante da Bíblia: botão redondo de vidro acima da
  /// barra inferior; tocou, sobem Buscar, Marcações e
  /// Histórico em pílulas coloridas.
  Widget _menuFlutuante() {
    Widget item(String texto, IconData icone, Color cor, Widget tela) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: BotaoPrincipal(
            texto: texto,
            icone: icone,
            altura: 50,
            cor: cor,
            onPressed: () => _abrirMenu(tela),
          ),
        );
    // Regra dos flutuantes: menu à esquerda, discreto,
    // logo acima da barra inferior.
    return Positioned(
      left: 18,
      bottom: baseBotoesFlutuantes + MediaQuery.paddingOf(context).bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSlide(
            offset: _menuAberto ? Offset.zero : const Offset(0, .18),
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: _menuAberto ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !_menuAberto,
                child: SizedBox(
                  width: 190,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      item(
                        'Buscar',
                        Icons.search,
                        ShemaColors.azul,
                        _BuscaBibliaScreen(store: widget.store),
                      ),
                      item(
                        'Marcações',
                        Icons.bookmark,
                        ShemaColors.vinho,
                        _MarcacoesScreen(store: widget.store),
                      ),
                      item(
                        'Histórico',
                        Icons.history,
                        ShemaColors.oliva,
                        _HistoricoScreen(store: widget.store),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: _menuAberto ? 'Fechar menu da Bíblia' : 'Menu da Bíblia',
            child: Vidro(
              cor: ShemaColors.azulBarra,
              raio: BorderRadius.circular(999),
              elevacao: 1.1,
              desfoque: 10,
              bordaCor: ShemaColors.dourado.withValues(alpha: .55),
              onTap: () => setState(() => _menuAberto = !_menuAberto),
              child: SizedBox(
                width: tamanhoBotaoFlutuante,
                height: tamanhoBotaoFlutuante,
                child: AnimatedRotation(
                  turns: 0,
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    _menuAberto ? Icons.close : Icons.menu,
                    size: 27,
                    color: ShemaColors.dourado,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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
        child: Stack(
          fit: StackFit.expand,
          children: [
            RolagemFlutuante(
              respiroTopo: 2,
              folgaTopoInicial: 180,
              topo: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Cabecalho(titulo: 'Bíblia', voltar: false),
                  ListenableBuilder(
                    listenable: marcacoes,
                    builder: (context, _) {
                      final ultima = marcacoes.ultimaLeitura;
                      if (ultima == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: BotaoPrincipal(
                          texto: 'Continuar · ${ultima.titulo}',
                          icone: Icons.play_arrow,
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
                ],
              ),
              builder: (context, folgaTopo, folgaBase) => FutureBuilder<Biblia>(
                future: _biblia,
                builder: (context, foto) {
                  if (!foto.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final livros = foto.data!.livros;
                  // Bíblia organizada por seções (Cainã): cada grupo
                  // com cor própria, cabeçalho com contagem e livros
                  // em cards arredondados legíveis sobre o vitral.
                  final grupos = <(String, int, int, Color)>[
                    ('Pentateuco', 0, 5, ShemaColors.dourado),
                    ('Livros históricos', 5, 21, ShemaColors.azul),
                    ('Sapienciais', 21, 28, ShemaColors.oliva),
                    ('Profetas', 28, 46, ShemaColors.vinho),
                    ('Evangelhos e Atos', 46, 51, ShemaColors.tijolo),
                    ('Cartas', 51, 72, ShemaColors.azul),
                    ('Apocalipse', 72, 73, ShemaColors.dourado),
                  ];
                  Widget cabecalhoGrupo(String titulo) => Padding(
                    padding: const EdgeInsets.fromLTRB(18, 26, 18, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _TituloTinta(titulo, tamanho: 23, largura: 218),
                    ),
                  );
                  // Livros (Cainã, 2026-12-27): card igual ao
                  // do Conteúdo — o card é o post, arte impasto
                  // 4:5 inteira, sem bordas, cena em cima
                  // dissolvendo na textura e SÓ o nome do livro
                  // pintado em tinta na própria imagem. Nada de
                  // texto por cima, nada de contagem de capítulos.
                  // Cards todos do MESMO tamanho (Cainã,
                  // 2026-12-27), rolando na horizontal dentro
                  // de cada categoria.
                  const larguraCard = 248.0;
                  const alturaCard = larguraCard * 5 / 4;
                  Widget livroCard(LivroBiblia livro, Color cor) => SizedBox(
                    width: larguraCard,
                    height: alturaCard,
                    child: Semantics(
                      button: true,
                      label: livro.nome,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => _CapitulosScreen(
                                livro: livro,
                                store: widget.store,
                              ),
                            ),
                          ),
                          // Sem sombra (Cainã, 2026-12-27): nada
                          // de faixa escura entre uma fileira
                          // horizontal e a próxima.
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: AspectRatio(
                                aspectRatio: 4 / 5,
                                child: Image.asset(
                                  'assets/livros/'
                                  '${livro.codigo.toLowerCase()}.webp',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, erro, pilha) =>
                                      CustomPaint(
                                        painter: _CapaLivroPainter(livro, cor),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                  Widget fileira(List<LivroBiblia> livros, Color cor) =>
                      SizedBox(
                        height: alturaCard + 12,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
                          itemCount: livros.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 16),
                          itemBuilder: (_, i) => livroCard(livros[i], cor),
                        ),
                      );
                  Widget paginaTestamento(
                    String titulo,
                    Iterable<(String, int, int, Color)> secoes,
                  ) => ListView(
                    key: PageStorageKey(titulo),
                    // Os livros passam atrás do título e dos
                    // botões flutuantes ao rolar.
                    padding: EdgeInsets.fromLTRB(
                      0,
                      folgaTopo,
                      0,
                      folgaBarraInferior,
                    ),
                    children: [
                      Center(
                        child: _TituloTinta(titulo, tamanho: 28, largura: 342),
                      ),
                      for (final g in secoes) ...[
                        cabecalhoGrupo(g.$1),
                        fileira(livros.sublist(g.$2, g.$3), g.$4),
                      ],
                      const SizedBox(height: 8),
                    ],
                  );
                  return PageView(
                    controller: _paginasTestamentos,
                    onPageChanged: (pagina) =>
                        setState(() => _testamento = pagina),
                    children: [
                      paginaTestamento('Antigo Testamento', grupos.take(4)),
                      paginaTestamento('Novo Testamento', grupos.skip(4)),
                    ],
                  );
                },
              ),
            ),
            _menuFlutuante(),
            _botaoPassarLado(),
          ],
        ),
      ),
    );
  }
}

/// Capa própria de cada livro: vitral desenhado a partir do
/// código do livro — cacos, raios e cores únicos por livro,
/// sem repetir imagem entre eles.
class _CapaLivroPainter extends CustomPainter {
  _CapaLivroPainter(this.livro, this.cor);
  final LivroBiblia livro;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    var semente = 0;
    for (final c in livro.codigo.codeUnits) {
      semente = semente * 31 + c;
    }
    double rnd(int i) {
      var x = (semente + i * 2654435761) & 0x7fffffff;
      x = (x ^ (x >> 13)) * 1274126177 & 0x7fffffff;
      return ((x ^ (x >> 16)) & 0xffff) / 0xffff;
    }

    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(cor, const Color(0xFF101018), .35)!,
            const Color(0xFF101018),
            Color.lerp(cor, const Color(0xFF101018), .55)!,
          ],
        ).createShader(rect),
    );
    const cores = [
      Color(0xFF7FC4E8),
      Color(0xFFFFC21F),
      Color(0xFFFF7A66),
      Color(0xFF8FE8AC),
    ];
    // Cacos de vitral.
    for (var i = 0; i < 26; i++) {
      final cx = rnd(i) * size.width;
      final cy = rnd(i + 40) * size.height;
      final r = 7 + rnd(i + 80) * 20;
      final p = Path()
        ..moveTo(cx, cy - r)
        ..lineTo(cx + r * .8, cy)
        ..lineTo(cx, cy + r)
        ..lineTo(cx - r * .8, cy)
        ..close();
      canvas.drawPath(
        p,
        Paint()..color = cores[(semente + i) % 4].withValues(alpha: .30),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = const Color(0xFF0B0B0C).withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    // Raios a partir do centro, atrás da abreviatura.
    final centro = Offset(size.width / 2, size.height / 2);
    final raio = Paint()
      ..color = cor.withValues(alpha: .35)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = i * 3.14159265 / 6 + rnd(7);
      canvas.drawLine(
        centro,
        centro +
            Offset(size.width * .55 * _cos(a), size.height * .55 * _sin(a)),
        raio,
      );
    }
    canvas.drawCircle(
      centro,
      size.height * .34,
      Paint()
        ..color = cor.withValues(alpha: .75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  double _sin(double a) {
    var x = a % 6.2831853;
    if (x > 3.14159265) x -= 6.2831853;
    return x - x * x * x / 6 + x * x * x * x * x / 120;
  }

  double _cos(double a) => _sin(a + 1.5707963);

  @override
  bool shouldRepaint(_CapaLivroPainter old) =>
      old.livro.codigo != livro.codigo || old.cor != cor;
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
                                    cor: ShemaColors.dourado,
                                    alpha: .30,
                                    bordaCor: ShemaColors.dourado.withValues(
                                      alpha: .65,
                                    ),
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
/// partilhar. Segurar num versículo começa a seleção de versículos
/// INDIVIDUAIS (Cainã, 2026-12-27): cada toque seguinte liga ou
/// desliga só aquele versículo — nada de intervalo automático entre
/// dois toques. A barra de baixo abre os comentários de todos juntos
/// e a arte estilizada para partilhar. Serve o capítulo e a Liturgia.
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

  /// Seleção individual: chaves dos versículos acesos, um a um.
  bool _selecionando = false;
  final _faixa = <String>{};

  bool get _selecionandoFaixa => _selecionando;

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
      _alternarNaSelecao(versiculo);
      return;
    }
    setState(() => _selecionado = versiculo.chave);
    await _mostrarAcoesVersiculo(context, versiculo, store: widget.store);
  }

  /// Segurar começa a seleção individual neste versículo.
  void _comecarFaixa(Versiculo versiculo) {
    HapticFeedback.selectionClick();
    setState(() {
      _selecionando = true;
      _faixa
        ..clear()
        ..add(versiculo.chave);
      _selecionado = null;
    });
  }

  /// Tocar durante a seleção liga/desliga SÓ este versículo —
  /// os do meio não entram sozinhos (nada de intervalo).
  void _alternarNaSelecao(Versiculo versiculo) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_faixa.remove(versiculo.chave)) {
        _faixa.add(versiculo.chave);
      }
      if (_faixa.isEmpty) _selecionando = false;
    });
  }

  /// A leitura inteira de uma vez: capítulo ou leitura da Liturgia.
  void _selecionarTudo() {
    setState(() {
      _selecionando = true;
      _faixa
        ..clear()
        ..addAll([for (final versiculo in widget.versiculos) versiculo.chave]);
    });
  }

  void _cancelarFaixa() {
    setState(() {
      _selecionando = false;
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
            '${referenciaDaSelecao(selecionados)} · '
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
          const SizedBox(height: 10),
          BotaoPrincipal(
            texto: 'Arte para partilhar',
            icone: Icons.ios_share,
            altura: 54,
            cor: ShemaColors.azulBarra,
            onPressed: selecionados.isEmpty
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ArteVersiculosScreen(versiculos: selecionados),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _blocoVersiculo(Versiculo versiculo, {bool clara = true}) {
    final marcacao = _marcacoes.de(versiculo);
    final cor = marcacao?.cor;
    // Marcação de tinta impasto na cor escolhida (Cainã,
    // 2026-12-27): a cor clareada vira a tinta da pincelada
    // atrás do versículo, com o texto escuro legível por cima.
    final fundo = cor == null
        ? Colors.transparent
        : Color.lerp(corDaMarcacao(cor), const Color(0xFFFFF6E3), 0.55)!;
    final selecionado = _selecionado == versiculo.chave;
    final naFaixa = _faixa.contains(versiculo.chave);
    // Chama dourada: há comentário da passagem.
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
                            const Color(0xFFFFF6E3),
                            0.38,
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
                    alphaTopo: 0.96,
                    alphaBase: 0.96,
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
                      // Capítulo escuro: versículo creme sobre a
                      // textura azul; marcado/selecionado acende
                      // claro e o texto volta a ser escuro.
                      color: (clara || naFaixa || selecionado || cor != null)
                          ? ShemaColors.marfim
                          : ShemaColors.creme,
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
                          fontSize: 13,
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
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontStyle: FontStyle.italic,
                        color: clara
                            ? ShemaColors.areia
                            : const Color(0xFFFFE9C4),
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
    // Livro inteiro na mesma cor do card dele (Cainã,
    // 2026-12-27): capítulo claro ou escuro conforme a
    // paleta do livro, não alternando por capítulo. Livros
    // de card escuro (azul/amarelo); os demais são claros
    // (bege/marrom).
    final claraCapitulo =
        livro == null || !livrosBibliaEscuros.contains(livro.codigo);
    return Scaffold(
      backgroundColor: (livro != null && capitulo != null)
          ? (claraCapitulo ? const Color(0xFFF1E2C4) : const Color(0xFF0D1526))
          : null,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Textura do capítulo atrás da rolagem: overscroll
          // sem branco, claro e escuro (Cainã, 2026-12-27).
          if (livro != null && capitulo != null)
            Positioned.fill(
              child: Image.asset(
                claraCapitulo
                    ? 'assets/capas/impasto-clara-1.webp'
                    : 'assets/capas/impasto-azul-1.webp',
                fit: BoxFit.cover,
              ),
            ),
          FundoShema(
            corCeu: ShemaColors.pastelAzul,
            seguroTopo: false,
            child: RolagemFlutuante(
              margem: 20,
              folgaTopoInicial: 90,
              folgaBaseInicial: 110,
              topo: Cabecalho(
                // No capítulo, o título mora na tela comprida, abaixo
                // do desenho (igual ao conteúdo aberto): no topo só
                // flutuam voltar e marcações sobre a pintura.
                titulo: (livro != null && capitulo != null)
                    ? ''
                    : widget.titulo,
                acao: IconButton(
                  icon: const Icon(Icons.bookmark, size: 27),
                  tooltip: 'Marcações',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _MarcacoesScreen(store: widget.store),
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
                    ? const _Vazio(icone: Icons.menu_book, texto: 'Sem texto')
                    : SingleChildScrollView(
                        // Capítulo: uma tela comprida só, igual ao
                        // conteúdo aberto (Cainã, 2026-12-27) — a
                        // ilustração é parte do fundo da tela, de
                        // ponta a ponta, sem card, sem margem, sem
                        // canto arredondado nem sombra; o desenho
                        // funde na textura impasto que continua sem
                        // fim atrás dos versículos, e desenho, fundo
                        // e texto rolam juntos. Nas outras leituras,
                        // texto corrido sobre o fundo do app, com as
                        // folgas medidas do cabeçalho e da base.
                        padding: (livro != null && capitulo != null)
                            ? EdgeInsets.zero
                            : EdgeInsets.fromLTRB(14, folgaTopo, 14, folgaBase),
                        // Coluna inteira, não lista preguiçosa: abrir
                        // já num versículo (busca, marcações, canto)
                        // precisa dele montado para rolar até ele, e
                        // um capítulo cabe montado de uma vez.
                        child: (livro != null && capitulo != null)
                            ? Stack(
                                children: [
                                  // Tela comprida igual ao conteúdo
                                  // aberto: textura impasto infinita
                                  // atrás de tudo, rolando junto, com
                                  // a pintura PRÓPRIA deste capítulo
                                  // fundindo nela no topo — imagem e
                                  // fundo uma coisa só, sem desfoque
                                  // nem recorte repetido.
                                  Positioned.fill(
                                    child: _TelaCompridaImpasto(
                                      capa:
                                          'assets/capitulos/'
                                          '${livro.codigo.toLowerCase()}-'
                                          '${capitulo.toString().padLeft(2, '0')}.webp',
                                      capaReserva:
                                          'assets/livros/'
                                          '${livro.codigo.toLowerCase()}.webp',
                                      textura: claraCapitulo
                                          ? 'assets/capas/impasto-clara-1.webp'
                                          : 'assets/capas/impasto-azul-1.webp',
                                      clara: claraCapitulo,
                                      // Mesma geometria do conteúdo
                                      // aberto (Cainã, 2026-12-27):
                                      // desenho de 54% da tela,
                                      // terminando acima do título,
                                      // com a fusão padrão na textura.
                                      alturaDesenho:
                                          MediaQuery.sizeOf(context).height *
                                          0.54,
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SizedBox(
                                        height:
                                            MediaQuery.sizeOf(context).height *
                                            0.54,
                                      ),
                                      Padding(
                                        padding: EdgeInsets.fromLTRB(
                                          22,
                                          0,
                                          22,
                                          folgaBase,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            _TituloTinta(
                                              livro.nome,
                                              tamanho: 20,
                                              largura: 168,
                                              claro: !claraCapitulo,
                                            ),
                                            _TituloTinta(
                                              'Capítulo $capitulo',
                                              tamanho: 34,
                                              largura: 272,
                                              claro: !claraCapitulo,
                                            ),
                                            const SizedBox(height: 14),
                                            for (final versiculo
                                                in widget.versiculos)
                                              _blocoVersiculo(
                                                versiculo,
                                                clara: claraCapitulo,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  for (final versiculo in widget.versiculos)
                                    _blocoVersiculo(versiculo),
                                ],
                              ),
                      ),
              ),
            ),
          ),
        ],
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
                texto: 'Arte do versículo',
                icone: Icons.image_outlined,
                onPressed: () {
                  Navigator.of(folha).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ArteVersiculosScreen(versiculos: [versiculo]),
                    ),
                  );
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

/// Referência da seleção individual: versículos um a um, do
/// jeito que se cita — "Gênesis 1,1.3.5", atravessando capítulo
/// "Lucas 1,46.49; 2,7" e entre livros separados por "; ".
String referenciaDaSelecao(List<Versiculo> versiculos) {
  if (versiculos.isEmpty) return '';
  final partes = <String>[];
  String? livroAtual;
  int? capituloAtual;
  final numeros = <int>[];
  void fechar() {
    if (numeros.isEmpty) return;
    partes.add(
      '${(livroAtual ?? '').isEmpty ? '' : '$livroAtual '}'
      '$capituloAtual,${numeros.join('.')}',
    );
    numeros.clear();
  }

  for (final v in versiculos) {
    if (v.livroNome != livroAtual || v.capitulo != capituloAtual) {
      fechar();
      livroAtual = v.livroNome;
      capituloAtual = v.capitulo;
    }
    numeros.add(v.numero);
  }
  fechar();
  // Mesmo livro em capítulos seguidos: repete só capítulo,versículos.
  final resultado = <String>[];
  String? livroAnterior;
  for (final parte in partes) {
    final espaco = parte.lastIndexOf(' ');
    final livro = espaco < 0 ? '' : parte.substring(0, espaco);
    if (livro.isNotEmpty && livro == livroAnterior) {
      resultado.add(parte.substring(espaco + 1));
    } else {
      resultado.add(parte);
      livroAnterior = livro;
    }
  }
  return resultado.join('; ');
}

/// Folha da seleção: os comentários de todos os versículos
/// juntos, na ordem da leitura.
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
                          referenciaDaSelecao(selecionados),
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
/// Arte estilizada dos versículos selecionados (Cainã,
/// 2026-12-27): SEM imagem/cena — só textura impasto de
/// fundo, moldura de pinceladas grossas, texto em destaque,
/// referência em tinta dourada e a marca VLD. Pronta para
/// Instagram (post e story) e WhatsApp pela folha de
/// partilha do Android, ou salva na galeria.
enum FormatoArteVersiculo { post, story, quadrado }

extension on FormatoArteVersiculo {
  String get rotulo => switch (this) {
    FormatoArteVersiculo.post => 'Post',
    FormatoArteVersiculo.story => 'Story',
    FormatoArteVersiculo.quadrado => 'Quadrado',
  };

  /// Altura lógica para 540 de largura; a imagem sai com o
  /// dobro (1080 de largura), tamanho cheio das redes.
  double get altura => switch (this) {
    FormatoArteVersiculo.post => 675,
    FormatoArteVersiculo.story => 960,
    FormatoArteVersiculo.quadrado => 540,
  };
}

/// Texturas da arte de compartilhar (Cainã, 2026-12-27):
/// nenhuma cena/imagem — só impasto puro. A padrão segue a
/// paleta do livro; a galeria troca apenas a textura.
enum _FundoArte {
  clara('assets/capas/impasto-clara-1.webp', false),
  azul('assets/capas/impasto-azul-1.webp', true),
  escura('assets/capas/impasto-escura-1.webp', true);

  const _FundoArte(this.asset, this.escuro);
  final String asset;
  final bool escuro;
}

class ArteVersiculosScreen extends StatefulWidget {
  const ArteVersiculosScreen({super.key, required this.versiculos});

  final List<Versiculo> versiculos;

  @override
  State<ArteVersiculosScreen> createState() => _ArteVersiculosScreenState();
}

class _ArteVersiculosScreenState extends State<ArteVersiculosScreen> {
  final _chaveArte = GlobalKey();
  FormatoArteVersiculo _formato = FormatoArteVersiculo.post;
  bool _ocupado = false;
  late _FundoArte _fundo = _fundoPadrao();

  _FundoArte _fundoPadrao() {
    final codigo =
        widget.versiculos.firstOrNull?.livroCodigo.toUpperCase() ?? '';
    return livrosBibliaEscuros.contains(codigo)
        ? _FundoArte.azul
        : _FundoArte.clara;
  }

  String get _referencia => referenciaDaSelecao(widget.versiculos);

  String get _citacao =>
      '${widget.versiculos.map((v) => v.texto.trim()).join(' ')}'
      ' — $_referencia';

  Future<Uint8List?> _png() async {
    final fronteira =
        _chaveArte.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (fronteira == null) return null;
    final imagem = await fronteira.toImage(pixelRatio: 2);
    final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
    return dados?.buffer.asUint8List();
  }

  Future<void> _partilhar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    var ok = false;
    try {
      final png = await _png();
      if (png != null) {
        final dir = await getApplicationDocumentsDirectory();
        final arquivo = File(
          '${dir.path}/versiculo_${DateTime.now().millisecondsSinceEpoch}.png',
        );
        await arquivo.writeAsBytes(png);
        ok = await partilharImagemArte(arquivo.path, _citacao);
      }
    } catch (_) {
      ok = false;
    }
    if (mounted) {
      setState(() => _ocupado = false);
      if (!ok) _avisar(context, 'Não consegui abrir a partilha.');
    }
  }

  Future<void> _salvar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final png = await _png();
    final ok =
        png != null &&
        await salvarImagemArte(png, 'versiculo-${_formato.name}.png');
    if (mounted) {
      setState(() => _ocupado = false);
      _avisar(
        context,
        ok ? 'Arte salva na galeria.' : 'Não consegui salvar a arte.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        seguroTopo: false,
        child: RolagemFlutuante(
          margem: 20,
          folgaTopoInicial: 90,
          folgaBaseInicial: 110,
          topo: Cabecalho(titulo: 'Arte do versículo'),
          builder: (context, folgaTopo, folgaBase) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, folgaTopo, 20, folgaBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RepaintBoundary(
                      key: _chaveArte,
                      child: _ArteVersiculo(
                        versiculos: widget.versiculos,
                        referencia: _referencia,
                        formato: _formato,
                        fundo: _fundo,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    for (final formato in FormatoArteVersiculo.values) ...[
                      if (formato != FormatoArteVersiculo.values.first)
                        const SizedBox(width: 10),
                      Expanded(
                        child: _BotaoAcao(
                          texto: formato.rotulo,
                          icone: switch (formato) {
                            FormatoArteVersiculo.post => Icons.crop_portrait,
                            FormatoArteVersiculo.story => Icons.phone_iphone,
                            FormatoArteVersiculo.quadrado => Icons.crop_square,
                          },
                          ativo: _formato == formato,
                          onPressed: () => setState(() => _formato = formato),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                // Galeria só de texturas impasto: rolagem
                // horizontal de miniaturas, toque troca.
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _FundoArte.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final fundo = _FundoArte.values[i];
                      final escolhido = fundo == _fundo;
                      return GestureDetector(
                        onTap: () => setState(() => _fundo = fundo),
                        child: Container(
                          width: 67,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: escolhido
                                  ? ShemaColors.dourado
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: Image.asset(fundo.asset, fit: BoxFit.cover),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                BotaoPrincipal(
                  texto: 'Compartilhar arte',
                  icone: Icons.ios_share,
                  altura: 58,
                  cor: ShemaColors.azulBarra,
                  onPressed: _ocupado ? null : _partilhar,
                ),
                const SizedBox(height: 10),
                _BotaoAcao(
                  texto: 'Salvar na galeria',
                  icone: Icons.download,
                  onPressed: _ocupado ? null : _salvar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A arte em si, no tamanho lógico do formato escolhido.
/// Sem imagem/cena (Cainã, 2026-12-27): só a textura
/// impasto preenchendo tudo e a moldura de pinceladas
/// grossas ao redor; o texto é o destaque.
class _ArteVersiculo extends StatelessWidget {
  const _ArteVersiculo({
    required this.versiculos,
    required this.referencia,
    required this.formato,
    required this.fundo,
  });

  final List<Versiculo> versiculos;
  final String referencia;
  final FormatoArteVersiculo formato;
  final _FundoArte fundo;

  @override
  Widget build(BuildContext context) {
    const largura = 540.0;
    final altura = formato.altura;
    final texto = versiculos.map((v) => v.texto.trim()).join(' ');
    // Fonte menor conforme o tamanho do texto: cabe inteiro,
    // sem corte, em qualquer formato.
    final fonte = switch (texto.length) {
      < 140 => 44.0,
      < 280 => 38.0,
      < 480 => 32.0,
      < 800 => 27.0,
      _ => 23.0,
    };
    final escuro = fundo.escuro;
    final corTexto = escuro ? ShemaColors.creme : ShemaColors.marfim;
    return SizedBox(
      width: largura,
      height: altura,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Só textura impasto, de ponta a ponta.
          Positioned.fill(child: Image.asset(fundo.asset, fit: BoxFit.cover)),
          // Véu suave: assenta a leitura sem esconder a
          // pincelada grossa da textura.
          ColoredBox(
            color: escuro ? const Color(0x2E000000) : const Color(0x2BFFF6E3),
          ),
          // Moldura de pinceladas grossas ao redor.
          Positioned.fill(child: _MolduraPinceladas(fundo: fundo)),
          Padding(
            padding: const EdgeInsets.fromLTRB(64, 64, 64, 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  referencia.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'ShemaSerif',
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.6,
                    color: escuro
                        ? const Color(0xFFFFC21F)
                        : ShemaColors.douradoClaro,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Center(
                    // Texto inteiro sempre, encolhendo se
                    // precisar — nunca cortado.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: largura - 128,
                        child: Text(
                          '“$texto”',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'ShemaSerif',
                            fontSize: fonte,
                            height: 1.36,
                            fontWeight: FontWeight.w700,
                            color: corTexto,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/marca/logo-vld.png',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Verbum Logos Dabar',
                        style: TextStyle(
                          fontFamily: 'ShemaSerif',
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .6,
                          color: corTexto,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Moldura da arte: anel da própria textura impasto em
/// cor contrastante (azul sobre o fundo claro; clara
/// dourada sobre o fundo escuro), com pinceladas grossas
/// por cima seguindo o contorno e um fio interno de tinta.
class _MolduraPinceladas extends StatelessWidget {
  const _MolduraPinceladas({required this.fundo});
  final _FundoArte fundo;

  @override
  Widget build(BuildContext context) {
    final escuro = fundo.escuro;
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipPath(
          clipper: const _AnelMolduraClipper(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                escuro
                    ? 'assets/capas/impasto-clara-1.webp'
                    : 'assets/capas/impasto-azul-1.webp',
                fit: BoxFit.cover,
              ),
              ColoredBox(
                color: escuro
                    ? const Color(0x59D98E00)
                    : const Color(0x1AFFC21F),
              ),
            ],
          ),
        ),
        CustomPaint(painter: _MolduraPinceladasPainter(escuro: escuro)),
      ],
    );
  }
}

/// Anel da moldura: retângulo arredondado externo menos o
/// interno (even-odd), 32 de largura de pincelada.
class _AnelMolduraClipper extends CustomClipper<Path> {
  const _AnelMolduraClipper();

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(14, 14, size.width - 28, size.height - 28),
        const Radius.circular(28),
      ),
    )
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(46, 46, size.width - 92, size.height - 92),
        const Radius.circular(18),
      ),
    );

  @override
  bool shouldReclip(_AnelMolduraClipper old) => false;
}

class _MolduraPinceladasPainter extends CustomPainter {
  const _MolduraPinceladasPainter({required this.escuro});
  final bool escuro;

  @override
  void paint(Canvas canvas, Size size) {
    // Fio interno de tinta dourada; as pinceladas grossas
    // são as da própria textura impasto do anel.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(52, 52, size.width - 104, size.height - 104),
        const Radius.circular(16),
      ),
      Paint()
        ..color = (escuro ? const Color(0xFFFFC21F) : const Color(0xFF8A5A00))
            .withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(_MolduraPinceladasPainter old) => old.escuro != escuro;
}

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
            fontSize: 13.5,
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
class _BuscaBibliaScreen extends StatefulWidget {
  const _BuscaBibliaScreen({this.store});
  final ShemaStore? store;

  @override
  State<_BuscaBibliaScreen> createState() => _BuscaBibliaScreenState();
}

class _BuscaBibliaScreenState extends State<_BuscaBibliaScreen> {
  final _controlador = TextEditingController();
  List<Versiculo>? _resultados;
  int _total = 0;
  bool _ehReferencia = false;
  String _termo = '';
  int _pagina = 0;
  bool _buscando = false;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    final termo = _controlador.text.trim();
    if (termo.isEmpty || _buscando) return;
    setState(() => _buscando = true);
    final biblia = await Biblia.carregar();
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
    final resultados = _resultados;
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
                      icone: Icons.search,
                      altura: 56,
                      cor: ShemaColors.dourado,
                      onPressed: _buscando ? null : _buscar,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: resultados == null
                    ? const _Vazio(
                        icone: Icons.search,
                        texto: 'O que você procura?',
                      )
                    : resultados.isEmpty
                    ? const _Vazio(
                        icone: Icons.search_off,
                        texto: 'Nada encontrado',
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _ehReferencia
                                ? 'Referência · $_total '
                                      '${_total == 1 ? 'versículo' : 'versículos'}'
                                : '$_total '
                                      '${_total == 1 ? 'resultado' : 'resultados'}'
                                      '${_total > resultados.length ? ' · primeiros ${resultados.length}' : ''}',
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
                                                      Text(
                                                        versiculo.texto.trim(),
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 15,
                                                          height: 1.3,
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
class _MarcacoesScreen extends StatefulWidget {
  const _MarcacoesScreen({this.store});
  final ShemaStore? store;

  @override
  State<_MarcacoesScreen> createState() => _MarcacoesScreenState();
}

class _MarcacoesScreenState extends State<_MarcacoesScreen> {
  _FiltroMarcacoes _filtro = _FiltroMarcacoes.todas;
  int _pagina = 0;

  /// Mesma regra dos Cantos: filtros escondidos, botão redondo
  /// embaixo à esquerda mostra/esconde no topo abaixo do título.
  bool _filtrosVisiveis = false;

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
                    const SizedBox(height: 12),
                  ],
                  Expanded(
                    child: ListenableBuilder(
                      listenable: marcacoes,
                      builder: (context, _) {
                        final lista = switch (_filtro) {
                          _FiltroMarcacoes.todas => marcacoes.todas,
                          _FiltroMarcacoes.favoritos => marcacoes.favoritos,
                          _FiltroMarcacoes.notas => marcacoes.comNota,
                          _FiltroMarcacoes.marcadas => marcacoes.marcadas,
                        };
                        if (lista.isEmpty) {
                          return _Vazio(
                            icone: Icons.bookmark_border,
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
                                                                fontSize: 14,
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
              bottom:
                  baseBotoesFlutuantes + MediaQuery.paddingOf(context).bottom,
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
                        icone: Icons.history,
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
      'Bíblia Portuguesa Mundial, eBible.org (porbrbsl). Domínio público. '
          'Rascunho ainda em revisão, sem aprovação eclesiástica '
          'verificada. Pode diferir da tradução oficial da CNBB.',
    ),
    (
      'Liturgia Diária',
      'Referências do Lecionário romano no Brasil. Texto oficial: '
          'Liturgia Diária das Edições CNBB.',
    ),
    (
      'Cantos do Caminho',
      'Nomes e etapas: Ressuscitou, portal do Caminho Neocatecumenal '
          'no Brasil (cn.org.br). Letras, partituras e gravações não '
          'estão no app.',
    ),
    (
      'Imagens',
      'Ilustrações originais do Dabar, inspiradas na linguagem dos '
          'ícones. Nenhuma obra do Kiko Argüello é copiada.',
    ),
    (
      'Comentários',
      'Comentários dos versículos: redação do Dabar, na tradição da '
          'Igreja. Citações dos cantos: a passagem de onde cada canto '
          'nasceu.',
    ),
    ('Sons', 'Trilha e efeitos originais sintetizados para o Dabar.'),
  ];

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, baixa ? 10 : 18),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Créditos'),
              Expanded(
                child: ListaCardsAjustada(
                  colunasLargas: 3,
                  children: [
                    for (final (titulo, texto) in _itens)
                      ShemaCard(
                        padding: EdgeInsets.all(baixa ? 10 : 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              titulo,
                              style: estiloTitulo(
                                baixa ? 15 : 17,
                                cor: ShemaColors.douradoClaro,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              texto,
                              style: TextStyle(
                                fontSize: baixa ? 12 : 13.5,
                                height: baixa ? 1.14 : 1.22,
                              ),
                            ),
                          ],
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
                                      fontSize: 13,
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
