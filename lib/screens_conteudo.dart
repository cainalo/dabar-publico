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
        child: RolagemFlutuante(
          respiroTopo: 2,
          folgaTopoInicial: 168,
          topo: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Cabecalho(titulo: 'Conteúdo', voltar: false),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  children: [
                    for (final s in <String?>[null, ...secoes])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(s ?? 'Tudo'),
                          selected: _secao == s,
                          onSelected: (_) => setState(() => _secao = s),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          builder: (context, folgaTopo, folgaBase) => ListView.builder(
            padding: EdgeInsets.fromLTRB(18, folgaTopo, 18, folgaBarraInferior),
            itemCount: artigos.length,
            itemBuilder: (context, i) => _CardConteudo(artigo: artigos[i]),
          ),
        ),
      ),
    );
  }
}

/// Citação pequena do card: corta em palavra inteira; a
/// citação completa fica na página do conteúdo.
String _citacaoCurta(String citacao) {
  if (citacao.length <= 64) return citacao;
  final corte = citacao.lastIndexOf(' ', 64);
  return '${citacao.substring(0, corte > 30 ? corte : 64)}…';
}

class _CardConteudo extends StatelessWidget {
  const _CardConteudo({required this.artigo});
  final ArtigoPerfil artigo;

  @override
  Widget build(BuildContext context) {
    final cor = artigo.clara ? ShemaColors.dourado : ShemaColors.azul;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ArtigoConteudoScreen(artigo: artigo),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xB3121216),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: cor.withValues(alpha: .65), width: 1.2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  offset: Offset(0, 8),
                  blurRadius: 18,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            // Card inteiro é a imagem (Cainã, 2026-12-26):
            // título e citação pequena por cima, embaixo, sobre
            // véu escuro; o conteúdo aprofundado só ao tocar.
            child: AspectRatio(
              aspectRatio: 4 / 3.1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(artigo.capaEfetiva, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.42, 0.72, 1],
                        colors: [
                          Color(0x00000000),
                          Color(0x8C000000),
                          Color(0xE6000000),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          artigo.titulo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: estiloTitulo(24).copyWith(
                            shadows: const [
                              Shadow(color: Color(0xCC000000), blurRadius: 8),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '“${_citacaoCurta(artigo.citacao)}”',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'ShemaSerif',
                            fontStyle: FontStyle.italic,
                            fontSize: 15,
                            height: 1.3,
                            color: ShemaColors.areia,
                            shadows: [
                              Shadow(color: Color(0xCC000000), blurRadius: 6),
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
                  aspectRatio: 4 / 3,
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
