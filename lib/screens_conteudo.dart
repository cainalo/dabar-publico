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
//
// Correção 2026-12-28: o feed NÃO tem card da Palavra do
// dia nem do Santo do dia — só as publicações (a Liturgia
// entra como publicação); Palavra/Santo ficam na página da
// Liturgia. Sem check/bookmark sobre o post (Cainã,
// 2026-12-28: ele não pediu; interações só pelo fitilho); a página
// interna ganha Guardar/Marcar como lido e Ouvir/Escuchar só
// com gravação na voz do perfil (Serena/Forte; Cainã,
// 2026-12-28: a voz padrão do aparelho é ruim, sem TTS). Sem
// gravação registrada para a publicação, o limite é declarado
// na tela. Parando ao sair, ao abrir a publicação em modal e
// ao sair para o Instagram.
// ---------------------------------------------------------------------------

class ConteudoScreen extends StatefulWidget {
  const ConteudoScreen({super.key, this.store});
  final ShemaStore? store;
  @override
  State<ConteudoScreen> createState() => _ConteudoScreenState();
}

class _ConteudoScreenState extends State<ConteudoScreen> {
  String? _secao;

  /// Rolagem do feed vivo: alimenta o foco de cada card
  /// (centralizado levanta; reel em foco toca sozinho).
  final _rolagem = ScrollController();
  bool _puxandoFitilho = false;

  @override
  void initState() {
    super.initState();
    // Coleção e santos seguidos vivem no aparelho: carrega uma
    // vez; a interface ouve os notifiers e se atualiza sozinha.
    unawaited(_carregarColecaoESeguidos());
  }

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  /// Filtro do feed na barra auxiliar café (Cainã,
  /// 2026-12-28): abinhas nas bordas, puxar abre a barra
  /// com as seções. Nada de botão redondo.
  Widget _filtroFlutuante(List<String> secoes) {
    Widget chip(String? secao) {
      final selecionado = _secao == secao;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _secao = secao),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: selecionado
                  ? ShemaColors.dourado
                  : const Color(0x33FFF3DC),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              secao ?? textos.tudo,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: selecionado
                    ? ShemaColors.tinta
                    : const Color(0xFFFFF3DC),
              ),
            ),
          ),
        ),
      );
    }

    return BarraAuxiliarAbinhas(
      rotulo: textos.filtrarConteudo,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [chip(null), for (final secao in secoes) chip(secao)],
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
                  builder: (context, folgaTopo, folgaBase) => AnimatedBuilder(
                    // Guardar/lido e seguir/deixar de seguir
                    // refletem na hora em todo o feed.
                    animation: Listenable.merge([
                      ColecaoPessoal.instancia,
                      SantosSeguidos.instancia,
                    ]),
                    builder: (context, _) {
                      return ListView.builder(
                        controller: _rolagem,
                        padding: EdgeInsets.fromLTRB(
                          18,
                          folgaTopo + 124,
                          18,
                          folgaBarraInferior,
                        ),
                        physics: _puxandoFitilho
                            ? const NeverScrollableScrollPhysics()
                            : null,
                        itemCount: publicacoes.length,
                        itemBuilder: (context, i) => _CardConteudo(
                          publicacao: publicacoes[i],
                          rolagem: _rolagem,
                          atraso: i,
                          aoPuxarFitilho: (puxando) {
                            if (_puxandoFitilho != puxando) {
                              setState(() => _puxandoFitilho = puxando);
                            }
                          },
                        ),
                      );
                    },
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
    this.aoPuxarFitilho,
  });
  final PublicacaoInstagram publicacao;
  final ScrollController rolagem;
  final int atraso;
  final ValueChanged<bool>? aoPuxarFitilho;

  @override
  Widget build(BuildContext context) {
    // Espaçamento entre publicações: 24 no total (a ponta do
    // fitilho ocupa os 24 abaixo do card, em _PostSocial).
    return EntradaViva(
      atraso: atraso,
      child: _FocoVivo(
        rolagem: rolagem,
        builder: (context, focado) => _PostSocial(
          publicacao: publicacao,
          focado: focado,
          aoPuxarFitilho: aoPuxarFitilho,
          child: publicacao.ehReel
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
    // Remede após assentar a rolagem/layout, senão o fitilho
    // do post centralizado pode não sair.
    WidgetsBinding.instance.addPostFrameCallback((_) => _medir());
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
            // Sem camada cinza sob o post (Cainã, 2026-12-28):
            // o levantamento é só escala/subida, sem sombra
            // pesada desenhando um retângulo atrás do card.
            decoration: const BoxDecoration(),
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
const _sombraCardFeed = <BoxShadow>[];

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
                  itemBuilder: (context, i) => ClipRRect(
                    borderRadius: cantosImagemCarrossel(i, total),
                    child: Image.asset(
                      publicacao.cards[i],
                      fit: BoxFit.cover,
                      semanticLabel: textos.cardDe(i + 1, total),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: _ContadorCarrossel(indice: _indice, total: total),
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
                            border: Border.all(color: const Color(0x66000000)),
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
          child: Stack(
            fit: StackFit.expand,
            children: [
              _ReelPlayer(
                publicacao: publicacao,
                autoPlay: focado,
                onAprofundar: () => _abrirPublicacao(context, publicacao),
              ),
            ],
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
/// feed; aqui, só no fim da leitura (Cainã, 2026-12-28:
/// sem duplicar no topo), o botão "Ver a publicação" abre
/// o carrossel/reel real em modal por cima da tela, junto
/// do botão para o post exato no Instagram. Voltar
/// flutuante à direita acima da barra, sem setinha no topo.
class PublicacaoConteudoScreen extends StatefulWidget {
  const PublicacaoConteudoScreen({super.key, required this.publicacao});
  final PublicacaoInstagram publicacao;

  @override
  State<PublicacaoConteudoScreen> createState() =>
      _PublicacaoConteudoScreenState();
}

class _PublicacaoConteudoScreenState extends State<PublicacaoConteudoScreen>
    with WidgetsBindingObserver {
  PublicacaoInstagram get publicacao => widget.publicacao;

  /// Ouvir/Escuchar: só gravação na voz do perfil
  /// (Serena/Forte), pela chave `conteudo:<id>` do catálogo.
  /// A interna abre pelo feed sem store à mão: o perfil vigente
  /// vem do espelho da store ([perfilVozAtual]).
  late final _vozGravada = VozGravadaLeitura(perfil: () => perfilVozAtual);
  late final _audio = ControladorAudioLeitura(voz: _vozGravada);
  StreamSubscription<SituacaoAudioLeitura>? _assinaturaAudio;
  SituacaoAudioLeitura _situacaoAudio = const SituacaoAudioLeitura();

  String get _donoAudio => 'conteudo:${publicacao.id}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_carregarColecaoESeguidos());
    _assinaturaAudio = _audio.mudancas.listen((situacao) {
      if (mounted) setState(() => _situacaoAudio = situacao);
    });
    // Trocou o idioma no meio da leitura: para, para não seguir
    // falando o texto do idioma anterior.
    idiomaAtual.addListener(_pararAudio);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    // Saiu do app (ou a tela apagou): a leitura para, nunca
    // continua falando sozinha em segundo plano.
    if (estado == AppLifecycleState.paused ||
        estado == AppLifecycleState.inactive ||
        estado == AppLifecycleState.detached) {
      _pararAudio();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    idiomaAtual.removeListener(_pararAudio);
    // Sair da interna para a leitura desta publicação.
    unawaited(_assinaturaAudio?.cancel());
    unawaited(_audio.dispose());
    super.dispose();
  }

  void _pararAudio() => unawaited(_audio.parar(dono: _donoAudio));

  Future<void> _ouvirOuPausar() async {
    final situacao = _situacaoAudio;
    if (situacao.falando) {
      await _audio.pausar(dono: _donoAudio);
      return;
    }
    if (situacao.pausado) {
      await _audio.retomar(dono: _donoAudio);
      return;
    }
    final texto = [
      publicacao.tituloAtual,
      '${publicacao.citacaoAtual} — ${publicacao.referenciaAtual}',
      ...publicacao.aprofundamentoAtual,
    ].join('\n\n');
    _vozGravada.preparar(_donoAudio);
    await _audio.ler(
      texto,
      dono: _donoAudio,
      idioma: emEspanhol ? IdiomaLeitura.espanol : IdiomaLeitura.portugues,
    );
  }

  /// Ações da interna: Ouvir/Escuchar (com Pausar/Continuar e
  /// Parar), Guardar e Marcar como lido persistentes, e — nas
  /// publicações de santo do catálogo — Seguir e Ver perfil.
  Widget _acoesInterna() {
    final situacao = _situacaoAudio;
    return AnimatedBuilder(
      animation: Listenable.merge([
        ColecaoPessoal.instancia,
        SantosSeguidos.instancia,
      ]),
      builder: (context, _) {
        final colecao = ColecaoPessoal.instancia;
        final guardado = colecao.ehFavorito(
          TipoColecao.conteudo,
          publicacao.id,
        );
        final lido = colecao.foiLido(TipoColecao.conteudo, publicacao.id);
        final santoId = publicacao.santoId;
        final seguindo =
            santoId != null && SantosSeguidos.instancia.segue(santoId);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: BotaoPrincipal(
                    texto: situacao.falando
                        ? textos.pausar
                        : situacao.pausado
                        ? textos.continuar
                        : textos.ouvir,
                    icone: situacao.falando ? Icons.pause : Icons.volume_up,
                    cor: ShemaColors.oliva,
                    altura: 54,
                    onPressed: () => unawaited(_ouvirOuPausar()),
                  ),
                ),
                if (situacao.ativo) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: textos.parar,
                      icone: Icons.stop,
                      cor: ShemaColors.tijolo,
                      altura: 54,
                      onPressed: _pararAudio,
                    ),
                  ),
                ],
              ],
            ),
            if (situacao.ativo && situacao.totalTrechos > 0) ...[
              const SizedBox(height: 8),
              Text(
                '${situacao.indiceAtual + 1}/${situacao.totalTrechos}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: publicacao.clara
                      ? const Color(0xFF8A5A00)
                      : const Color(0xFFFFC21F),
                ),
              ),
            ],
            if (situacao.estado == EstadoAudioLeitura.erro) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.volume_off,
                    size: 22,
                    color: publicacao.clara
                        ? const Color(0xFF8A5A00)
                        : const Color(0xFFFFC21F),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      situacao.erro is SemGravacaoLeituraException
                          ? textos.semGravacaoNaVoz(
                              (situacao.erro as SemGravacaoLeituraException)
                                  .perfilNome,
                            )
                          : textos.naoConseguiTocarVoz,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: publicacao.clara
                            ? const Color(0xFF382A16)
                            : ShemaColors.creme,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: BotaoPrincipal(
                    texto: guardado ? textos.guardado : textos.guardar,
                    icone: guardado ? Icons.bookmark : Icons.bookmark_border,
                    cor: ShemaColors.dourado,
                    altura: 54,
                    selecionado: guardado,
                    onPressed: () => unawaited(
                      _alternarColecao(
                        context,
                        () => colecao.alternarFavorito(
                          TipoColecao.conteudo,
                          publicacao.id,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BotaoPrincipal(
                    texto: lido ? textos.jaLido : textos.marcarLido,
                    icone: Icons.check_circle,
                    cor: ShemaColors.ceu,
                    altura: 54,
                    selecionado: lido,
                    onPressed: () => unawaited(
                      _alternarColecao(
                        context,
                        () => colecao.alternarLido(
                          TipoColecao.conteudo,
                          publicacao.id,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (santoId != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: BotaoPrincipal(
                      texto: seguindo ? textos.seguindo : textos.seguir,
                      icone: seguindo ? Icons.check : Icons.person_add_alt_1,
                      cor: ShemaColors.vinho,
                      altura: 54,
                      selecionado: seguindo,
                      onPressed: () =>
                          unawaited(_alternarSeguir(context, santoId)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: textos.verPerfil,
                      icone: Icons.auto_stories,
                      cor: ShemaColors.azul,
                      altura: 54,
                      onPressed: () {
                        _pararAudio();
                        _abrirPerfilSanto(context, santoId);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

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
        // AMOSTRA fundo longo (Cainã, 2026-12-28, item 6): só
        // esta interna — Angelus 27/12, clara — troca a faixa
        // de 28px copiada/espelhada por UMA textura longa
        // única (720×2880, traços marcados, sem repetição),
        // grudada embaixo da pintura e no fim da página, com
        // overscroll ancorado (só estica um pouco, topo no
        // topo e fim no fim, nunca desgruda nem desce
        // continuando a textura). As outras internas, os
        // capítulos e as páginas iniciais ficam como estão
        // até ele aprovar a amostra pelos prints.
        // Fundo página inteira em todas as internas
        // (2026-12-28): textura longa única, sem faixa de
        // 28px, overscroll ancorado. Ver
        // fundo_pagina_inteira.dart.
        Widget botaoPublicacao() => BotaoPrincipal(
          texto: publicacao.ehReel
              ? textos.verReelPublicacao
              : textos.verPublicacao,
          icone: publicacao.ehReel
              ? Icons.play_circle_fill
              : Icons.photo_library,
          cor: ShemaColors.dourado,
          altura: 56,
          onPressed: () {
            // Modal da publicação por cima: a leitura para.
            _pararAudio();
            unawaited(_mostrarPublicacaoModal(context, publicacao));
          },
        );
        Widget botaoInstagram() => BotaoPrincipal(
          texto: publicacao.ehReel ? textos.verEsteReel : textos.verEstePost,
          icone: Icons.open_in_new,
          cor: ShemaColors.azul,
          altura: 54,
          onPressed: () {
            // Saiu para o Instagram: a leitura para antes.
            _pararAudio();
            unawaited(
              launchUrl(
                Uri.parse(publicacao.linkInstagram!),
                mode: LaunchMode.externalApplication,
              ),
            );
          },
        );
        return Scaffold(
          backgroundColor: clara
              ? const Color(0xFFF1E2C4)
              : const Color(0xFF0D1526),
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Amostra: física que trava na borda (nada de
              // conteúdo descendo e revelando continuação da
              // textura) + esticão ancorado do Android 12 —
              // puxar no topo estica um pouco com o topo
              // grudado no topo; puxar no fim, com o fim
              // grudado no fim. Fora da amostra, a rolagem
              // elástica de sempre.
              StretchingOverscrollIndicator(
                axisDirection: AxisDirection.down,
                child: SingleChildScrollView(
                  physics: fisicaAncorada,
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
                            child: FundoPaginaInteira(
                              tom: clara
                                  ? TomFundoPagina.clara
                                  : TomFundoPagina.azul,
                              capa: publicacao.imagemInterna,
                              alturaDesenho: alturaArte,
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
                                  _acoesInterna(),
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
                                  // Conjunto único, no fim da
                                  // leitura (Cainã, 2026-12-28):
                                  // nada duplicado no topo.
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
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PageView.builder(
                          controller: _controlador,
                          itemCount: total,
                          onPageChanged: (i) => setState(() => _indice = i),
                          itemBuilder: (context, i) => ClipRRect(
                            borderRadius: cantosImagemCarrossel(i, total),
                            child: Image.asset(
                              publicacao.cards[i],
                              fit: BoxFit.cover,
                              semanticLabel: textos.cardDe(i + 1, total),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: _ContadorCarrossel(
                            indice: _indice,
                            total: total,
                          ),
                        ),
                      ],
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

/// Carrega coleção e santos seguidos do aparelho. Falha de
/// leitura não quebra a tela: os botões tentam de novo ao tocar
/// (cada alteração recarrega antes de gravar).
Future<void> _carregarColecaoESeguidos() async {
  try {
    await Future.wait([
      ColecaoPessoal.instancia.carregar(),
      SantosSeguidos.instancia.carregar(),
    ]);
  } catch (_) {
    // Sem coleção carregada, os estados nascem desligados; o
    // toque seguinte tenta carregar outra vez.
  }
}

void _avisarFalhaGuardar(BuildContext context) {
  if (!context.mounted) return;
  _avisar(
    context,
    emEspanhol
        ? 'No se pudo guardar en este dispositivo.'
        : 'Não consegui guardar neste aparelho.',
  );
}

Future<void> _alternarColecao(
  BuildContext context,
  Future<bool> Function() acao,
) async {
  try {
    await acao();
  } catch (_) {
    if (context.mounted) _avisarFalhaGuardar(context);
  }
}

Future<void> _alternarSeguir(BuildContext context, String santoId) async {
  try {
    await SantosSeguidos.instancia.alternar(santoId);
  } catch (_) {
    if (context.mounted) _avisarFalhaGuardar(context);
  }
}

void _abrirPerfilSanto(BuildContext context, String santoNome) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => HistoriaSantoScreen(
        decoracao: decoracaoDoDia(),
        santoNome: santoNome,
      ),
    ),
  );
}

/// Santos de hoje pelo catálogo; sem ficha do dia, cai para o
/// santo da Liturgia do dia, se ele tiver ficha.
List<SantoInfo> _santosDoDiaDeHoje(DateTime hoje) {
  final doDia = santosDoDia(hoje);
  if (doDia.isNotEmpty) return doDia;
  final nomeLiturgia = decoracaoDoDia(hoje).liturgia.santo;
  final info = nomeLiturgia.isEmpty ? null : santoInfoPorNome(nomeLiturgia);
  return info == null ? const [] : [info];
}

/// Tom impasto dos cards do topo: clara, azul e escura, sem cena.
enum _TomCardTopo {
  clara('assets/capas/impasto-clara-1.webp', false),
  azul('assets/capas/impasto-azul-1.webp', true),
  escura('assets/capas/impasto-escura-1.webp', true);

  const _TomCardTopo(this.asset, this.escuro);
  final String asset;
  final bool escuro;

  Color get corTitulo => escuro ? ShemaColors.creme : const Color(0xFF2A1D0E);
  Color get corTexto => escuro ? ShemaColors.creme : const Color(0xFF382A16);
  Color get corKicker =>
      escuro ? const Color(0xFFFFC21F) : const Color(0xFF8A5A00);
}

/// Superfície impasto dos cards do topo: textura inteira, sem
/// cena, cantos arredondados e nada cortado (altura pelo texto).
Widget _superficieTopo({
  required _TomCardTopo tom,
  required Widget child,
  VoidCallback? onTap,
  String? rotuloSemantico,
}) {
  final conteudo = Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      boxShadow: _sombraCardFeed,
      image: DecorationImage(image: AssetImage(tom.asset), fit: BoxFit.cover),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, child: child),
      ),
    ),
  );
  if (rotuloSemantico == null) return conteudo;
  return Semantics(
    button: onTap != null,
    label: rotuloSemantico,
    child: conteudo,
  );
}

/// Texto inteiro numa altura fixa: se não couber, a fonte
/// encolhe — nunca corta, nunca reticências (mesma regra da
/// arte do versículo). Mantém os cards do topo com altura
/// previsível, sem empurrar o feed.
Widget _textoQueEncolhe(
  String texto, {
  required TextStyle estilo,
  required double altura,
}) {
  return SizedBox(
    height: altura,
    child: LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: constraints.maxWidth,
          child: Text(texto, style: estilo),
        ),
      ),
    ),
  );
}

/// Card da Palavra do dia: prévia da arte impasto (só textura,
/// sem cena) com o versículo inteiro; tocar abre a arte de
/// compartilhar — em português a ArteVersiculosScreen existente,
/// em espanhol a mesma arte com texto e referência em espanhol.
class _CardPalavraDia extends StatefulWidget {
  const _CardPalavraDia({required this.tom, required this.data});
  final _TomCardTopo tom;
  final DateTime data;
  @override
  State<_CardPalavraDia> createState() => _CardPalavraDiaState();
}

class _CardPalavraDiaState extends State<_CardPalavraDia> {
  // Uma leitura só da Bíblia embutida (já adiantada na abertura
  // do app); sem refazer o futuro a cada reconstrução do feed.
  late final Future<Biblia> _biblia = Biblia.carregar();

  _TomCardTopo get tom => widget.tom;
  DateTime get data => widget.data;

  Future<void> _abrirArte(BuildContext context, PalavraDia palavra) async {
    if (emEspanhol) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _ArtePalavraDiaScreen(palavra: palavra, tom: tom),
        ),
      );
      return;
    }
    final biblia = await Biblia.carregar();
    if (!context.mounted) return;
    final versiculo = palavra.versiculoPt(biblia);
    if (versiculo == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArteVersiculosScreen(versiculos: [versiculo]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palavra = palavraDoDia(data);
    return FutureBuilder<Biblia>(
      future: _biblia,
      builder: (context, snapshot) {
        final biblia = snapshot.data;
        final texto = biblia == null
            ? (emEspanhol ? palavra.textoEs : '')
            : palavra.textoEm(biblia, espanhol: emEspanhol) ?? '';
        final referencia = biblia == null
            ? (emEspanhol ? palavra.referenciaEs : '')
            : palavra.referenciaEm(biblia, espanhol: emEspanhol) ?? '';
        return _superficieTopo(
          tom: tom,
          rotuloSemantico:
              '${textos.palavraDoDia} · $referencia · ${textos.arteCompartilhar}',
          onTap: () => unawaited(_abrirArte(context, palavra)),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.zero,
                      child: _textoQueEncolhe(
                        textos.palavraDoDia.toUpperCase(),
                        altura: 20,
                        estilo: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: tom.corKicker,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Versículo inteiro, sem corte nem reticências:
                    // versículo longo encolhe a fonte, não some.
                    _textoQueEncolhe(
                      texto.isEmpty ? '“…”' : '“$texto”',
                      altura: 80,
                      estilo: TextStyle(
                        fontFamily: 'ShemaSerif',
                        fontStyle: FontStyle.italic,
                        fontSize: 20,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                        color: tom.corTexto,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _textoQueEncolhe(
                            referencia,
                            altura: 24,
                            estilo: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: tom.corKicker,
                            ),
                          ),
                        ),
                        Icon(Icons.ios_share, size: 24, color: tom.corKicker),
                        const SizedBox(width: 6),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              textos.arteCompartilhar,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: tom.corTitulo,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Card de santo no topo: santo do dia ou santo seguido com um
/// momento do perfil dele (gira por dia). Seguir/Seguindo
/// persistente e Ver perfil abre a HistoriaSantoScreen.
class _CardSantoFeed extends StatelessWidget {
  const _CardSantoFeed({
    required this.santo,
    required this.tom,
    required this.ehDoDia,
  });
  final SantoInfo santo;
  final _TomCardTopo tom;
  final bool ehDoDia;

  String get _id => santo.nome;

  /// Momento/texto do card, sempre inteiro (nunca cortado):
  /// seguido mostra um momento do perfil, girando por dia;
  /// santo do dia mostra a frase ou um fato completo e curto.
  ({String texto, String quando}) get _momento {
    final completo = santoCompletoPorNome(santo.nome);
    if (!ehDoDia && completo != null) {
      final telas = [
        for (final destaque in completo.destaques) ...destaque.telas,
      ];
      final candidatos = telas.isNotEmpty
          ? [for (final tela in telas) (texto: tela.texto, quando: tela.quando)]
          : [
              for (final post in completo.posts)
                (texto: post.texto, quando: post.quando),
            ];
      if (candidatos.isNotEmpty) {
        final giro = indiceDiaPalavraDia(DateTime.now()) + santo.nome.hashCode;
        return candidatos[giro.abs() % candidatos.length];
      }
    }
    if (santo.frase.isNotEmpty) return (texto: santo.frase, quando: '');
    final fatos = [...santo.fatos]
      ..sort((a, b) => a.length.compareTo(b.length));
    return (texto: fatos.firstOrNull ?? '', quando: '');
  }

  @override
  Widget build(BuildContext context) {
    final completo = santoCompletoPorNome(santo.nome);
    final imagem = (completo?.imagem.isNotEmpty ?? false)
        ? completo!.imagem
        : santo.imagem;
    final momento = _momento;
    final kicker = ehDoDia
        ? textos.santoDoDia
        : '${textos.voceSegue}'
              '${momento.quando.isEmpty ? '' : ' · ${momento.quando}'}';
    return AnimatedBuilder(
      animation: SantosSeguidos.instancia,
      builder: (context, _) {
        final seguindo = SantosSeguidos.instancia.segue(_id);
        return _superficieTopo(
          tom: tom,
          rotuloSemantico: '$kicker · ${santo.nome}',
          onTap: () => _abrirPerfilSanto(context, santo.nome),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: ShemaColors.dourado,
                          width: 2.5,
                        ),
                        color: ShemaColors.superficieAlta,
                      ),
                      child: ClipOval(
                        child: imagem.isNotEmpty
                            ? _ImagemSanto(
                                imagem,
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                              )
                            : Icon(
                                Icons.auto_stories,
                                size: 28,
                                color: tom.corKicker,
                              ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _textoQueEncolhe(
                            kicker.toUpperCase(),
                            altura: 18,
                            estilo: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
                              color: tom.corKicker,
                            ),
                          ),
                          const SizedBox(height: 3),
                          _textoQueEncolhe(
                            santo.nome,
                            altura: 30,
                            estilo: estiloTitulo(24, cor: tom.corTitulo),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (momento.texto.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _textoQueEncolhe(
                    momento.texto,
                    altura: 64,
                    estilo: TextStyle(
                      fontSize: 16.5,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: tom.corTexto,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: seguindo ? textos.seguindo : textos.seguir,
                        icone: seguindo ? Icons.check : Icons.person_add_alt_1,
                        cor: ShemaColors.vinho,
                        altura: 46,
                        selecionado: seguindo,
                        onPressed: () =>
                            unawaited(_alternarSeguir(context, _id)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: textos.verPerfil,
                        icone: Icons.auto_stories,
                        cor: ShemaColors.azul,
                        altura: 48,
                        onPressed: () => _abrirPerfilSanto(context, santo.nome),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Arte da Palavra do dia em espanhol: a mesma arte impasto da
/// ArteVersiculosScreen (só textura, sem cena, texto inteiro),
/// com o versículo e a referência em espanhol e a interface em
/// espanhol — a tela existente é só em português.
class _ArtePalavraDiaScreen extends StatefulWidget {
  const _ArtePalavraDiaScreen({required this.palavra, required this.tom});
  final PalavraDia palavra;
  final _TomCardTopo tom;
  @override
  State<_ArtePalavraDiaScreen> createState() => _ArtePalavraDiaScreenState();
}

class _ArtePalavraDiaScreenState extends State<_ArtePalavraDiaScreen> {
  final _chaveArte = GlobalKey();
  FormatoArteVersiculo _formato = FormatoArteVersiculo.post;
  bool _ocupado = false;
  late _FundoArte _fundo = switch (widget.tom) {
    _TomCardTopo.clara => _FundoArte.clara,
    _TomCardTopo.azul => _FundoArte.azul,
    _TomCardTopo.escura => _FundoArte.escura,
  };

  Versiculo get _versiculo => Versiculo(
    widget.palavra.capitulo,
    widget.palavra.numero,
    widget.palavra.textoEs,
    livroCodigo: widget.palavra.codigo,
  );

  String get _citacao =>
      '${widget.palavra.textoEs} — ${widget.palavra.referenciaEs}';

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
          '${dir.path}/palabra_${DateTime.now().millisecondsSinceEpoch}.png',
        );
        await arquivo.writeAsBytes(png);
        ok = await partilharImagemArte(arquivo.path, _citacao);
      }
    } catch (_) {
      ok = false;
    }
    if (mounted) {
      setState(() => _ocupado = false);
      if (!ok) _avisar(context, 'No se pudo abrir para compartir.');
    }
  }

  Future<void> _salvar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final png = await _png();
    final ok =
        png != null &&
        await salvarImagemArte(png, 'palabra-${_formato.name}.png');
    if (mounted) {
      setState(() => _ocupado = false);
      _avisar(
        context,
        ok ? 'Arte guardada en la galería.' : 'No se pudo guardar el arte.',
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
          topo: Cabecalho(
            titulo: textos.arteCompartilhar,
            centro: _TituloTinta(
              textos.arteCompartilhar,
              tamanho: 24,
              largura: 230,
            ),
          ),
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
                        versiculos: [_versiculo],
                        referencia: widget.palavra.referenciaEs,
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
                        child: BotaoPrincipal(
                          texto: switch (formato) {
                            FormatoArteVersiculo.post => 'Post',
                            FormatoArteVersiculo.story => 'Story',
                            FormatoArteVersiculo.quadrado => 'Cuadrado',
                          },
                          icone: switch (formato) {
                            FormatoArteVersiculo.post => Icons.crop_portrait,
                            FormatoArteVersiculo.story => Icons.phone_iphone,
                            FormatoArteVersiculo.quadrado => Icons.crop_square,
                          },
                          cor: ShemaColors.azul,
                          altura: 52,
                          selecionado: formato == _formato,
                          onPressed: () => setState(() => _formato = formato),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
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
                  texto: textos.arteCompartilhar,
                  icone: Icons.ios_share,
                  altura: 58,
                  cor: ShemaColors.azulBarra,
                  onPressed: _ocupado ? null : () => unawaited(_partilhar()),
                ),
                const SizedBox(height: 10),
                BotaoPrincipal(
                  texto: 'Guardar en la galería',
                  icone: Icons.download,
                  altura: 54,
                  cor: ShemaColors.dourado,
                  onPressed: _ocupado ? null : () => unawaited(_salvar()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
