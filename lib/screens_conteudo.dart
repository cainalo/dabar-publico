part of 'screens.dart';

// ---------------------------------------------------------------------------
// Conteúdo (Cainã, 2026-12-27): espelho das publicações
// REAIS do @dabar.catolico. Não é só a capa: cada carrossel
// inteiro entra no feed, navegável arrastando para o lado
// dentro da própria publicação (cards reais 4:5, indicador
// de posição), e cada reel entra com o vídeo real 9:16
// embutido offline (tocar toca/pausa; botão "Aprofundar"
// abre a interna) — tudo na ordem do Instagram, mais
// recente primeiro, xadrez claro/escuro como publicado,
// sem borda e nada cortado. Ao tocar, abre a página interna
// aprofundada no desenho já definido: imagem gerada própria
// de cada conteúdo no topo, fundindo na própria textura que
// rola junto com o texto bem mais completo e as fontes; as
// imagens do post ficam só no card do feed e, na interna,
// o botão "Ver a publicação" abre o carrossel/reel real em
// modal por cima da tela. Tags são só internas:
// nunca aparecem nos cards. Interface e conteúdo acompanham
// o idioma escolhido nas Configurações (PT/ES).
// ---------------------------------------------------------------------------

class ConteudoScreen extends StatefulWidget {
  const ConteudoScreen({super.key, this.store});
  final ShemaStore? store;
  @override
  State<ConteudoScreen> createState() => _ConteudoScreenState();
}

class _ConteudoScreenState extends State<ConteudoScreen> {
  String? _secao;
  bool _filtroAberto = false;

  /// Rolagem do feed vivo: alimenta o foco de cada card
  /// (centralizado levanta; reel em foco toca sozinho).
  final _rolagem = ScrollController();

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  /// Filtro do Conteúdo em menu flutuante à esquerda, perto da
  /// barra inferior (regra dos flutuantes, Cainã 2026-12-26/27):
  /// tocou, sobem as seções em pílulas coloridas; tocou numa,
  /// filtra e fecha. Sem faixa de chips no topo.
  Widget _filtroFlutuante(List<String> secoes) {
    const cores = [
      ShemaColors.dourado,
      ShemaColors.azul,
      ShemaColors.vinho,
      ShemaColors.oliva,
      ShemaColors.tijolo,
      ShemaColors.terracota,
      ShemaColors.ceu,
    ];
    Widget item(String? secao, int i) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BotaoPrincipal(
        texto: secao ?? textos.tudo,
        icone: _secao == secao ? Icons.check : Icons.filter_list,
        altura: 50,
        cor: cores[i % cores.length],
        selecionado: _secao == secao,
        onPressed: () => setState(() {
          _secao = secao;
          _filtroAberto = false;
        }),
      ),
    );
    return Positioned(
      left: 18,
      bottom: baseBotoesFlutuantes + MediaQuery.paddingOf(context).bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSlide(
            offset: _filtroAberto ? Offset.zero : const Offset(0, .18),
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: _filtroAberto ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !_filtroAberto,
                child: SizedBox(
                  width: 250,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      item(null, 0),
                      for (var i = 0; i < secoes.length; i++)
                        item(secoes[i], i + 1),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: _filtroAberto ? textos.fecharFiltro : textos.filtrarConteudo,
            child: Vidro(
              cor: ShemaColors.azulBarra,
              raio: BorderRadius.circular(999),
              elevacao: 1.1,
              desfoque: 10,
              bordaCor: ShemaColors.dourado.withValues(alpha: .55),
              onTap: () => setState(() => _filtroAberto = !_filtroAberto),
              child: SizedBox(
                width: tamanhoBotaoFlutuante,
                height: tamanhoBotaoFlutuante,
                child: Icon(
                  _filtroAberto ? Icons.close : Icons.filter_list,
                  size: 27,
                  color: ShemaColors.dourado,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Acompanha o idioma das Configurações (PT/ES).
    return ValueListenableBuilder<IdiomaApp>(
      valueListenable: idiomaAtual,
      builder: (context, _, _) {
        final secoes = <String>{
          for (final p in publicacoesInstagram) p.secaoAtual,
        }.toList();
        // Se a seção escolhida não existe no idioma novo, volta
        // para "Tudo" em vez de mostrar feed vazio.
        final secaoValida = secoes.contains(_secao) ? _secao : null;
        final publicacoes = [
          for (final p in publicacoesInstagram)
            if (secaoValida == null || p.secaoAtual == secaoValida) p,
        ];
        return Scaffold(
          body: FundoShema(
            seguroTopo: false,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Sem título de página no topo: só a casca
                // (perfil, VLD, configurações) e as capas reais
                // rolando sobre o impasto branco/bege, que rola
                // junto sem emenda (FundoImpastoApp).
                RolagemFlutuante(
                  respiroTopo: 2,
                  folgaTopoInicial: 112,
                  builder: (context, folgaTopo, folgaBase) => ListView.builder(
                    controller: _rolagem,
                    padding: EdgeInsets.fromLTRB(
                      18,
                      folgaTopo + 56,
                      18,
                      folgaBarraInferior,
                    ),
                    itemCount: publicacoes.length,
                    itemBuilder: (context, i) => _CardConteudo(
                      publicacao: publicacoes[i],
                      rolagem: _rolagem,
                      atraso: i,
                    ),
                  ),
                ),
                _filtroFlutuante(secoes),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Card do feed (Cainã, 2026-12-27): não é só a capa — o
/// carrossel INTEIRO entra na página de Conteúdo. Arrastar
/// para o lado troca o card dentro da própria publicação
/// (PageView horizontal: ganha o gesto horizontal sobre a
/// troca lateral de páginas do app, sem brigar com a
/// rolagem vertical do feed, que a arena de gestos separa
/// pela direção); tocar sem arrastar abre a página interna
/// aprofundada. Indicador de posição: contador "3/5" no
/// canto e pontinhos embaixo, legíveis, sem letrinha miúda.
/// Cards reais inteiros em 4:5, sem borda e nada cortado.
/// Reel entra com o vídeo real 9:16 (ver [_CardReel]).
class _CardConteudo extends StatelessWidget {
  const _CardConteudo({
    required this.publicacao,
    required this.rolagem,
    required this.atraso,
  });
  final PublicacaoInstagram publicacao;
  final ScrollController rolagem;
  final int atraso;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: EntradaViva(
        atraso: atraso,
        child: _FocoVivo(
          rolagem: rolagem,
          builder: (context, focado) => publicacao.ehReel
              ? _CardReel(publicacao: publicacao, focado: focado)
              : _CarrosselFeed(publicacao: publicacao),
        ),
      ),
    );
  }
}

/// Feed vivo (Cainã, 2026-12-28): o card perto do centro
/// da tela dá uma levantada suave — escala e elevação
/// crescem conforme ele centraliza ao rolar e abaixam ao
/// sair do centro, sem corte e sem atrapalhar a leitura.
/// Quem está em foco é avisado pelo [builder] (o reel em
/// foco toca sozinho, sem som; fora de foco, pausa).
class _FocoVivo extends StatefulWidget {
  const _FocoVivo({required this.rolagem, required this.builder});
  final ScrollController rolagem;
  final Widget Function(BuildContext context, bool focado) builder;
  @override
  State<_FocoVivo> createState() => _FocoVivoState();
}

class _FocoVivoState extends State<_FocoVivo> {
  final _chave = GlobalKey();
  double _foco = 0;
  bool _focado = false;

  @override
  void initState() {
    super.initState();
    widget.rolagem.addListener(_medir);
    WidgetsBinding.instance.addPostFrameCallback((_) => _medir());
  }

  @override
  void didUpdateWidget(_FocoVivo old) {
    super.didUpdateWidget(old);
    if (old.rolagem != widget.rolagem) {
      old.rolagem.removeListener(_medir);
      widget.rolagem.addListener(_medir);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _medir());
  }

  @override
  void dispose() {
    widget.rolagem.removeListener(_medir);
    super.dispose();
  }

  void _medir() {
    if (!mounted) return;
    final caixa = _chave.currentContext?.findRenderObject() as RenderBox?;
    if (caixa == null || !caixa.hasSize) return;
    final alturaTela = MediaQuery.sizeOf(context).height;
    final centro = caixa.localToGlobal(Offset(0, caixa.size.height / 2)).dy;
    final distancia = (centro - alturaTela / 2).abs();
    final foco = (1 - distancia / (alturaTela * .58)).clamp(0.0, 1.0);
    final focado = foco > .72;
    if ((foco - _foco).abs() > .02 || focado != _focado) {
      setState(() {
        _foco = foco;
        _focado = focado;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: _foco),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (context, foco, filho) => Transform.translate(
        offset: Offset(0, -8 * foco),
        child: Transform.scale(
          scale: 1 + .035 * foco,
          child: Container(
            key: _chave,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, .18 + .30 * foco),
                  offset: Offset(0, 8 + 12 * foco),
                  blurRadius: 18 + 18 * foco,
                ),
              ],
            ),
            child: filho,
          ),
        ),
      ),
      child: widget.builder(context, _focado),
    );
  }
}

void _abrirPublicacao(BuildContext context, PublicacaoInstagram publicacao) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PublicacaoConteudoScreen(publicacao: publicacao),
    ),
  );
}

/// Sombra única dos cards do feed (carrossel e reel).
const _sombraCardFeed = [
  BoxShadow(color: Color(0x59000000), offset: Offset(0, 10), blurRadius: 22),
];

class _CarrosselFeed extends StatefulWidget {
  const _CarrosselFeed({required this.publicacao});
  final PublicacaoInstagram publicacao;
  @override
  State<_CarrosselFeed> createState() => _CarrosselFeedState();
}

class _CarrosselFeedState extends State<_CarrosselFeed> {
  final _controlador = PageController();
  int _indice = 0;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final publicacao = widget.publicacao;
    final total = publicacao.cards.length;
    return Semantics(
      button: true,
      label: '${publicacao.tituloAtual} · ${textos.cardDe(_indice + 1, total)}',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: _sombraCardFeed,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Arrastar para o lado troca o card; o toque
                // sem arrasto (reconhecedor de toque perde
                // para o arrasto horizontal depois do limiar)
                // abre a página interna aprofundada.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _abrirPublicacao(context, publicacao),
                  child: PageView.builder(
                    controller: _controlador,
                    itemCount: total,
                    onPageChanged: (i) => setState(() => _indice = i),
                    itemBuilder: (context, i) => Image.asset(
                      publicacao.cards[i],
                      fit: BoxFit.cover,
                      semanticLabel: textos.cardDe(i + 1, total),
                    ),
                  ),
                ),
                // Contador de posição, grande e legível.
                Positioned(
                  top: 14,
                  right: 14,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xB3000000),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${_indice + 1}/$total',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                // Pontinhos de posição embaixo, ao centro.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 14,
                  child: IgnorePointer(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < total; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3.5),
                            width: i == _indice ? 22 : 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: i == _indice
                                  ? ShemaColors.dourado
                                  : Colors.white.withValues(alpha: .75),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: const Color(0x66000000),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x80000000),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                      ],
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
}

/// Reel no feed: vídeo real embutido offline, inteiro em
/// 9:16 sem corte, capa real como poster. Tocar no vídeo
/// toca/pausa; aprofundar é um botão claro próprio
/// ("Aprofundar", canto superior direito), sem conflito
/// com o toque de play/pausa.
class _CardReel extends StatelessWidget {
  const _CardReel({required this.publicacao, required this.focado});
  final PublicacaoInstagram publicacao;

  /// Em foco no centro da tela: toca sozinho, sem som.
  final bool focado;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: _sombraCardFeed,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: _ReelPlayer(
            publicacao: publicacao,
            autoPlay: focado,
            onAprofundar: () => _abrirPublicacao(context, publicacao),
          ),
        ),
      ),
    );
  }
}

/// Player do reel (feed e modal da publicação): capa real
/// como poster até o vídeo entrar. Feed vivo (Cainã,
/// 2026-12-28): em foco na tela, toca sozinho SEM som;
/// fora de foco, pausa. Tocar uma vez liga o som; tocar de
/// novo pausa; tocar pausado volta com som. Barra de
/// progresso com tempo e botão de aprofundar quando
/// [onAprofundar] existe (só no feed).
class _ReelPlayer extends StatefulWidget {
  const _ReelPlayer({
    required this.publicacao,
    this.onAprofundar,
    this.autoPlay = false,
  });
  final PublicacaoInstagram publicacao;
  final VoidCallback? onAprofundar;

  /// Em foco: autoplay sem som; fora de foco: pausa.
  final bool autoPlay;
  @override
  State<_ReelPlayer> createState() => _ReelPlayerState();
}

class _ReelPlayerState extends State<_ReelPlayer> {
  late final VideoPlayerController _controlador = VideoPlayerController.asset(
    widget.publicacao.video!,
  );
  bool _iniciado = false;
  bool _tocando = false;
  bool _comSom = false;
  bool _pausadoPeloUsuario = false;

  @override
  void initState() {
    super.initState();
    _controlador.addListener(_aoMudar);
    if (widget.autoPlay) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _sincronizarAutoPlay(),
      );
    }
  }

  @override
  void didUpdateWidget(_ReelPlayer old) {
    super.didUpdateWidget(old);
    if (old.autoPlay != widget.autoPlay) _sincronizarAutoPlay();
  }

  Future<void> _garantirIniciado() async {
    if (_iniciado) return;
    _iniciado = true;
    await _controlador.initialize();
    await _controlador.setLooping(true);
    await _controlador.setVolume(_comSom ? 1 : 0);
    if (mounted) setState(() {});
  }

  Future<void> _sincronizarAutoPlay() async {
    if (!mounted) return;
    if (widget.autoPlay) {
      if (_pausadoPeloUsuario) return;
      await _garantirIniciado();
      if (!mounted || !widget.autoPlay) return;
      await _controlador.setVolume(_comSom ? 1 : 0);
      await _controlador.play();
    } else if (_iniciado && _controlador.value.isPlaying) {
      await _controlador.pause();
    }
  }

  void _aoMudar() {
    if (!mounted) return;
    final tocando = _controlador.value.isPlaying;
    if (tocando != _tocando) setState(() => _tocando = tocando);
  }

  @override
  void dispose() {
    _controlador.removeListener(_aoMudar);
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _tocarOuPausar() async {
    if (!_iniciado) {
      _comSom = true;
      _pausadoPeloUsuario = false;
      await _garantirIniciado();
      if (!mounted) return;
      await _controlador.setVolume(1);
      await _controlador.play();
      return;
    }
    if (_controlador.value.isPlaying && !_comSom) {
      // Autoplay sem som: o primeiro toque liga o som.
      _comSom = true;
      await _controlador.setVolume(1);
      if (mounted) setState(() {});
    } else if (_controlador.value.isPlaying) {
      _pausadoPeloUsuario = true;
      await _controlador.pause();
    } else {
      _comSom = true;
      _pausadoPeloUsuario = false;
      await _controlador.setVolume(1);
      await _controlador.play();
    }
  }

  String _tempo(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final publicacao = widget.publicacao;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Poster: capa real 9:16 inteira, sem corte. Fica
        // atrás do vídeo; quando o vídeo toca, cobre.
        Image.asset(
          publicacao.capa,
          fit: BoxFit.cover,
          semanticLabel: publicacao.tituloAtual,
        ),
        if (_iniciado && _controlador.value.isInitialized)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controlador.value.size.width,
              height: _controlador.value.size.height,
              child: VideoPlayer(_controlador),
            ),
          ),
        // Toque em qualquer lugar do vídeo: toca/pausa.
        Positioned.fill(
          child: Semantics(
            button: true,
            label: _tocando && !_comSom
                ? textos.ativarSomReel
                : _tocando
                ? textos.pausarReel
                : textos.assistirReel,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _tocarOuPausar,
              child: const SizedBox.expand(),
            ),
          ),
        ),
        // Botão claro de aprofundar (só no feed), acima da
        // área de toque do vídeo para não dar conflito.
        if (widget.onAprofundar != null)
          Positioned(
            top: 14,
            right: 14,
            child: Semantics(
              button: true,
              label: textos.aprofundar,
              child: Material(
                color: ShemaColors.dourado,
                borderRadius: BorderRadius.circular(999),
                elevation: 6,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: widget.onAprofundar,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          textos.aprofundar,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2A1D0E),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward,
                          size: 20,
                          color: Color(0xFF2A1D0E),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        // Tocando sem som (autoplay em foco): selo claro de
        // que tocar liga o som.
        if (_tocando && !_comSom)
          Positioned(
            left: 14,
            bottom: 64,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xB3000000),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Icon(
                  Icons.volume_off,
                  size: 22,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        // Play grande ao centro quando pausado/parado.
        if (!_tocando)
          IgnorePointer(
            child: Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: const Color(0x99000000),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ShemaColors.dourado.withValues(alpha: .8),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.play_arrow,
                  size: 52,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        // Controles embaixo: pausa/play, progresso e tempo.
        if (_iniciado)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: _controlador,
              builder: (context, valor, _) {
                final duracao = valor.duration;
                final fracao = duracao.inMilliseconds == 0
                    ? 0.0
                    : (valor.position.inMilliseconds / duracao.inMilliseconds)
                          .clamp(0.0, 1.0);
                return Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 16, 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xCC000000)],
                    ),
                  ),
                  child: Row(
                    children: [
                      Semantics(
                        button: true,
                        label: _tocando
                            ? textos.pausarReel
                            : textos.assistirReel,
                        child: GestureDetector(
                          onTap: _tocarOuPausar,
                          child: Icon(
                            _tocando ? Icons.pause : Icons.play_arrow,
                            size: 34,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: fracao,
                            minHeight: 7,
                            backgroundColor: Colors.white.withValues(
                              alpha: .35,
                            ),
                            valueColor: const AlwaysStoppedAnimation(
                              ShemaColors.dourado,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${_tempo(valor.position)} / ${_tempo(duracao)}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Página interna aprofundada (Cainã, 2026-12-27/28): bem
/// mais completa que o carrossel e no desenho já definido
/// antes — uma imagem gerada específica para cada conteúdo
/// (nunca a capa do post), pintura no topo fundindo na
/// própria textura impasto que continua atrás do texto
/// aprofundado, tudo rolando junto, sem degradê,
/// transparência, véu, sombra nem fonte cursiva sobre a
/// pintura. As imagens da publicação ficam só no card do
/// feed; aqui, o botão "Ver a publicação" abre o
/// carrossel/reel real em modal por cima da tela. Botão
/// para o post exato no Instagram. Voltar flutuante à
/// direita acima da barra, sem setinha no topo.
class PublicacaoConteudoScreen extends StatelessWidget {
  const PublicacaoConteudoScreen({super.key, required this.publicacao});
  final PublicacaoInstagram publicacao;

  String get _textura => publicacao.clara
      ? 'assets/capas/impasto-clara-1.webp'
      : 'assets/capas/impasto-azul-1.webp';

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IdiomaApp>(
      valueListenable: idiomaAtual,
      builder: (context, _, _) {
        final clara = publicacao.clara;
        final corTitulo = clara ? const Color(0xFF2A1D0E) : ShemaColors.creme;
        final corTexto = clara ? const Color(0xFF382A16) : ShemaColors.creme;
        final corKicker = clara
            ? const Color(0xFF8A5A00)
            : const Color(0xFFFFC21F);
        final alturaTela = MediaQuery.sizeOf(context).height;
        // Arte interna 720×900 inteira, proporcional à
        // largura: cena no topo, dissolvendo na textura da
        // própria pintura, que continua atrás do texto.
        final alturaArte = MediaQuery.sizeOf(context).width * 900 / 720;
        Widget botaoPublicacao() => BotaoPrincipal(
          texto: publicacao.ehReel
              ? textos.verReelPublicacao
              : textos.verPublicacao,
          icone: publicacao.ehReel
              ? Icons.play_circle_fill
              : Icons.photo_library,
          cor: ShemaColors.dourado,
          altura: 56,
          onPressed: () => _mostrarPublicacaoModal(context, publicacao),
        );
        Widget botaoInstagram() => BotaoPrincipal(
          texto: publicacao.ehReel ? textos.verEsteReel : textos.verEstePost,
          icone: Icons.open_in_new,
          cor: ShemaColors.azul,
          altura: 54,
          onPressed: () => launchUrl(
            Uri.parse(publicacao.linkInstagram!),
            mode: LaunchMode.externalApplication,
          ),
        );
        return Scaffold(
          backgroundColor: clara
              ? const Color(0xFFF1E2C4)
              : const Color(0xFF0D1526),
          body: Stack(
            fit: StackFit.expand,
            children: [
              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: alturaTela),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Imagem e fundo uma coisa só: a pintura
                      // própria deste conteúdo, opaca, com a
                      // faixa de textura da base repetida
                      // espelhada até o fim do texto e acima
                      // do topo no overscroll — sem emenda,
                      // sem branco, sem outra textura.
                      Positioned.fill(
                        child: IgnorePointer(
                          child: _TelaCompridaImpasto(
                            capa: publicacao.imagemInterna,
                            textura: _textura,
                            clara: clara,
                            alturaDesenho: alturaArte,
                            continuacaoDaPintura: true,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Respiro da cena: o título entra já
                          // sobre a textura vazia da própria
                          // pintura, abaixo da dissolução.
                          Semantics(
                            label: publicacao.tituloAtual,
                            image: true,
                            child: SizedBox(height: alturaArte * .66),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ('${publicacao.secaoAtual} · '
                                          '${publicacao.dataFormatada}'
                                          '${publicacao.ehReel ? ' · ${textos.reelPublicado}' : ''}')
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.1,
                                    color: corKicker,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  publicacao.tituloAtual,
                                  style: estiloTitulo(32, cor: corTitulo),
                                ),
                                const SizedBox(height: 18),
                                Padding(
                                  padding: const EdgeInsets.only(right: 72),
                                  child: botaoPublicacao(),
                                ),
                                if (publicacao.linkInstagram != null) ...[
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 72),
                                    child: botaoInstagram(),
                                  ),
                                ],
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    14,
                                    16,
                                    14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: clara
                                        ? const Color(0x66FFFFFF)
                                        : const Color(0x66121216),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color:
                                          (clara
                                                  ? const Color(0xFF8A5A00)
                                                  : ShemaColors.dourado)
                                              .withValues(alpha: .6),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '“${publicacao.citacaoAtual}”',
                                        style: TextStyle(
                                          fontFamily: 'ShemaSerif',
                                          fontStyle: FontStyle.italic,
                                          fontSize: 18,
                                          height: 1.4,
                                          color: corTexto,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        publicacao.referenciaAtual,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: corKicker,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                for (final p
                                    in publicacao.aprofundamentoAtual) ...[
                                  Text(
                                    p,
                                    textAlign: TextAlign.justify,
                                    style: TextStyle(
                                      fontSize: 17.5,
                                      height: 1.55,
                                      color: corTexto,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Text(
                                  '${textos.fontes}: '
                                  '${publicacao.fontesAtual}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.45,
                                    fontStyle: FontStyle.italic,
                                    color: corTexto,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Padding(
                                  padding: const EdgeInsets.only(right: 72),
                                  child: botaoPublicacao(),
                                ),
                                if (publicacao.linkInstagram != null) ...[
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 72),
                                    child: botaoInstagram(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 110),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const BotaoVoltarFlutuante(),
            ],
          ),
        );
      },
    );
  }
}

/// Modal da publicação real (Cainã, 2026-12-28): por cima
/// da página interna, o carrossel inteiro arrastável card a
/// card (ou o reel reproduzível), com contador, pontinhos,
/// legenda/roteiro e botão de fechar que volta à interna.
/// Nada cortado: cards 4:5 e vídeo 9:16 na proporção real.
Future<void> _mostrarPublicacaoModal(
  BuildContext context,
  PublicacaoInstagram publicacao,
) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xD9000000),
    builder: (_) => _ModalPublicacao(publicacao: publicacao),
  );
}

class _ModalPublicacao extends StatefulWidget {
  const _ModalPublicacao({required this.publicacao});
  final PublicacaoInstagram publicacao;
  @override
  State<_ModalPublicacao> createState() => _ModalPublicacaoState();
}

class _ModalPublicacaoState extends State<_ModalPublicacao> {
  final _controlador = PageController();
  int _indice = 0;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final publicacao = widget.publicacao;
    final clara = publicacao.clara;
    final corTexto = clara ? const Color(0xFF382A16) : ShemaColors.creme;
    final corTitulo = clara ? const Color(0xFF2A1D0E) : ShemaColors.creme;
    final total = publicacao.cards.length;
    final altura = MediaQuery.sizeOf(context).height * .94;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        height: altura,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          image: DecorationImage(
            image: AssetImage(
              clara
                  ? 'assets/capas/impasto-clara-1.webp'
                  : 'assets/capas/impasto-azul-1.webp',
            ),
            fit: BoxFit.cover,
          ),
          border: Border.all(
            color: ShemaColors.dourado.withValues(alpha: .65),
            width: 1.4,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              offset: Offset(0, 16),
              blurRadius: 34,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        publicacao.tituloAtual,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: estiloTitulo(20, cor: corTitulo),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      button: true,
                      label: textos.fecharPublicacao,
                      child: Material(
                        color: ShemaColors.dourado,
                        shape: const CircleBorder(),
                        elevation: 5,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).pop(),
                          child: const SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(
                              Icons.close,
                              size: 27,
                              color: Color(0xFF2A1D0E),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (publicacao.ehReel)
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 9 / 16,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: _ReelPlayer(
                            publicacao: publicacao,
                            autoPlay: true,
                          ),
                        ),
                      ),
                    ),
                  )
                else ...[
                  AspectRatio(
                    aspectRatio: 4 / 5,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            PageView.builder(
                              controller: _controlador,
                              itemCount: total,
                              onPageChanged: (i) => setState(() => _indice = i),
                              itemBuilder: (context, i) => Image.asset(
                                publicacao.cards[i],
                                fit: BoxFit.cover,
                                semanticLabel: textos.cardDe(i + 1, total),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: IgnorePointer(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xB3000000),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${_indice + 1}/$total',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < total; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 3.5),
                          width: i == _indice ? 22 : 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: i == _indice
                                ? ShemaColors.dourado
                                : (clara
                                          ? const Color(0xFF8A5A00)
                                          : Colors.white)
                                      .withValues(alpha: .55),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  publicacao.ehReel
                      ? textos.roteiroDoReel
                      : textos.legendaPublicacao,
                  style: estiloTitulo(20, cor: corTitulo),
                ),
                const SizedBox(height: 8),
                if (publicacao.ehReel)
                  SizedBox(
                    height: 104,
                    child: SingleChildScrollView(
                      child: Text(
                        publicacao.legendaAtual,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: corTexto,
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        publicacao.legendaAtual,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: corTexto,
                        ),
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
}

/// Fundo do capítulo da Bíblia aberto: uma imagem bem comprida —
/// desenho em cima, resto só a textura de pincelada grossa
/// continuando sem fim. A textura se repete em ladrilhos
/// espelhados na vertical (o fim de um é o começo do
/// próximo, sem emenda nem corte) até cobrir a altura
/// inteira do texto, seja ele curto ou longo. Vive dentro
/// da rolagem: sobe junto com imagem e texto.
class _TelaCompridaImpasto extends StatelessWidget {
  const _TelaCompridaImpasto({
    required this.capa,
    required this.textura,
    required this.clara,
    required this.alturaDesenho,
    this.capaReserva,
    this.continuacaoDaPintura = false,
  });
  final String capa;
  final String textura;
  final bool clara;
  final double alturaDesenho;

  /// Capítulo da Bíblia (Cainã, 2026-12-27): a pintura e o
  /// fundo são UMA COISA SÓ. A arte do capítulo já nasce com
  /// a cena no topo dissolvendo, dentro da própria imagem,
  /// na textura impasto que continua pela página — mesmo
  /// traço, mesma tinta. Por isso aqui NÃO entra degradê,
  /// transparência, véu nem sombra de código sobre a
  /// pintura: o fundo abaixo do desenho é a faixa de
  /// textura da própria pintura, repetida espelhada, para
  /// a pincelada continuar sem emenda até o fim do texto.
  final bool continuacaoDaPintura;

  /// Imagem de reserva se a capa ainda não existe no
  /// aparelho (capítulos aguardando a pintura própria).
  final String? capaReserva;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Fundo nunca desgruda do topo nem do fim.
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            // Textura espelhada contínua estendida 1200
            // acima e abaixo: overscroll revela a mesma
            // pincelada rolando junto, sem emenda no topo,
            // sem emenda no fim, sem branco/cor lisa.
            if (!continuacaoDaPintura) ...[
              Positioned(
                top: -1200,
                bottom: -1200,
                left: 0,
                right: 0,
                child: TexturaImpastoEspelhada(asset: textura),
              ),
              // Véu leve e uniforme sobre a textura (não é
              // fundo de cor lisa): só assenta a leitura,
              // a pincelada grossa continua bem visível.
              // No capítulo não entra véu nenhum: a textura
              // é a da própria pintura.
              Positioned(
                top: -1200,
                bottom: -1200,
                left: 0,
                right: 0,
                child: ColoredBox(
                  color: clara
                      ? const Color(0x24FFF6E3)
                      : const Color(0x38000000),
                ),
              ),
            ],
            // Capítulo: abaixo do desenho, o fundo é a
            // faixa de textura da própria pintura repetida
            // espelhada — a mesma pincelada continua, sem
            // textura de outro arquivo e sem emenda.
            if (continuacaoDaPintura)
              Positioned(
                top: alturaDesenho,
                left: 0,
                right: 0,
                height:
                    (constraints.maxHeight.isFinite
                        ? constraints.maxHeight
                        : alturaDesenho) -
                    alturaDesenho +
                    1200,
                child: _continuacao(constraints.maxWidth),
              ),
            // O desenho, nítido no topo, fundindo na
            // textura na base — continuação da mesma tela,
            // sem emenda nem corte. Acima do topo vai o
            // mesmo desenho ESPELHADO: ao puxar a página
            // para baixo (overscroll), a pintura continua
            // sem linha reta de recorte — o fundo nunca
            // desgruda do topo.
            Positioned(
              top: -alturaDesenho,
              left: 0,
              right: 0,
              height: alturaDesenho,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(1, -1, 1),
                child: _desenho(),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: alturaDesenho,
              child: _desenho(),
            ),
          ],
        );
      },
    );
  }

  Widget _imagem() {
    return Image.asset(
      capa,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: capaReserva == null
          ? null
          : (_, _, _) => Image.asset(
              capaReserva!,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
    );
  }

  Widget _desenho() {
    // Capítulo: pintura inteira, opaca, sem degradê nem
    // transparência — a dissolução cena→textura já está
    // pintada dentro da própria arte.
    if (continuacaoDaPintura) return _imagem();
    return ShaderMask(
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.62, 1],
        colors: [Colors.white, Colors.transparent],
      ).createShader(rect),
      blendMode: BlendMode.dstIn,
      child: _imagem(),
    );
  }

  /// Fundo do capítulo: faixa de textura da base da
  /// própria pintura, repetida espelhada para baixo.
  /// A primeira faixa é o espelho da base do desenho,
  /// então a pincelada continua exatamente onde o
  /// desenho termina — sem emenda, sem outra textura.
  Widget _continuacao(double largura) {
    // Faixa curta da base: só textura, abaixo do
    // título desenhado na arte.
    const faixa = 28.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final total = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : faixa * 8;
        final quantidade = (total / faixa).ceil();
        return ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: total,
            maxHeight: total + faixa * 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < quantidade; i++)
                  SizedBox(
                    height: faixa,
                    width: largura,
                    child: ClipRect(
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.diagonal3Values(
                          1,
                          i.isEven ? -1 : 1,
                          1,
                        ),
                        child: OverflowBox(
                          alignment: Alignment.bottomCenter,
                          minHeight: alturaDesenho,
                          maxHeight: alturaDesenho,
                          child: SizedBox(
                            width: largura,
                            height: alturaDesenho,
                            child: _imagem(),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
