part of 'screens.dart';

// ---------------------------------------------------------------------------
// Conteúdo: as publicações do @dabar.catolico em feed de cards
// bonitos (capa própria gerada, título e citação) e, ao tocar, o
// mesmo conteúdo em versão aprofundada, texto inteiro corrido.
// Tags são só informação interna: nunca aparecem nos cards.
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

  /// Filtro do Conteúdo em menu flutuante (Cainã, 2026-12-26),
  /// mesmo círculo grande de vidro do menu da Bíblia: tocou,
  /// sobem as seções em pílulas coloridas; tocou numa, filtra
  /// e fecha. Sem faixa de chips no topo.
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
        texto: secao ?? 'Tudo',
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
      right: 18,
      bottom: 116,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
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
                  width: 230,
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
            label: _filtroAberto
                ? 'Fechar filtro do Conteúdo'
                : 'Filtrar Conteúdo',
            child: Vidro(
              cor: ShemaColors.superficieLimpa,
              raio: BorderRadius.circular(999),
              elevacao: 1.1,
              desfoque: 10,
              bordaCor: ShemaColors.dourado.withValues(alpha: .55),
              onTap: () => setState(() => _filtroAberto = !_filtroAberto),
              child: SizedBox(
                width: 72,
                height: 72,
                child: Icon(
                  _filtroAberto ? Icons.close : Icons.filter_list,
                  size: 34,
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
    final secoes = <String>{for (final a in acervoPerfil) a.secao}.toList();
    final artigos = [
      for (final a in acervoPerfil)
        if (_secao == null || a.secao == _secao) a,
    ];
    return Scaffold(
      body: FundoShema(
        seguroTopo: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RolagemFlutuante(
              respiroTopo: 2,
              folgaTopoInicial: 112,
              topo: const Cabecalho(titulo: 'Conteúdo', voltar: false),
              builder: (context, folgaTopo, folgaBase) => ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  18,
                  folgaTopo,
                  18,
                  folgaBarraInferior,
                ),
                itemCount: artigos.length,
                itemBuilder: (context, i) => _CardConteudo(artigo: artigos[i]),
              ),
            ),
            _filtroFlutuante(secoes),
          ],
        ),
      ),
    );
  }
}

/// Card do Conteúdo (Cainã, 2026-12-26): o card é o post —
/// arte impasto gerada no formato correto 4:5, inteira, SEM
/// bordas, com título e pequena introdução por cima embaixo.
/// Capa clara leva véu marfim e texto escuro; capa escura,
/// véu preto e texto claro — o xadrez dos posts. O conteúdo
/// aprofundado só aparece ao tocar.
class _CardConteudo extends StatelessWidget {
  const _CardConteudo({required this.artigo});
  final ArtigoPerfil artigo;

  @override
  Widget build(BuildContext context) {
    final clara = artigo.clara;
    final corTitulo = clara ? const Color(0xFF2A1D0E) : ShemaColors.marfim;
    final corIntro = clara ? const Color(0xFF4A3820) : ShemaColors.areia;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ArtigoConteudoScreen(artigo: artigo),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x73000000),
                  offset: Offset(0, 10),
                  blurRadius: 22,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: AspectRatio(
                aspectRatio: 4 / 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(artigo.capaEfetiva, fit: BoxFit.cover),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.48, 0.74, 1],
                          colors: clara
                              ? const [
                                  Color(0x00FFF6E3),
                                  Color(0x99FFF6E3),
                                  Color(0xF2FFF6E3),
                                ]
                              : const [
                                  Color(0x00000000),
                                  Color(0x8C000000),
                                  Color(0xEB000000),
                                ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 22,
                      right: 22,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            artigo.titulo,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: estiloTitulo(
                              27,
                              cor: corTitulo,
                            ).copyWith(height: 1.12),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            artigo.introducao,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'ShemaSerif',
                              fontSize: 16,
                              height: 1.35,
                              color: corIntro,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Artigo aprofundado (Cainã, 2026-12-26): a imagem do
/// conteúdo expandida é o fundo da tela inteira, como
/// continuação da própria imagem — nada de vitral por trás
/// nem de bloco de capa sobre outro fundo. O fundo fica fixo
/// e o texto rola por cima da textura desfocada dela, sobre véu na cor da capa (marfim
/// nas claras, preto nas escuras) que cresce para baixo para
/// a leitura continuar legível sem esconder a arte no topo.
class ArtigoConteudoScreen extends StatelessWidget {
  const ArtigoConteudoScreen({super.key, required this.artigo});
  final ArtigoPerfil artigo;

  @override
  Widget build(BuildContext context) {
    final clara = artigo.clara;
    final corTitulo = clara ? const Color(0xFF2A1D0E) : ShemaColors.marfim;
    final corTexto = clara ? const Color(0xFF382A16) : ShemaColors.marfim;
    final corKicker = clara
        ? const Color(0xFF8A5A00)
        : ShemaColors.douradoClaro;
    final alturaTela = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Expansão da pintura pela tela inteira (Cainã,
          // 2026-12-26): NÃO é cor lisa nem véu apagando a
          // arte. As cores da própria capa, suavizadas, tingem
          // uma textura impasto de pincelada grossa que cobre a
          // tela toda — bege nas claras, azul nas azuis — como
          // se a página inteira fosse a tela da pintura. A
          // pintura em si fica em destaque no topo e o texto
          // rola por cima da textura.
          if (clara) ...[
            // Clara: a textura bege é a base, com a pincelada
            // grossa bem marcada; as cores da capa só tingem
            // por cima em luz suave, sem lavar a textura.
            Image.asset(
              artigo.texturaImpasto,
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
            Opacity(
              opacity: .5,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Image.asset(
                  artigo.capaEfetiva,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  color: const Color(0xFFFFE9C4),
                  colorBlendMode: BlendMode.softLight,
                ),
              ),
            ),
          ] else ...[
            Transform.scale(
              scale: 1.18,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Image.asset(
                  artigo.capaEfetiva,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
            Opacity(
              opacity: .92,
              child: Image.asset(
                artigo.texturaImpasto,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                color: const Color(0xFFBFD2FF),
                colorBlendMode: BlendMode.overlay,
              ),
            ),
          ],
          // Véu mínimo, só para assentar a leitura: a pincelada
          // grossa continua bem visível em volta do texto.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.48, 1],
                colors: clara
                    ? const [
                        Color(0x14FFF6E3),
                        Color(0x24FFF6E3),
                        Color(0x38FFF6E3),
                      ]
                    : const [
                        Color(0x1A000000),
                        Color(0x38000000),
                        Color(0x4D000000),
                      ],
              ),
            ),
          ),
          ListView(
            padding: const EdgeInsets.only(bottom: 56),
            children: [
              // Imagem em destaque no topo, nítida, fundindo
              // na textura expandida dela mesma (fade na base,
              // sem emenda nem corte). Rola junto: o texto
              // nunca passa sobre os rostos do destaque.
              ShaderMask(
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.62, 1],
                  colors: [Colors.white, Colors.transparent],
                ).createShader(rect),
                blendMode: BlendMode.dstIn,
                child: SizedBox(
                  height: alturaTela * 0.54,
                  width: double.infinity,
                  child: Image.asset(
                    artigo.capaEfetiva,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artigo.kicker.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                        color: corKicker,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      artigo.titulo,
                      style: estiloTitulo(32, cor: corTitulo),
                    ),
                    if (artigo.linkInstagram != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        button: true,
                        label: 'Ver este post no Instagram',
                        child: Material(
                          color: clara
                              ? const Color(0xE62A1D0E)
                              : ShemaColors.dourado,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => launchUrl(
                              Uri.parse(artigo.linkInstagram!),
                              mode: LaunchMode.externalApplication,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.open_in_new,
                                    size: 20,
                                    color: clara
                                        ? ShemaColors.marfim
                                        : const Color(0xFF2A1D0E),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Ver este post no Instagram',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: clara
                                          ? ShemaColors.marfim
                                          : const Color(0xFF2A1D0E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '“${artigo.citacao}”',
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
                            artigo.referencia,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: corKicker,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final p in artigo.paragrafos) ...[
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
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 14,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _voltarVidro(context, ShemaColors.douradoClaro),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
