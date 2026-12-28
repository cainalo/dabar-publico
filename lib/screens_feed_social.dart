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
  });
  final PublicacaoInstagram publicacao;
  final bool focado;
  final Widget child;
  @override
  State<_PostSocial> createState() => _PostSocialState();
}

class _PostSocialState extends State<_PostSocial> {
  final _chaveZona = GlobalKey();
  bool _modalAberto = false;
  bool _coracao = false;
  double _puxada = 0;

  @override
  void initState() {
    super.initState();
    ZonasSemToqueSecreto.registrar(_chaveZona);
    unawaited(InteracoesPost.instancia.carregar());
  }

  @override
  void dispose() {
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
    final p = widget.publicacao;
    final controlador = TextEditingController();
    var aprofundar = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (contextModal) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(contextModal).bottom,
        ),
        child: Container(
          key: const ValueKey('modal-fitilho'),
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          decoration: BoxDecoration(
            image: const DecorationImage(
              image: AssetImage('assets/capas/impasto-clara-1.webp'),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: ShemaColors.douradoClaro, width: 1.4),
          ),
          child: AnimatedBuilder(
            animation: InteracoesPost.instancia,
            builder: (context, _) {
              final curtido = InteracoesPost.instancia.curtido(p.id);
              final comentarios = InteracoesPost.instancia.comentarios(p.id);
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 52,
                        height: 6,
                        decoration: BoxDecoration(
                          color: ShemaColors.dourado,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      p.tituloAtual,
                      textAlign: TextAlign.center,
                      style: estiloTitulo(22, cor: ShemaColors.tinta),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.citacaoAtual,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.35,
                        fontStyle: FontStyle.italic,
                        color: ShemaColors.tinta,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _acao(
                          curtido ? Icons.favorite : Icons.favorite_border,
                          emEspanhol ? 'Me gusta' : 'Curtir',
                          () => InteracoesPost.instancia.alternarCurtida(p.id),
                          ativo: curtido,
                        ),
                        _acao(
                          Icons.share_outlined,
                          emEspanhol ? 'Compartir' : 'Compartilhar',
                          () => unawaited(_compartilhar()),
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
                    const SizedBox(height: 16),
                    Text(
                      emEspanhol ? 'Comentarios' : 'Comentários',
                      style: estiloTitulo(19, cor: ShemaColors.tinta),
                    ),
                    for (final comentario in comentarios) ...[
                      const SizedBox(height: 8),
                      Text(
                        comentario,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.35,
                          color: ShemaColors.tinta,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: controlador,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: emEspanhol
                            ? 'Escribe tu comentario'
                            : 'Escreva seu comentário',
                        filled: true,
                        fillColor: const Color(0xCCFFF6E3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    BotaoPrincipal(
                      texto: emEspanhol ? 'Comentar' : 'Comentar',
                      icone: Icons.send,
                      cor: ShemaColors.vinho,
                      altura: 52,
                      onPressed: () {
                        InteracoesPost.instancia.comentar(
                          p.id,
                          controlador.text,
                        );
                        controlador.clear();
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    _modalAberto = false;
    controlador.dispose();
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
              // Fitilho curto POR BAIXO do post, saindo como
              // fitilho de livro: fica atrás do card e só a
              // pontinha aparece embaixo. Puxar abre o modal.
              Positioned(
                bottom: 0,
                right: 34,
                child: AnimatedOpacity(
                  opacity: widget.focado ? 1 : 0,
                  duration: const Duration(milliseconds: 260),
                  child: AnimatedSlide(
                    offset: widget.focado ? Offset.zero : const Offset(0, -.55),
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeOutBack,
                    child: Listener(
                      key: const ValueKey('fitilho-post'),
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (_) => _puxada = 0,
                      onPointerMove: (e) {
                        _puxada += e.delta.dy;
                        if (_puxada > 26) {
                          _puxada = 0;
                          unawaited(_abrirModalFitilho());
                        }
                      },
                      onPointerUp: (_) {
                        if (_puxada.abs() < 6) {
                          unawaited(_abrirModalFitilho());
                        }
                        _puxada = 0;
                      },
                      child: const CustomPaint(
                        size: Size(32, 64),
                        painter: _FitilhoPainter(),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 36),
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
        // Respiro para a pontinha do fitilho não ficar sob
        // o próximo card.
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 0,
        ),
      ],
    );
  }
}

class _FitilhoPainter extends CustomPainter {
  const _FitilhoPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final caminho = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height - 10)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawShadow(caminho, const Color(0x66000000), 6, false);
    canvas.drawPath(caminho, Paint()..color = const Color(0xFFC2183C));
    canvas.drawPath(
      caminho,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFFB81F),
    );
    final cruz = Paint()
      ..color = const Color(0xFFFFF3DC)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width / 2, 36),
      Offset(size.width / 2, 54),
      cruz,
    );
    canvas.drawLine(
      Offset(size.width / 2 - 7, 43),
      Offset(size.width / 2 + 7, 43),
      cruz,
    );
  }

  @override
  bool shouldRepaint(_FitilhoPainter old) => false;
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
