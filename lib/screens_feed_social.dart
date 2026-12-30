part of 'screens.dart';

// ---------------------------------------------------------------------------
// Feed social (Cainã, 2026-12-28): o feed é a página inicial e
// funciona como rede social de verdade. Duplo toque no post
// curte (coração anima; fora do post o duplo toque continua
// abrindo a tela vermelha secreta — ver ZonasSemToqueSecreto).
// O post em foco, centralizado e levantado, mostra um fitilho
// curto saindo POR BAIXO do post, como fitilho de livro:
// puxar o fitilho abre um MODAL com o restante das
// informações — curtir, comentar, compartilhar e Aprofundar
// (que leva à tela inteira do conteúdo). Sem check/bookmark
// sobre o post. Curtidas e comentários ficam no aparelho.
// ---------------------------------------------------------------------------

class InteracoesPost extends ChangeNotifier {
  InteracoesPost._();
  static final instancia = InteracoesPost._();
  static const _chave = 'vld_interacoes_post_v1';
  final Set<String> _curtidos = {};
  final Map<String, List<String>> _comentarios = {};
  bool _carregado = false;

  bool curtido(String id) => _curtidos.contains(id);
  List<String> comentarios(String id) =>
      List.unmodifiable(_comentarios[id] ?? const []);

  Future<void> carregar() async {
    if (_carregado) return;
    _carregado = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final bruto = prefs.getString(_chave);
      if (bruto == null) return;
      final dados = jsonDecode(bruto) as Map<String, dynamic>;
      _curtidos.addAll((dados['curtidos'] as List? ?? []).cast<String>());
      final comentarios = dados['comentarios'] as Map<String, dynamic>? ?? {};
      comentarios.forEach((id, lista) {
        _comentarios[id] = (lista as List).cast<String>();
      });
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _gravar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _chave,
        jsonEncode({
          'curtidos': _curtidos.toList(),
          'comentarios': _comentarios,
        }),
      );
    } catch (_) {}
  }

  void alternarCurtida(String id) {
    _curtidos.contains(id) ? _curtidos.remove(id) : _curtidos.add(id);
    notifyListeners();
    unawaited(_gravar());
  }

  void curtir(String id) {
    if (_curtidos.add(id)) {
      notifyListeners();
      unawaited(_gravar());
    }
  }

  void comentar(String id, String texto) {
    final limpo = texto.trim();
    if (limpo.isEmpty) return;
    (_comentarios[id] ??= []).add(limpo);
    notifyListeners();
    unawaited(_gravar());
  }
}

/// Post do feed com fitilho e interações. [focado] vem do
/// feed vivo: centralizado, o post levanta e o fitilho sai.
class _PostSocial extends StatefulWidget {
  const _PostSocial({
    required this.publicacao,
    required this.focado,
    required this.child,
    this.aoPuxarFitilho,
  });
  final PublicacaoInstagram publicacao;
  final bool focado;
  final Widget child;
  final ValueChanged<bool>? aoPuxarFitilho;
  @override
  State<_PostSocial> createState() => _PostSocialState();
}

class _PostSocialState extends State<_PostSocial> {
  final _chaveZona = GlobalKey();
  bool _modalAberto = false;
  bool _coracao = false;
  double _puxada = 0;

  /// O fitilho comprido vive em overlay POR CIMA do próximo
  /// card: sem isso a ponta e a cruz ficavam escondidas atrás
  /// da publicação seguinte. O LayerLink faz a ponta seguir
  /// o post na rolagem e na troca lateral de página.
  OverlayEntry? _fitilhoOverlay;
  final _eloFitilho = LayerLink();
  final _puxadaVisivel = ValueNotifier<double>(0);

  void _sincronizarFitilhoOverlay() {
    if (!mounted) return;
    if (!widget.focado || _modalAberto) {
      _esconderFitilhoOverlay();
      return;
    }
    if (_fitilhoOverlay != null) return;
    _fitilhoOverlay = OverlayEntry(
      builder: (_) => ValueListenableBuilder<double>(
        valueListenable: _puxadaVisivel,
        builder: (_, puxada, _) => CompositedTransformFollower(
          link: _eloFitilho,
          showWhenUnlinked: false,
          // Âncora de 124px atrás do card; a ponta visível tem
          // 46px em repouso e cresce para baixo ao puxar.
          offset: const Offset(0, 78),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 36,
              height: 46 + puxada,
              child: Listener(
                key: const ValueKey('fitilho-post'),
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) {
                  _puxada = 0;
                  _puxadaVisivel.value = 0;
                  widget.aoPuxarFitilho?.call(true);
                },
                onPointerMove: (e) {
                  _puxada = (_puxada + e.delta.dy).clamp(0.0, 110.0);
                  _puxadaVisivel.value = _puxada;
                },
                onPointerUp: (_) {
                  final abrir = _puxada >= 42;
                  _puxada = 0;
                  _puxadaVisivel.value = 0;
                  widget.aoPuxarFitilho?.call(false);
                  if (abrir) unawaited(_abrirModalFitilho());
                },
                onPointerCancel: (_) {
                  _puxada = 0;
                  _puxadaVisivel.value = 0;
                  widget.aoPuxarFitilho?.call(false);
                },
                child: _FitilhoTecido(size: Size(36, 46 + puxada)),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_fitilhoOverlay!);
  }

  void _esconderFitilhoOverlay() {
    _fitilhoOverlay?.remove();
    _fitilhoOverlay = null;
    _puxadaVisivel.value = 0;
  }

  @override
  void didUpdateWidget(_PostSocial old) {
    super.didUpdateWidget(old);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _sincronizarFitilhoOverlay(),
    );
  }

  @override
  void initState() {
    super.initState();
    ZonasSemToqueSecreto.registrar(_chaveZona);
    unawaited(InteracoesPost.instancia.carregar());
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _sincronizarFitilhoOverlay(),
    );
  }

  @override
  void dispose() {
    _esconderFitilhoOverlay();
    _puxadaVisivel.dispose();
    ZonasSemToqueSecreto.remover(_chaveZona);
    super.dispose();
  }

  void _curtirComCoracao() {
    InteracoesPost.instancia.curtir(widget.publicacao.id);
    ShemaSom.instancia.vibrarLeve();
    setState(() => _coracao = true);
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _coracao = false);
    });
  }

  Future<void> _compartilhar() async {
    final link = widget.publicacao.linkInstagram;
    final texto = link ?? widget.publicacao.tituloAtual;
    await Clipboard.setData(ClipboardData(text: texto));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          emEspanhol
              ? 'Enlace copiado para compartir'
              : 'Link copiado para compartilhar',
        ),
      ),
    );
  }

  Widget _acao(
    IconData icone,
    String rotulo,
    VoidCallback aoTocar, {
    bool ativo = false,
  }) {
    return Expanded(
      child: Semantics(
        button: true,
        label: rotulo,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: aoTocar,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icone,
                size: 28,
                color: ativo ? const Color(0xFFC2183C) : ShemaColors.tinta,
              ),
              const SizedBox(height: 2),
              Text(
                rotulo,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: ShemaColors.tinta,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _abrirModalFitilho() async {
    if (_modalAberto) return;
    _modalAberto = true;
    _esconderFitilhoOverlay();
    final p = widget.publicacao;
    final controlador = TextEditingController();
    var aprofundar = false;
    var modo = 'legenda'; // legenda | comentarios | compartilhar
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Fechar',
      barrierColor: const Color(0x99000000),
      transitionDuration: const Duration(milliseconds: 420),
      transitionBuilder: (context, anim, _, child) {
        final curva = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, .08),
            end: Offset.zero,
          ).animate(curva),
          child: ScaleTransition(
            scale: Tween(begin: .94, end: 1.0).animate(curva),
            child: FadeTransition(opacity: anim, child: child),
          ),
        );
      },
      pageBuilder: (contextModal, _, _) => StatefulBuilder(
        builder: (contextModal, setModal) {
          final tamanhoTela = MediaQuery.sizeOf(contextModal);
          final altura = tamanhoTela.height;
          // Modal do post menor PROPORCIONALMENTE (largura e
          // altura juntas, formato normal 4:5 ou 9:16 do reel),
          // centralizado e mais estreito que o modal de baixo.
          // Nunca só baixar a altura recortando/reduzindo a
          // imagem dentro de uma caixa larga.
          final proporcaoPost = p.ehReel ? 9 / 16 : 4 / 5;
          var alturaPost = altura * .38;
          var larguraPost = alturaPost * proporcaoPost;
          final larguraMaximaPost = (tamanhoTela.width - 16) * .72;
          if (larguraPost > larguraMaximaPost) {
            larguraPost = larguraMaximaPost;
            alturaPost = larguraPost / proporcaoPost;
          }
          Widget caixa({required Widget child, Key? key}) => Container(
            key: key,
            decoration: BoxDecoration(
              image: const DecorationImage(
                image: AssetImage('assets/capas/impasto-clara-1.webp'),
                fit: BoxFit.cover,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: ShemaColors.douradoClaro, width: 1.4),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          );
          // Material transparente: sem ele o TextField dos
          // comentários quebra (showGeneralDialog não põe).
          return Material(
            type: MaterialType.transparency,
            // Bordas iguais em tudo: laterais, topo, entre os
            // dois modais e embaixo do celular (sem SafeArea
            // empurrando o modal de baixo para cima).
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  // Modal de cima: o próprio post desgrudando/subindo,
                  // menor inteiro e proporcional, imagem preenchendo
                  // o modal com cantos arredondados, sem recorte.
                  Align(
                    child: SizedBox(
                      width: larguraPost,
                      height: alturaPost,
                      child: caixa(
                        key: const ValueKey('modal-post-topo'),
                        child: p.ehReel
                            ? Image.asset(p.capa, fit: BoxFit.cover)
                            : PageView.builder(
                                itemCount: p.cards.length,
                                itemBuilder: (_, i) =>
                                    Image.asset(p.cards[i], fit: BoxFit.cover),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: caixa(
                      key: const ValueKey('modal-fitilho'),
                      child: AnimatedBuilder(
                        animation: InteracoesPost.instancia,
                        builder: (context, _) {
                          final curtido = InteracoesPost.instancia.curtido(
                            p.id,
                          );
                          final comentarios = InteracoesPost.instancia
                              .comentarios(p.id);
                          Widget cabecalho(
                            String titulo, {
                            bool voltar = false,
                          }) => Row(
                            children: [
                              if (voltar)
                                IconButton(
                                  onPressed: () =>
                                      setModal(() => modo = 'legenda'),
                                  icon: const Icon(Icons.arrow_back),
                                ),
                              Expanded(
                                child: Text(
                                  titulo,
                                  textAlign: TextAlign.center,
                                  style: estiloTitulo(
                                    20,
                                    cor: ShemaColors.tinta,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    Navigator.of(contextModal).pop(),
                                icon: const Icon(Icons.close),
                              ),
                            ],
                          );
                          if (modo == 'comentarios') {
                            return Padding(
                              padding: EdgeInsets.fromLTRB(
                                16,
                                6,
                                16,
                                12 +
                                    MediaQuery.viewInsetsOf(contextModal)
                                        .bottom,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  cabecalho(
                                    emEspanhol ? 'Comentarios' : 'Comentários',
                                    voltar: true,
                                  ),
                                  Expanded(
                                    child: ListView(
                                      children: [
                                        if (comentarios.isEmpty)
                                          Text(
                                            emEspanhol
                                                ? 'Sé el primero en comentar.'
                                                : 'Seja o primeiro a comentar.',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              color: ShemaColors.tinta,
                                            ),
                                          ),
                                        for (final c in comentarios)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 10,
                                            ),
                                            child: Text(
                                              c,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                height: 1.35,
                                                color: ShemaColors.tinta,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 56,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: controlador,
                                            decoration: InputDecoration(
                                              hintText: emEspanhol
                                                  ? 'Escribe tu comentario'
                                                  : 'Escreva seu comentário',
                                              filled: true,
                                              fillColor: const Color(
                                                0xCCFFF6E3,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            InteracoesPost.instancia.comentar(
                                              p.id,
                                              controlador.text,
                                            );
                                            controlador.clear();
                                          },
                                          icon: const Icon(Icons.send),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          if (modo == 'compartilhar') {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  cabecalho(
                                    emEspanhol ? 'Compartir' : 'Compartilhar',
                                    voltar: true,
                                  ),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(18),
                                      child: Image.asset(
                                        p.capa,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    p.tituloAtual,
                                    textAlign: TextAlign.center,
                                    style: estiloTitulo(
                                      18,
                                      cor: ShemaColors.tinta,
                                    ),
                                  ),
                                  Text(
                                    p.linkInstagram ?? '@dabar.catolico',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: ShemaColors.tinta,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  BotaoPrincipal(
                                    texto: emEspanhol
                                        ? 'Copiar enlace'
                                        : 'Copiar link',
                                    icone: Icons.share_outlined,
                                    cor: ShemaColors.vinho,
                                    altura: 50,
                                    onPressed: () => unawaited(_compartilhar()),
                                  ),
                                ],
                              ),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                cabecalho(p.tituloAtual),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          p.citacaoAtual,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontStyle: FontStyle.italic,
                                            color: ShemaColors.tinta,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          p.legendaAtual,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            height: 1.4,
                                            color: ShemaColors.tinta,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _acao(
                                      curtido
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      emEspanhol ? 'Me gusta' : 'Curtir',
                                      () => InteracoesPost.instancia
                                          .alternarCurtida(p.id),
                                      ativo: curtido,
                                    ),
                                    _acao(
                                      Icons.mode_comment_outlined,
                                      emEspanhol ? 'Comentar' : 'Comentar',
                                      () =>
                                          setModal(() => modo = 'comentarios'),
                                    ),
                                    _acao(
                                      Icons.share_outlined,
                                      emEspanhol ? 'Compartir' : 'Compartilhar',
                                      () =>
                                          setModal(() => modo = 'compartilhar'),
                                    ),
                                    _acao(
                                      Icons.menu_book_outlined,
                                      emEspanhol ? 'Profundizar' : 'Aprofundar',
                                      () {
                                        aprofundar = true;
                                        Navigator.of(contextModal).pop();
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    _modalAberto = false;
    controlador.dispose();
    _sincronizarFitilhoOverlay();
    if (aprofundar && mounted) _abrirPublicacao(context, p);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.deferToChild,
          onDoubleTap: _curtirComCoracao,
          child: Stack(
            key: _chaveZona,
            clipBehavior: Clip.none,
            children: [
              // Fitilho comprido POR BAIXO do post, saindo como
              // fitilho de livro: fica atrás do card e a ponta
              // (46px, pegável de verdade) aparece embaixo,
              // sobre o começo da publicação seguinte.
              // Puxar sem rolar a tela; o modal só abre ao
              // SOLTAR puxado — voltar à posição não abre.
              Positioned(
                bottom: -22,
                right: 34,
                child: IgnorePointer(
                  child: CompositedTransformTarget(
                    link: _eloFitilho,
                    child: const SizedBox(width: 36, height: 124),
                  ),
                ),
              ),
              Padding(
                // Ponta do fitilho visível/pegável abaixo do
                // card; o espaçamento entre publicações fica o
                // de antes (24 no total, ver _CardConteudo).
                padding: const EdgeInsets.only(bottom: 24),
                child: widget.child,
              ),
              if (_coracao)
                const Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Icon(
                        Icons.favorite,
                        size: 110,
                        color: Color(0xE6C2183C),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox.shrink(),
      ],
    );
  }
}

/// Fitilho de tecido gerado (Cainã, 2026-12-28): imagem
/// realista de pano vermelho com costura dourada e uma cruz
/// dourada bem pequenininha perto da ponta, inteira dentro
/// da imagem e acima do recorte em V. O alinhamento pela
/// base mantém a cruz na ponta em repouso e ao puxar.
class _FitilhoTecido extends StatelessWidget {
  const _FitilhoTecido({required this.size});
  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.width,
      height: size.height,
      child: PhysicalShape(
        clipper: const _RecorteFitilho(),
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: Colors.transparent,
        shadowColor: const Color(0x80000000),
        child: Image.asset(
          'assets/capas/fitilho-tecido.webp',
          width: size.width,
          height: size.height,
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
        ),
      ),
    );
  }
}

class _RecorteFitilho extends CustomClipper<Path> {
  const _RecorteFitilho();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(2, 0)
    ..lineTo(size.width - 2, 0)
    ..lineTo(size.width - 2, size.height)
    ..lineTo(size.width / 2, size.height - 13)
    ..lineTo(2, size.height)
    ..close();

  @override
  bool shouldReclip(_RecorteFitilho old) => false;
}

/// Contador do carrossel (Cainã, 2026-12-28): menor e
/// discreto, aparece ao trocar de card (frente ou trás),
/// fica ~3 segundos e some. Não fica fixo.
class _ContadorCarrossel extends StatefulWidget {
  const _ContadorCarrossel({required this.indice, required this.total});
  final int indice;
  final int total;
  @override
  State<_ContadorCarrossel> createState() => _ContadorCarrosselState();
}

class _ContadorCarrosselState extends State<_ContadorCarrossel> {
  bool _visivel = false;
  Timer? _timer;

  @override
  void didUpdateWidget(_ContadorCarrossel old) {
    super.didUpdateWidget(old);
    if (old.indice != widget.indice) {
      setState(() => _visivel = true);
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _visivel = false);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: _visivel ? 1 : 0,
        duration: const Duration(milliseconds: 350),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0x80000000),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '${widget.indice + 1}/${widget.total}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Cantos do carrossel (Cainã, 2026-12-28): as imagens são
/// ponta quadrada e grudadas, formando uma imagem única.
/// Só os cantos EXTERNOS da imagem completa são
/// arredondados, recortados na própria imagem: esquerdos da
/// primeira, direitos da última. Imagem única: os 4 cantos.
BorderRadius cantosImagemCarrossel(int indice, int total) {
  const r = Radius.circular(24);
  return BorderRadius.only(
    topLeft: indice == 0 ? r : Radius.zero,
    bottomLeft: indice == 0 ? r : Radius.zero,
    topRight: indice == total - 1 ? r : Radius.zero,
    bottomRight: indice == total - 1 ? r : Radius.zero,
  );
}
