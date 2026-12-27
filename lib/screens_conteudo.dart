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
    // Card escuro: texto creme de verdade (marfim/areia são
    // escuros no tema impasto claro e sumiam no véu preto).
    final corTitulo = clara ? const Color(0xFF2A1D0E) : ShemaColors.creme;
    final corIntro = clara ? const Color(0xFF4A3820) : const Color(0xFFFFE9C4);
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

/// Artigo aprofundado (Cainã, 2026-12-26/27): uma tela
/// comprida só — o desenho no topo e, abaixo dele, a
/// textura impasto como continuação infinita da própria
/// pintura, com o texto flutuando por cima. Imagem, fundo
/// e texto rolam JUNTOS: o fundo NÃO é fixo na tela, é o
/// fundo do próprio conteúdo rolável. Nada de vitral.
class ArtigoConteudoScreen extends StatelessWidget {
  const ArtigoConteudoScreen({super.key, required this.artigo});
  final ArtigoPerfil artigo;

  @override
  Widget build(BuildContext context) {
    final clara = artigo.clara;
    // Artigo escuro: título/texto creme e kicker dourado
    // claro sobre a textura escura — contraste de verdade.
    final corTitulo = clara ? const Color(0xFF2A1D0E) : ShemaColors.creme;
    final corTexto = clara ? const Color(0xFF382A16) : ShemaColors.creme;
    final corKicker = clara ? const Color(0xFF8A5A00) : const Color(0xFFFFC21F);
    final alturaTela = MediaQuery.sizeOf(context).height;
    final alturaDesenho = alturaTela * 0.54;
    return Scaffold(
      // Cor da tela da pintura: nem no repique da rolagem
      // aparece vitral por trás do conteúdo.
      backgroundColor: clara
          ? const Color(0xFFF1E2C4)
          : const Color(0xFF0D1526),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Mesma textura atrás da rolagem (Cainã,
          // 2026-12-27): no overscroll do topo/fim, o que
          // aparece é a pincelada clara ou escura do próprio
          // conteúdo esticando junto — nunca branco nem cor
          // lisa por trás.
          Positioned.fill(
            child: Image.asset(artigo.texturaImpasto, fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: ColoredBox(
              color: clara ? const Color(0x24FFF6E3) : const Color(0x38000000),
            ),
          ),
          SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: alturaTela),
              child: Stack(
                children: [
                  // A tela comprida inteira, atrás de tudo e
                  // rolando junto: textura impasto infinita
                  // (ladrilhos espelhados, sem emenda) com o
                  // desenho fundindo nela no topo.
                  Positioned.fill(
                    child: _TelaCompridaImpasto(
                      capa: artigo.capaEfetiva,
                      textura: artigo.texturaImpasto,
                      clara: clara,
                      alturaDesenho: alturaDesenho,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: alturaDesenho),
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
                              // Botão claro (amarelo de tinta) nos dois
                              // artigos, claro e escuro, com texto escuro
                              // legível (Cainã, 2026-12-27).
                              BotaoPrincipal(
                                texto: 'Ver este post no Instagram',
                                icone: Icons.open_in_new,
                                cor: ShemaColors.dourado,
                                altura: 54,
                                onPressed: () => launchUrl(
                                  Uri.parse(artigo.linkInstagram!),
                                  mode: LaunchMode.externalApplication,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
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
                      const SizedBox(height: 56),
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
  }
}

/// Fundo do conteúdo aberto: uma imagem bem comprida —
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
    this.inicioFusao = 0.62,
    this.escalaDesenho = 1,
  });
  final String capa;
  final String textura;
  final bool clara;
  final double alturaDesenho;

  /// Imagem de reserva se a capa ainda não existe no
  /// aparelho (capítulos aguardando a pintura própria).
  final String? capaReserva;

  /// Onde o desenho começa a fundir na textura (0–1 da
  /// altura do desenho). Capítulo usa fusão mais tardia:
  /// cena maior, sem faixa vazia até o título.
  final double inicioFusao;

  /// Amplia a cena dentro do desenho (capítulo: a cena
  /// preenche até perto do título, sem faixa vazia).
  final double escalaDesenho;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final largura = constraints.maxWidth;
        final altura = constraints.maxHeight;
        // Texturas são 760x950 (4:5): ladrilho na largura
        // cheia, altura proporcional.
        final alturaLadrilho = largura * 950 / 760;
        final ladrilhos = (altura / alturaLadrilho).ceil() + 1;
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              for (var i = 0; i < ladrilhos; i++)
                Positioned(
                  top: i * alturaLadrilho,
                  left: 0,
                  width: largura,
                  height: alturaLadrilho,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.diagonal3Values(1, i.isOdd ? -1 : 1, 1),
                    child: Image.asset(
                      textura,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),
                ),
              // Véu leve e uniforme sobre a textura (não é
              // fundo de cor lisa): só assenta a leitura,
              // a pincelada grossa continua bem visível.
              ColoredBox(
                color: clara
                    ? const Color(0x24FFF6E3)
                    : const Color(0x38000000),
              ),
              // O desenho, nítido no topo, fundindo na
              // textura na base — continuação da mesma tela,
              // sem emenda nem corte.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: alturaDesenho,
                child: ShaderMask(
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [inicioFusao, 1],
                    colors: [Colors.white, Colors.transparent],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: Transform.scale(
                    scale: escalaDesenho,
                    alignment: Alignment.topCenter,
                    child: Image.asset(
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
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
