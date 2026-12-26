/// Marca Verbum Logos Dabar — monograma VLD em vitral.
/// Não usa a logo do Caminho Neocatecumenal.
///
/// Dabar (דָּבָר) é a Palavra: a Palavra que Deus fala e que se
/// cumpre, tema de catequese do Caminho. O símbolo desenha a letra
/// hebraica dalet (ד) — o traço do topo e a haste que desce, uma
/// porta aberta — como o arco da gruta; dentro dela arde a chama da
/// Palavra viva, na cor do tempo litúrgico, com uma cruz vazada,
/// nascendo do livro aberto. Wordmark nova: no topo, só as
/// iniciais VLD; na entrada, VERBUM LOGOS DABAR por extenso,
/// com as iniciais nas cores do vitral.
///
/// Variantes: símbolo, wordmark, logo completa, horizontal, ícone do
/// app, selo circular e monocromáticas (marfim e tinta).
library;

import 'package:material_ui/material_ui.dart';

import 'icones_principais.dart';

/// Cores da marca (espelho de ShemaColors, para a marca não depender
/// do tema e poder ser usada em qualquer fundo).
class MarcaCores {
  static const noite = Color(0xFF0D0F16);
  static const dourado = Color(0xFFFFB81F);

  /// Dourado vivo, saturado e luminoso: o traço da Aparecida
  /// no terço, que o o responsável pelo perfil pediu mais vivo que o dourado claro.
  static const douradoVivo = Color(0xFFFFC21F);
  static const douradoClaro = Color(0xFFF6D47C);
  static const marfim = Color(0xFFFFF3DC);
  static const tinta = Color(0xFF17110C);
}

/// Símbolo: dalet-porta com a chama da Palavra sobre o livro aberto.
class MarcaSimbolo extends StatelessWidget {
  const MarcaSimbolo({
    super.key,
    this.tamanho = 120,
    this.corSol = MarcaCores.dourado,
    this.corArco,
    this.corCruz = MarcaCores.noite,
  });

  final double tamanho;

  /// Cor da chama; acompanha o tempo litúrgico.
  final Color corSol;

  /// Cor do dalet, da fagulha e do livro (padrão: dourado claro).
  final Color? corArco;
  final Color corCruz;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho * 0.88,
      child: CustomPaint(
        painter: _MarcaPainter(
          corChama: corSol,
          corLateral: corArco ?? MarcaCores.douradoClaro,
          corCruz: corCruz,
        ),
      ),
    );
  }
}

class _MarcaPainter extends CustomPainter {
  _MarcaPainter({
    required this.corChama,
    required this.corLateral,
    required this.corCruz,
  });

  final Color corChama;
  final Color corLateral;
  final Color corCruz;

  /// Chama em gota: ponta inclinada, base larga assentada em [base].
  Path _chama(
    double cx,
    double topo,
    double base,
    double largura,
    double inclinacao,
  ) {
    final meia = largura / 2;
    return Path()
      ..moveTo(cx + inclinacao, topo)
      ..cubicTo(
        cx + meia,
        topo + (base - topo) * 0.38,
        cx + meia,
        base - (base - topo) * 0.22,
        cx + meia * 0.55,
        base,
      )
      ..quadraticBezierTo(cx, base + largura * 0.16, cx - meia * 0.55, base)
      ..cubicTo(
        cx - meia,
        base - (base - topo) * 0.22,
        cx - meia * 0.72,
        topo + (base - topo) * 0.34,
        cx + inclinacao,
        topo,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Grade 100 x 88: dalet maciça em arco, chama em camadas com
    // cruz vazada e livro aberto de linha dupla — a opção 1
    // escolhida pelo o responsável pelo perfil, redesenhada em vetor.
    canvas.scale(size.width / 100, size.height / 88);
    final ouroClaro = Color.lerp(corLateral, const Color(0xFFFFF0C4), .55)!;
    final ouroFundo = Color.lerp(corLateral, const Color(0xFF9A6A1F), .45)!;
    Paint degrade(Color a, Color b, Rect r) => Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [a, b],
      ).createShader(r);

    // Dalet (ד) maciça: topo com a ponta virada à esquerda, arco
    // interno descendo à esquerda e haste grossa à direita.
    final dalet = Path()
      ..moveTo(13, 21)
      ..cubicTo(18, 12, 27, 9, 40, 9)
      ..lineTo(71, 9)
      ..cubicTo(82, 9, 88, 15, 88, 27)
      ..lineTo(88, 73)
      ..lineTo(73, 73)
      ..lineTo(73, 31)
      ..cubicTo(73, 24, 67, 21, 58, 21)
      ..lineTo(49, 21)
      ..cubicTo(39, 21, 33, 29, 33, 43)
      ..lineTo(33, 69)
      ..lineTo(20, 75)
      ..cubicTo(26, 58, 27, 39, 24, 29)
      ..cubicTo(22, 24, 18, 22, 13, 21)
      ..close();
    canvas.drawPath(
      dalet,
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );
    canvas.drawPath(
      dalet,
      degrade(ouroClaro, ouroFundo, const Rect.fromLTWH(10, 6, 82, 72)),
    );

    // Chama em camadas: halo, corpo laranja-dourado e miolo claro.
    final halo = _chama(52, 27, 75, 40, 3);
    canvas.drawPath(
      halo,
      Paint()
        ..color = corChama.withValues(alpha: .38)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      _chama(52, 29, 75, 34, 3),
      degrade(
        Color.lerp(corChama, const Color(0xFFFFE29A), .35)!,
        Color.lerp(corChama, const Color(0xFFD96C00), .55)!,
        const Rect.fromLTWH(34, 27, 38, 50),
      ),
    );
    canvas.drawPath(
      _chama(50, 42, 74, 21, 2),
      Paint()..color = Color.lerp(corChama, const Color(0xFFFFF3C4), .62)!,
    );
    canvas.drawPath(
      _chama(61, 48, 74, 13, 1),
      Paint()
        ..color = Color.lerp(
          corChama,
          const Color(0xFFE07B00),
          .35,
        )!.withValues(alpha: .85),
    );

    // Curvas internas das línguas da chama.
    final curvaChama = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = Color.lerp(
        corChama,
        const Color(0xFFB84E00),
        .55,
      )!.withValues(alpha: .55);
    canvas.drawPath(
      Path()
        ..moveTo(43, 72)
        ..cubicTo(38, 62, 40, 52, 46, 43),
      curvaChama,
    );
    canvas.drawPath(
      Path()
        ..moveTo(62, 72)
        ..cubicTo(67, 62, 65, 51, 58, 40),
      curvaChama,
    );

    // Cruz vazada no coração da chama.
    final cruz = Path()
      ..moveTo(50.2, 48)
      ..lineTo(54.6, 48)
      ..lineTo(54.6, 56)
      ..lineTo(61, 56)
      ..lineTo(61, 60.4)
      ..lineTo(54.6, 60.4)
      ..lineTo(54.6, 73)
      ..lineTo(50.2, 73)
      ..lineTo(50.2, 60.4)
      ..lineTo(43.8, 60.4)
      ..lineTo(43.8, 56)
      ..lineTo(50.2, 56)
      ..close();
    canvas.drawPath(cruz, Paint()..color = corCruz);

    // Livro aberto de linha dupla sob a chama.
    Paint tracoLivro(double largura) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = largura
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(colors: [ouroFundo, ouroClaro, ouroFundo])
          .createShader(const Rect.fromLTWH(8, 72, 84, 16));
    for (final (desce, largura) in [(0.0, 2.6), (4.6, 2.2)]) {
      final paginas = Path()
        ..moveTo(52, 80 + desce)
        ..cubicTo(42, 74 + desce, 27, 73 + desce, 12, 78 + desce)
        ..moveTo(52, 80 + desce)
        ..cubicTo(62, 74 + desce, 77, 73 + desce, 92, 78 + desce);
      canvas.drawPath(paginas, tracoLivro(largura));
    }
  }

  @override
  bool shouldRepaint(_MarcaPainter old) =>
      old.corChama != corChama ||
      old.corLateral != corLateral ||
      old.corCruz != corCruz;
}

/// Ícone dourado de Nossa Senhora Aparecida, vetor original em
/// código (pedido do o responsável pelo perfil, 2026-12-21: no topo do terço, só o
/// ícone, sem o título "Terço guiado", dentro da volta e sem
/// card atrás). Redesenhado minimalista a pedido dele: uma só
/// linha fina em dourado vivo sobre a caverna escura — cruz e coroa
/// simples, cabeça no topo, rosto sereno e vazio, véu
/// descendo aos ombros, manto numa silhueta só com a abertura
/// central, mãos postas com o tercinho e uma linha de base.
/// Sem preenchimento pesado, sem boca, sem bordado: o detalhe
/// está na proporção e no respiro. Nenhuma imagem ou obra é
/// copiada; é desenho próprio, simétrico, na linguagem da casa.
class IconeNossaSenhoraAparecida extends StatelessWidget {
  const IconeNossaSenhoraAparecida({super.key, this.altura = 36});

  /// Altura do ícone; a largura acompanha a proporção da imagem.
  final double altura;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Nossa Senhora Aparecida',
      child: SizedBox(
        width: altura * 0.68,
        height: altura,
        // Teste o responsável pelo perfil (2026-12-21): ícone de Nossa Senhora do
        // story 4, recortado com fundo transparente e dourado
        // vivo, no lugar do vetor; vetor fica de reserva.
        child: Image.asset(
          'assets/fundo/aparecida.png',
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) =>
              const CustomPaint(painter: _AparecidaPainter()),
        ),
      ),
    );
  }
}

class _AparecidaPainter extends CustomPainter {
  const _AparecidaPainter();

  // Dourado vivo a pedido do o responsável pelo perfil: linha saturada e luminosa
  // sobre a caverna preta, acento um tom mais fundo para a
  // coroa e as cruzes se destacarem sem pesar.
  static const _ouro = Color(0xFFFFAA00);
  static const _linha = MarcaCores.douradoVivo;

  @override
  void paint(Canvas canvas, Size size) {
    // Grade 72x100. Linha única, fina e dourada; cabeça no
    // topo (centro y=27, queixo y=36,5), ombros em y=39 e o
    // manto abrindo em uma curva só até a barra em y=89.
    canvas.scale(size.width / 72, size.height / 100);

    Paint traco(Color cor, double largura) => Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = largura
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final principal = traco(_linha, 2.0);
    final fina = traco(_linha.withValues(alpha: .78), 1.5);
    final acento = traco(_ouro, 2.0);

    // Manto: silhueta única, dos ombros à barra, com um véu
    // de ouro quase invisível dentro para assentar no fundo.
    final manto = Path()
      ..moveTo(36, 42.5)
      ..cubicTo(31, 40.5, 27.5, 39.5, 25.5, 41)
      ..cubicTo(20, 53, 15.8, 70, 12.8, 87)
      ..quadraticBezierTo(36, 91.5, 59.2, 87)
      ..cubicTo(56.2, 70, 52, 53, 46.5, 41)
      ..cubicTo(44.5, 39.5, 41, 40.5, 36, 42.5)
      ..close();
    canvas.drawPath(manto, principal);

    // Abertura do manto: duas curvas finas descendo do peito
    // à barra, marcando a túnica sem preencher nada.
    for (final lado in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(36 + lado * 4.8, 44.2)
          ..cubicTo(
            36 + lado * 8,
            58,
            36 + lado * 9.5,
            73,
            36 + lado * 10.5,
            87.5,
          ),
        fina,
      );
    }

    // Duas estrelinhas do manto, pequenas e baixas.
    void estrela(double cx, double cy) {
      const r = 2.3;
      final p = Path()
        ..moveTo(cx, cy - r)
        ..quadraticBezierTo(cx, cy, cx + r, cy)
        ..quadraticBezierTo(cx, cy, cx, cy + r)
        ..quadraticBezierTo(cx, cy, cx - r, cy)
        ..quadraticBezierTo(cx, cy, cx, cy - r)
        ..close();
      canvas.drawPath(p, Paint()..color = _linha);
    }

    estrela(20.5, 71);
    estrela(51.5, 71);

    // Mãos postas: uma amêndoa fina no peito, com a linha do
    // meio, e o tercinho pendendo dela em três contas e cruz.
    final maos = Path()
      ..moveTo(36, 47.5)
      ..cubicTo(38.6, 51, 38.8, 55.5, 36, 59.5)
      ..cubicTo(33.2, 55.5, 33.4, 51, 36, 47.5)
      ..close();
    canvas.drawPath(maos, traco(_linha, 1.5));
    canvas.drawLine(const Offset(36, 49.8), const Offset(36, 57.2), fina);
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(36, 63.5 + i * 3.4),
        1.15,
        Paint()..color = _linha,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(36, 72.5)
        ..lineTo(36, 77.5)
        ..moveTo(33.8, 74.6)
        ..lineTo(38.2, 74.6),
      acento,
    );

    // Véu: duas curvas suaves dos lados da coroa descendo
    // até os ombros do manto, abertas — sem fechar embaixo,
    // para nenhuma linha atravessar o peito.
    for (final lado in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(36 + lado * 8, 17.5)
          ..cubicTo(
            36 + lado * 10.4,
            25,
            36 + lado * 11,
            33,
            36 + lado * 10.6,
            40.8,
          ),
        fina,
      );
    }

    // Rosto: oval sereno e vazio no topo, sem olhos nem
    // boca — o silêncio do ícone, sem traço de desenho.
    final rosto = Rect.fromCenter(
      center: const Offset(36, 27),
      width: 14.5,
      height: 19,
    );
    canvas.drawOval(rosto, principal);

    // Coroa: um arco fino sobre a cabeça e três contas, a do
    // meio mais alta, com a cruz acima de tudo.
    canvas.drawPath(
      Path()
        ..moveTo(27.5, 17.5)
        ..quadraticBezierTo(36, 21.5, 44.5, 17.5),
      acento,
    );
    for (final (cx, cy, r) in [
      (29.5, 15.2, 1.35),
      (36.0, 13.6, 1.55),
      (42.5, 15.2, 1.35),
    ]) {
      canvas.drawCircle(Offset(cx, cy), r, Paint()..color = _ouro);
    }
    canvas.drawPath(
      Path()
        ..moveTo(36, 1.2)
        ..lineTo(36, 8)
        ..moveTo(33.2, 4)
        ..lineTo(38.8, 4),
      acento,
    );

    // Base: uma linha só, assentando a imagem.
    canvas.drawLine(const Offset(25, 95), const Offset(47, 95), fina);
  }

  @override
  bool shouldRepaint(_AparecidaPainter old) => false;
}

/// Cores do vitral da marca: azul, dourado e vermelho.
class _VitralVld {
  static const azul = Color(0xFF7FC4E8);
  static const dourado = Color(0xFFFFC21F);
  static const vermelho = Color(0xFFFF7A66);
}

/// Wordmark VLD desenhada como marca, não texto colorido:
/// letras vetoriais próprias em vitral chumbado — o V é um
/// livro aberto / cálice de cacos azuis, o L é uma vela
/// dourada com chama-losango, o D é a porta (dalet) vermelha
/// em arco. Contorno de chumbo escuro e fio de base comum
/// ligando as três, como uma só peça de vitral.
class MarcaWordmarkVld extends StatelessWidget {
  const MarcaWordmarkVld({
    super.key,
    this.tamanho = 30,
    this.cor = MarcaCores.marfim,
  });

  final double tamanho;
  final Color cor;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'VLD',
    child: SizedBox(
      width: tamanho * 2.72,
      height: tamanho * 1.34,
      child: CustomPaint(painter: _WordmarkVldPainter()),
    ),
  );
}

class _WordmarkVldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Grade da marca: 272 x 134 unidades.
    final u = size.width / 272;
    Offset p(double x, double y) => Offset(x * u, y * u);
    const chumbo = Color(0xFF1A1208);

    void peca(Path caminho, Color cor, {List<Path>? cacos}) {
      final limites = caminho.getBounds();
      canvas.drawPath(
        caminho,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(cor, Colors.white, .38)!,
              cor,
              Color.lerp(cor, Colors.black, .34)!,
            ],
            stops: const [0, .52, 1],
          ).createShader(limites),
      );
      // Linhas de chumbo dos cacos internos.
      if (cacos != null) {
        canvas.save();
        canvas.clipPath(caminho);
        final linha = Paint()
          ..color = chumbo.withValues(alpha: .65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2 * u;
        for (final c in cacos) {
          canvas.drawPath(c, linha);
        }
        canvas.restore();
      }
      canvas.drawPath(
        caminho,
        Paint()
          ..color = chumbo
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * u
          ..strokeJoin = StrokeJoin.round,
      );
      // Filete dourado interno, como o douramento do vitral.
      canvas.save();
      canvas.clipPath(caminho);
      canvas.drawPath(
        caminho,
        Paint()
          ..color = MarcaCores.douradoClaro.withValues(alpha: .8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9 * u,
      );
      canvas.restore();
    }

    Path linha(List<(double, double)> pontos) {
      final caminho = Path()..moveTo(pontos.first.$1 * u, pontos.first.$2 * u);
      for (final q in pontos.skip(1)) {
        caminho.lineTo(q.$1 * u, q.$2 * u);
      }
      return caminho;
    }

    // V — livro aberto: hastes grossas que descem à dobra
    // central, serifas em cunha no topo.
    final v = Path()
      ..moveTo(p(4, 16).dx, p(4, 16).dy)
      ..lineTo(p(30, 16).dx, p(30, 16).dy)
      ..lineTo(p(47, 76).dx, p(47, 76).dy)
      ..lineTo(p(64, 16).dx, p(64, 16).dy)
      ..lineTo(p(90, 16).dx, p(90, 16).dy)
      ..lineTo(p(58, 112).dx, p(58, 112).dy)
      ..lineTo(p(36, 112).dx, p(36, 112).dy)
      ..close();
    peca(v, const Color(0xFF2E7FC2), cacos: [
      linha([(18, 16), (42, 92)]),
      linha([(76, 16), (54, 92)]),
      linha([(12, 52), (82, 52)]),
    ]);

    // L — vela: fuste dourado com capitel, pé largo em cunha
    // e chama-losango vermelha sobre o topo.
    final l = Path()
      ..moveTo(p(104, 16).dx, p(104, 16).dy)
      ..lineTo(p(132, 16).dx, p(132, 16).dy)
      ..lineTo(p(128, 88).dx, p(128, 88).dy)
      ..lineTo(p(168, 88).dx, p(168, 88).dy)
      ..lineTo(p(172, 112).dx, p(172, 112).dy)
      ..lineTo(p(100, 112).dx, p(100, 112).dy)
      ..close();
    peca(l, const Color(0xFFF2A81C), cacos: [
      linha([(104, 44), (130, 44)]),
      linha([(102, 72), (128, 72)]),
      linha([(128, 88), (146, 112)]),
    ]);
    final chama = Path()
      ..moveTo(p(118, 0).dx, p(118, 0).dy)
      ..cubicTo(p(132, 8).dx, p(132, 8).dy, p(130, 14).dx, p(130, 14).dy,
          p(118, 15).dx, p(118, 15).dy)
      ..cubicTo(p(106, 14).dx, p(106, 14).dy, p(104, 8).dx, p(104, 8).dy,
          p(118, 0).dx, p(118, 0).dy)
      ..close();
    peca(chama, const Color(0xFFE8452C));

    // D — dalet, a porta: fuste reto e bojo em arco ogival,
    // com o vão da porta vazado.
    final d = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(p(184, 16).dx, p(184, 16).dy)
      ..lineTo(p(216, 16).dx, p(216, 16).dy)
      ..cubicTo(p(252, 22).dx, p(252, 22).dy, p(268, 44).dx, p(268, 44).dy,
          p(268, 64).dx, p(268, 64).dy)
      ..cubicTo(p(268, 90).dx, p(268, 90).dy, p(248, 108).dx, p(248, 108).dy,
          p(216, 112).dx, p(216, 112).dy)
      ..lineTo(p(184, 112).dx, p(184, 112).dy)
      ..close()
      ..moveTo(p(208, 40).dx, p(208, 40).dy)
      ..lineTo(p(218, 40).dx, p(218, 40).dy)
      ..cubicTo(p(238, 44).dx, p(238, 44).dy, p(244, 52).dx, p(244, 52).dy,
          p(244, 64).dx, p(244, 64).dy)
      ..cubicTo(p(244, 78).dx, p(244, 78).dy, p(236, 86).dx, p(236, 86).dy,
          p(218, 88).dx, p(218, 88).dy)
      ..lineTo(p(208, 88).dx, p(208, 88).dy)
      ..close();
    peca(d, const Color(0xFFC23B2E), cacos: [
      linha([(184, 64), (268, 64)]),
      linha([(232, 20), (252, 104)]),
    ]);

    // Fio de base comum ligando as três peças, com losangos.
    final fio = Paint()
      ..color = MarcaCores.douradoClaro
      ..strokeWidth = 4 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p(8, 124), p(264, 124), fio);
    const cores = [_VitralVld.azul, _VitralVld.dourado, _VitralVld.vermelho];
    for (var i = 0; i < 3; i++) {
      final cx = [47.0, 136.0, 226.0][i];
      final losango = Path()
        ..moveTo(p(cx, 116).dx, p(cx, 116).dy)
        ..lineTo(p(cx + 8, 124).dx, p(cx + 8, 124).dy)
        ..lineTo(p(cx, 132).dx, p(cx, 132).dy)
        ..lineTo(p(cx - 8, 124).dx, p(cx - 8, 124).dy)
        ..close();
      canvas.drawPath(losango, Paint()..color = cores[i]);
      canvas.drawPath(
        losango,
        Paint()
          ..color = chumbo
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4 * u,
      );
    }
  }

  @override
  bool shouldRepaint(_WordmarkVldPainter old) => false;
}

/// Fio dourado com três losangos de vitral — sublinhado da
/// wordmark por extenso da entrada.
class _FioVitralPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final meio = size.height / 2;
    final fio = Paint()
      ..color = MarcaCores.douradoClaro.withValues(alpha: .85)
      ..strokeWidth = size.height * 0.14
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, meio), Offset(size.width, meio), fio);
    const cores = [_VitralVld.azul, _VitralVld.dourado, _VitralVld.vermelho];
    for (var i = 0; i < 3; i++) {
      final cx = size.width * (0.22 + i * 0.28);
      final r = size.height * 0.46;
      final losango = Path()
        ..moveTo(cx, meio - r)
        ..lineTo(cx + r, meio)
        ..lineTo(cx, meio + r)
        ..lineTo(cx - r, meio)
        ..close();
      canvas.drawPath(losango, Paint()..color = cores[i]);
      canvas.drawPath(
        losango,
        Paint()
          ..color = const Color(0xFF2A1A08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.10,
      );
    }
  }

  @override
  bool shouldRepaint(_FioVitralPainter old) => false;
}

/// Wordmark da entrada: a marca VLD desenhada sobre o nome
/// por extenso em marfim serifado espaçado, com o fio de
/// losangos embaixo. Sem letras coloridas soltas.
class MarcaWordmarkEntrada extends StatelessWidget {
  const MarcaWordmarkEntrada({
    super.key,
    this.tamanho = 30,
    this.cor = MarcaCores.marfim,
  });

  final double tamanho;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Verbum Logos Dabar',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MarcaWordmarkVld(tamanho: tamanho * 1.55),
          SizedBox(height: tamanho * 0.34),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'VERBUM LOGOS DABAR',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'ShemaSerif',
                fontSize: tamanho,
                fontWeight: FontWeight.w700,
                letterSpacing: tamanho * 0.16,
                height: 1.12,
                color: cor,
                shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 7)],
              ),
            ),
          ),
          SizedBox(height: tamanho * 0.28),
          SizedBox(
            width: tamanho * 7.2,
            height: tamanho * 0.22,
            child: CustomPaint(painter: _FioVitralPainter()),
          ),
        ],
      ),
    );
  }
}

/// Arte da entrada: a rosácea VLD grande, sem arco em volta,
/// com a wordmark por extenso embaixo. A moldura é a borda
/// ornamentada da tela inteira ([BordaOrnamentadaTela]).
class ArteEntradaVld extends StatelessWidget {
  const ArteEntradaVld({super.key, this.tamanho = 252});

  /// Diâmetro da rosácea; a wordmark acompanha embaixo.
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: Image.asset(
            'assets/marca/logo-vld.png',
            width: tamanho,
            height: tamanho,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(height: tamanho * 0.08),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 342),
          child: SizedBox(
            width: tamanho * 1.35,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: MarcaWordmarkEntrada(tamanho: tamanho * 0.105),
            ),
          ),
        ),
      ],
    );
  }
}

/// Borda ornamentada da tela inteira (entrada): fio dourado
/// duplo junto às bordas do celular, losangos de vitral nos
/// cantos e ao longo das laterais, cantos reforçados.
class BordaOrnamentadaTela extends StatelessWidget {
  const BordaOrnamentadaTela({super.key});
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(painter: _BordaOrnamentadaPainter()),
  );
}

class _BordaOrnamentadaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cores = [_VitralVld.azul, _VitralVld.dourado, _VitralVld.vermelho];
    void losango(Offset c, double r, Color cor) {
      final p = Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r, c.dy)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx - r, c.dy)
        ..close();
      canvas.drawPath(p, Paint()..color = cor);
      canvas.drawPath(
        p,
        Paint()
          ..color = const Color(0xFF2A1A08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    for (final (margem, largura, alfa) in [(10.0, 2.4, .95), (18.0, 1.1, .7)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            margem,
            margem,
            size.width - margem * 2,
            size.height - margem * 2,
          ),
          const Radius.circular(26),
        ),
        Paint()
          ..color = MarcaCores.douradoClaro.withValues(alpha: alfa)
          ..style = PaintingStyle.stroke
          ..strokeWidth = largura,
      );
    }
    // Cantos: losango maior com dois menores ao lado.
    final cantos = [
      const Offset(14, 14),
      Offset(size.width - 14, 14),
      Offset(14, size.height - 14),
      Offset(size.width - 14, size.height - 14),
    ];
    for (var i = 0; i < cantos.length; i++) {
      losango(cantos[i], 9, cores[i % 3]);
      losango(cantos[i] + Offset(i.isEven ? 26 : -26, 0), 5, cores[(i + 1) % 3]);
      losango(cantos[i] + Offset(0, i < 2 ? 26 : -26), 5, cores[(i + 2) % 3]);
    }
    // Losangos ao longo das bordas.
    final nx = (size.width / 64).floor();
    for (var i = 1; i < nx; i++) {
      final x = size.width * i / nx;
      losango(Offset(x, 14), 4.5, cores[i % 3]);
      losango(Offset(x, size.height - 14), 4.5, cores[(i + 1) % 3]);
    }
    final ny = (size.height / 84).floor();
    for (var i = 1; i < ny; i++) {
      final y = size.height * i / ny;
      losango(Offset(14, y), 4.5, cores[(i + 2) % 3]);
      losango(Offset(size.width - 14, y), 4.5, cores[i % 3]);
    }
  }

  @override
  bool shouldRepaint(_BordaOrnamentadaPainter old) => false;
}

/// Compatibilidade: a wordmark antiga virou a VLD do topo.
typedef MarcaWordmark = MarcaWordmarkVld;

/// Logo completa: símbolo sobre o wordmark, para abertura e capas.
class MarcaLogo extends StatelessWidget {
  const MarcaLogo({
    super.key,
    this.tamanho = 150,
    this.corSol = MarcaCores.dourado,
    this.corTexto = MarcaCores.marfim,
  });

  final double tamanho;
  final Color corSol;
  final Color corTexto;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(tamanho * 0.22),
          child: Image.asset(
            'assets/marca/logo-vld.png',
            width: tamanho,
            height: tamanho,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(height: tamanho * 0.08),
        MarcaWordmarkEntrada(tamanho: tamanho * 0.145, cor: corTexto),
      ],
    );
  }
}

/// Wordmark do topo do app: só as iniciais VLD.
class MarcaLogoHorizontal extends StatelessWidget {
  const MarcaLogoHorizontal({
    super.key,
    this.altura = 40,
    this.corSol = MarcaCores.dourado,
    this.corTexto = MarcaCores.marfim,
  });

  final double altura;
  final Color corSol;
  final Color corTexto;

  @override
  Widget build(BuildContext context) =>
      MarcaWordmarkVld(tamanho: altura * 0.72, cor: corTexto);
}

/// Ícone do app: quadrado arredondado da noite com o símbolo.
class MarcaIconeApp extends StatelessWidget {
  const MarcaIconeApp({super.key, this.tamanho = 96, this.corSol});

  final double tamanho;
  final Color? corSol;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: MarcaCores.noite,
        borderRadius: BorderRadius.circular(tamanho * 0.24),
      ),
      child: Center(
        child: ClipOval(
          child: Image.asset(
            'assets/marca/logo-vld.png',
            width: tamanho * 0.86,
            height: tamanho * 0.86,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

/// Selo circular da marca, para arte, QR e partilha.
class MarcaSelo extends StatelessWidget {
  const MarcaSelo({super.key, this.tamanho = 96, this.corSol});

  final double tamanho;
  final Color? corSol;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: MarcaCores.noite,
        shape: BoxShape.circle,
        border: Border.all(color: MarcaCores.dourado, width: tamanho * 0.028),
      ),
      child: Center(
        child: ClipOval(
          child: Image.asset(
            'assets/marca/logo-vld.png',
            width: tamanho * 0.92,
            height: tamanho * 0.92,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

/// Folha da marca para aprovação: variantes e ícones principais.
class FolhaDaMarca extends StatelessWidget {
  const FolhaDaMarca({super.key});

  @override
  Widget build(BuildContext context) {
    Widget rotulo(String texto) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(
          color: MarcaCores.douradoClaro,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          fontSize: 13,
        ),
      ),
    );
    return Scaffold(
      backgroundColor: MarcaCores.noite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              rotulo('LOGO COMPLETA'),
              const Center(child: MarcaLogo(tamanho: 138)),
              rotulo('TOPO DO APP · SÓ VLD'),
              const MarcaLogoHorizontal(altura: 42),
              rotulo('SÍMBOLO · ÍCONE · SELO'),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MarcaSimbolo(tamanho: 88),
                  MarcaIconeApp(tamanho: 88),
                  MarcaSelo(tamanho: 88),
                ],
              ),
              rotulo('ÍCONES DAS PÁGINAS'),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _IconeFolha(IconePrincipal.liturgia, 'Liturgia'),
                  _IconeFolha(IconePrincipal.oracoes, 'Orações'),
                  _IconeFolha(IconePrincipal.biblia, 'Bíblia'),
                ],
              ),
              rotulo('MONOCROMÁTICA'),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MarcaSimbolo(
                    tamanho: 78,
                    corSol: MarcaCores.marfim,
                    corArco: MarcaCores.marfim,
                  ),
                  MarcaWordmarkVld(tamanho: 34),
                ],
              ),
              const Spacer(),
              const Text(
                'Verbum Logos Dabar: a Palavra em vitral — azul, '
                'dourado e vermelho, VLD no topo e por extenso na entrada.',
                style: TextStyle(
                  color: MarcaCores.marfim,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconeFolha extends StatelessWidget {
  const _IconeFolha(this.icone, this.nome);

  final IconePrincipal icone;
  final String nome;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFF171B2A),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: IconePrincipalDesenho(
              icone: icone,
              cor: MarcaCores.dourado,
              tamanho: 36,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          nome,
          style: const TextStyle(
            color: MarcaCores.marfim,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
