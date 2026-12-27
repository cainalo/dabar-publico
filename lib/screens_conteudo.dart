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
                padding:
                    EdgeInsets.fromLTRB(18, folgaTopo, 18, folgaBarraInferior),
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
    final corIntro =
        clara ? const Color(0xFF4A3820) : ShemaColors.areia;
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
                            style: estiloTitulo(27, cor: corTitulo)
                                .copyWith(height: 1.12),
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

/// Artigo aprofundado: capa inteira no topo e o texto completo
/// corrido, sem card, como as outras leituras do app.
class ArtigoConteudoScreen extends StatelessWidget {
  const ArtigoConteudoScreen({super.key, required this.artigo});
  final ArtigoPerfil artigo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        seguroTopo: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ListView(
              padding: const EdgeInsets.only(bottom: 48),
              children: [
                AspectRatio(
                  aspectRatio: 4 / 5,
                  child: Image.asset(artigo.capaEfetiva, fit: BoxFit.cover),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        artigo.kicker.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                          color: ShemaColors.dourado,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(artigo.titulo, style: estiloTitulo(30)),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: const Color(0x99121216),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: ShemaColors.dourado.withValues(alpha: .6),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '“${artigo.citacao}”',
                              style: const TextStyle(
                                fontFamily: 'ShemaSerif',
                                fontStyle: FontStyle.italic,
                                fontSize: 18,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              artigo.referencia,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: ShemaColors.douradoClaro,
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
                          style: const TextStyle(fontSize: 17.5, height: 1.55),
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
      ),
    );
  }
}
