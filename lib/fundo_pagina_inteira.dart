/// Fundo de página inteira (Cainã, 2026-12-28): para as
/// páginas abertas (capítulo, interna do Conteúdo e, pelo
/// mesmo mecanismo, qualquer página longa sem pintura),
/// sai a faixa de 28px copiada/espelhada e sai o espelho
/// da pintura acima do topo. Entra UMA textura longa só,
/// desenhada uma única vez cobrindo a altura inteira do
/// conteúdo — sem faixa repetida, sem ladrilho espelhado,
/// sem recorte de textura no meio da página.
///
/// A pintura do topo (720×900, cena dissolvendo na própria
/// textura) assenta sobre essa textura única; só os
/// últimos 6% da base dela — abaixo do título pintado,
/// que termina por volta de 92% da arte — dissolvem na
/// textura de baixo, para não aparecer linha reta de
/// recorte na junção. Nada de alfa sobre cena nem título.
///
/// Overscroll ancorado: a rolagem trava na borda
/// ([fisicaAncorada]) e quem estica um pouco é o
/// [OverscrollAncorado] (esticão do Android 12): topo
/// grudado no topo, fim grudado no fim, puxar nunca
/// desgruda nem revela continuação de textura.
///
/// As páginas iniciais da casca (Conteúdo, Liturgia,
/// Orações, Bíblia) NÃO usam isto: continuam com o fundo
/// global aprovado (FundoImpastoApp).
library;

import 'package:material_ui/material_ui.dart';

/// Tom da textura longa da página, seguindo a paleta que a
/// página já tinha: clara (bege), azul (livros/internas de
/// card escuro azul/amarelo) ou escura (preto/marrom).
enum TomFundoPagina { clara, azul, escura }

/// Textura longa única já existente no app (720×2880,
/// pincelada grossa marcada, sem repetição). Os tons azul
/// e escura derivam dela por matriz de cor sobre a
/// luminância: a mesma pincelada, na paleta da página,
/// sem asset novo e sem faixa. Quando houver texturas
/// longas geradas por tom, basta trocar [assetTextura] e
/// desligar o filtro.
const assetTexturaLonga = 'assets/fundo/impasto-longo-amostra-angelus.webp';
const _larguraTextura = 1024.0;
const _alturaTextura = 3072.0;

/// Fundo HQ próprio de cada capítulo (Cainã, 2026-12-28):
/// um arquivo 1024×3072 por capítulo, offline no APK mesmo
/// gigante — relevo impasto nítido dos painéis HQ gerados,
/// recolorido pela paleta da pintura do próprio capítulo.
/// Sai o fundo procedural borrado das pinturas compridas e
/// a textura compartilhada atrás dos versículos: cada
/// capítulo rola sobre o seu fundo, sem faixa repetida.
String assetFundoCapitulo(String codigoLivro, int capitulo) =>
    'assets/fundo_capitulos/${codigoLivro.toLowerCase()}-'
    '${capitulo.toString().padLeft(2, '0')}.webp';

ColorFilter? _filtroDoTom(TomFundoPagina tom) => switch (tom) {
  TomFundoPagina.clara => null,
  // Luminância da pincelada clara remapeada para o azul
  // profundo da base das pinturas escuras (~#060D1F nas
  // sombras, azul de tinta nos relevos).
  // Média resultante ~#122644, a mesma do impasto-azul
  // que as páginas escuras já usavam.
  TomFundoPagina.azul => const ColorFilter.matrix(<double>[
    0.0298, 0.1001, 0.0101, 0, -12, //
    0.0638, 0.2146, 0.0217, 0, -25, //
    0.1169, 0.3934, 0.0397, 0, -45, //
    0, 0, 0, 1, 0,
  ]),
  TomFundoPagina.escura => const ColorFilter.matrix(<double>[
    0.0276, 0.0930, 0.0094, 0, 0, //
    0.0213, 0.0715, 0.0072, 0, 0, //
    0.0159, 0.0536, 0.0054, 0, 0, //
    0, 0, 0, 1, 0,
  ]),
};

Color _corBaseDoTom(TomFundoPagina tom) => switch (tom) {
  TomFundoPagina.clara => const Color(0xFFF1E2C4),
  TomFundoPagina.azul => const Color(0xFF0D1526),
  TomFundoPagina.escura => const Color(0xFF14100B),
};

/// Física ancorada: trava exatamente no topo e no fim
/// (pixels nunca passa da borda), sempre rolável para o
/// esticão aparecer mesmo em página curta.
const fisicaAncorada = ClampingScrollPhysics(
  parent: AlwaysScrollableScrollPhysics(),
);

/// Envolve a rolagem da página: puxar além da borda só
/// estica um pouco, com o topo/fim grudados — nunca
/// desce revelando textura continuada nem espelho.
class OverscrollAncorado extends StatelessWidget {
  const OverscrollAncorado({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => StretchingOverscrollIndicator(
    axisDirection: AxisDirection.down,
    child: child,
  );
}

/// Fundo da página inteira, para viver DENTRO da rolagem
/// atrás do conteúdo (Positioned.fill num Stack com a
/// altura do conteúdo, minHeight = altura da tela):
/// textura e texto rolam juntos, topo no topo e fim no
/// fim. Com [capa], a pintura do topo entra por cima da
/// textura; sem capa, é só a textura contínua (páginas
/// longas de texto).
class FundoPaginaInteira extends StatelessWidget {
  const FundoPaginaInteira({
    super.key,
    required this.tom,
    this.capa,
    this.capaReserva,
    this.alturaDesenho = 0,
    this.assetTextura = assetTexturaLonga,
  });

  final TomFundoPagina tom;

  /// Pintura do topo (capítulo/interna). Null = página só
  /// de textura.
  final String? capa;
  final String? capaReserva;

  /// Altura em que a pintura aparece inteira (proporcional
  /// à largura: largura × 900/720 nas artes atuais).
  final double alturaDesenho;

  /// Textura longa única; trocável por uma gerada por tom
  /// ou por página (ex.: a pintura comprida do Êxodo 1)
  /// sem mudar o mecanismo.
  final String assetTextura;

  Widget _textura(double largura, double alturaConteudo) {
    // Uma imagem só, do topo ao fim do conteúdo, sempre
    // cover ancorado no topo: escala uniforme, pincelada
    // nunca distorce nem alonga. Página curta: o excesso
    // da textura não aparece (fim grudado). Página muito
    // longa: a mesma textura amplia uniformemente e as
    // laterais abstratas saem da tela — sem faixa, sem
    // emenda, sem recorte visível no meio da página.
    final imagem = Image.asset(
      assetTextura,
      width: largura,
      height: alturaConteudo,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
    );
    final filtro = _filtroDoTom(tom);
    return filtro == null
        ? imagem
        : ColorFiltered(colorFilter: filtro, child: imagem);
  }

  Widget _pintura() {
    final imagem = Image.asset(
      capa!,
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
    // Dissolução só na base já texturizada da arte (últimos
    // 6%, abaixo do título pintado): a junção com a textura
    // longa não vira linha de recorte.
    return ShaderMask(
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.94, 1],
        colors: [Colors.white, Colors.transparent],
      ).createShader(rect),
      blendMode: BlendMode.dstIn,
      child: imagem,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final largura = constraints.maxWidth;
      final altura = constraints.maxHeight.isFinite
          ? constraints.maxHeight
          : largura * _alturaTextura / _larguraTextura;
      return Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: _corBaseDoTom(tom)),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: altura,
            child: _textura(largura, altura),
          ),
          if (capa != null && alturaDesenho > 0)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: alturaDesenho,
              child: _pintura(),
            ),
        ],
      );
    },
  );
}
