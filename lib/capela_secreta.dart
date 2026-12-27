/// Capela secreta (Cainã, 2026-12-27): toque duplo em
/// qualquer página abre a tela vermelha dos gestos; nela,
/// desenhar o sinal da cruz com o dedo abre uma capela
/// escondida: uma vela acesa no escuro, silêncio e uma
/// Palavra sorteada só para aquele momento. Sem botão e
/// sem menu: sai fazendo o sinal da cruz de novo (ou pelo
/// voltar do Android). É segredo: nada no app anuncia.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'biblia.dart';
import 'theme.dart';

/// Um traço do dedo: pontos na ordem e quando terminou.
class TracoSinal {
  const TracoSinal(this.pontos, this.fim);
  final List<Offset> pontos;
  final DateTime fim;
}

/// Reconhece o sinal da cruz em dois traços: primeiro o
/// vertical, do topo até embaixo; depois o horizontal, da
/// esquerda para a direita cruzando o vertical na parte de
/// cima. Exige traços grandes (mais da metade da tela) e
/// retos o bastante para não disparar numa rolagem comum:
/// rolar a página e depois passar para o lado só abre se os
/// dois gestos forem quase de ponta a ponta da tela.
class ReconhecedorSinalDaCruz {
  TracoSinal? _vertical;

  /// Alimenta um traço terminado; devolve `true` quando o
  /// sinal se completa (o horizontal depois do vertical).
  bool registrar(TracoSinal traco, Size tela) {
    if (tela.isEmpty || traco.pontos.length < 2) return false;
    if (_ehVertical(traco, tela)) {
      _vertical = traco;
      return false;
    }
    final vertical = _vertical;
    if (vertical == null) return false;
    // O horizontal tem de vir logo depois do vertical.
    if (traco.fim.difference(vertical.fim) >
        const Duration(milliseconds: 3500)) {
      _vertical = null;
      return false;
    }
    if (!_ehHorizontal(traco, tela)) return false;
    // Os dois traços se cruzam: o horizontal atravessa a
    // linha do vertical, e na altura dele.
    final xVertical = _mediaX(vertical.pontos);
    final yHorizontal = _mediaY(traco.pontos);
    final cruzaX =
        xVertical >= traco.pontos.first.dx && xVertical <= traco.pontos.last.dx;
    final cruzaY =
        yHorizontal >= vertical.pontos.first.dy &&
        yHorizontal <= vertical.pontos.last.dy;
    if (cruzaX && cruzaY) {
      _vertical = null;
      return true;
    }
    return false;
  }

  bool _ehVertical(TracoSinal traco, Size tela) {
    final inicio = traco.pontos.first;
    final fim = traco.pontos.last;
    final dy = fim.dy - inicio.dy;
    final dx = (fim.dx - inicio.dx).abs();
    if (dy < tela.height * .35) return false;
    if (inicio.dy > tela.height * .45) return false;
    if (fim.dy < tela.height * .55) return false;
    if (dx > tela.width * .22 || dx > dy * .45) return false;
    // Reto o bastante: nenhum ponto foge muito da linha.
    for (final p in traco.pontos) {
      final t = dy == 0 ? 0.0 : (p.dy - inicio.dy) / dy;
      final xLinha = inicio.dx + (fim.dx - inicio.dx) * t.clamp(0, 1);
      if ((p.dx - xLinha).abs() > tela.width * .18) return false;
    }
    return true;
  }

  bool _ehHorizontal(TracoSinal traco, Size tela) {
    final inicio = traco.pontos.first;
    final fim = traco.pontos.last;
    final dx = fim.dx - inicio.dx;
    final dy = (fim.dy - inicio.dy).abs();
    if (dx < tela.width * .35) return false;
    if (inicio.dx > tela.width * .45) return false;
    if (fim.dx < tela.width * .55) return false;
    // O braço da cruz fica na parte de cima da tela.
    final y = _mediaY(traco.pontos);
    if (y < tela.height * .06 || y > tela.height * .5) return false;
    if (dy > tela.height * .18 || dy > dx * .45) return false;
    for (final p in traco.pontos) {
      final t = dx == 0 ? 0.0 : (p.dx - inicio.dx) / dx;
      final yLinha = inicio.dy + (fim.dy - inicio.dy) * t.clamp(0, 1);
      if ((p.dy - yLinha).abs() > tela.height * .14) return false;
    }
    return true;
  }

  double _mediaX(List<Offset> pontos) =>
      pontos.fold(0.0, (s, p) => s + p.dx) / pontos.length;

  double _mediaY(List<Offset> pontos) =>
      pontos.fold(0.0, (s, p) => s + p.dy) / pontos.length;
}

/// Gestos secretos reconhecidos na tela vermelha. Por
/// enquanto só a cruz (abre a capela); outros gestos entram
/// aqui depois, cada um com a sua página.
enum GestoSecreto { cruz }

/// Escuta o toque duplo por cima de qualquer página sem
/// roubar gesto nenhum (só observa): dois toques rápidos e
/// perto um do outro chamam [aoToqueDuplo], que abre a tela
/// vermelha dos gestos secretos. Rolagem e arrastar não
/// contam como toque.
class ToqueDuploSecretoDetector extends StatefulWidget {
  const ToqueDuploSecretoDetector({
    super.key,
    required this.aoToqueDuplo,
    required this.child,
  });
  final VoidCallback aoToqueDuplo;
  final Widget child;

  @override
  State<ToqueDuploSecretoDetector> createState() =>
      _ToqueDuploSecretoDetectorState();
}

class _ToqueDuploSecretoDetectorState extends State<ToqueDuploSecretoDetector> {
  int? _ponteiro;
  Offset? _desceuEm;
  DateTime? _desceuQuando;
  Offset? _ultimoToqueEm;
  DateTime? _ultimoToqueQuando;

  void _desceu(PointerDownEvent e) {
    if (_ponteiro != null) return;
    _ponteiro = e.pointer;
    _desceuEm = e.position;
    _desceuQuando = DateTime.now();
  }

  void _subiu(PointerUpEvent e) {
    if (e.pointer != _ponteiro) return;
    _ponteiro = null;
    final desceuEm = _desceuEm;
    final desceuQuando = _desceuQuando;
    _desceuEm = null;
    _desceuQuando = null;
    if (desceuEm == null || desceuQuando == null) return;
    final agora = DateTime.now();
    // Toque de verdade: rápido e quase sem sair do lugar.
    if (agora.difference(desceuQuando) > const Duration(milliseconds: 300) ||
        (e.position - desceuEm).distance > 24) {
      _ultimoToqueEm = null;
      _ultimoToqueQuando = null;
      return;
    }
    final ultimoEm = _ultimoToqueEm;
    final ultimoQuando = _ultimoToqueQuando;
    if (ultimoEm != null &&
        ultimoQuando != null &&
        agora.difference(ultimoQuando) <= const Duration(milliseconds: 450) &&
        (e.position - ultimoEm).distance <= 90) {
      _ultimoToqueEm = null;
      _ultimoToqueQuando = null;
      widget.aoToqueDuplo();
      return;
    }
    _ultimoToqueEm = e.position;
    _ultimoToqueQuando = agora;
  }

  void _cancelou(PointerCancelEvent e) {
    if (e.pointer == _ponteiro) {
      _ponteiro = null;
      _desceuEm = null;
      _desceuQuando = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _desceu,
      onPointerUp: _subiu,
      onPointerCancel: _cancelou,
      child: widget.child,
    );
  }
}

/// A tela vermelha dos gestos secretos (Cainã, 2026-12-27):
/// toque duplo em qualquer página abre esta tela — só
/// vermelho forte e escuro, textura de pincelada bem
/// marcada, sem nada escrito e sem botão. O dedo vira
/// pincel: onde ele passa, a textura do fundo continua a
/// mesma, só muda a cor para dourado. Ao soltar o dedo,
/// espera um pouco (1,6 s) para
/// terminar de registrar o movimento; se o desenho for o
/// sinal da cruz, devolve [GestoSecreto.cruz] e quem chamou
/// abre a capela. Gesto não reconhecido apaga devagar, para
/// tentar de novo. Toque duplo ou voltar do Android fecha.
class TelaGestosSecretos extends StatefulWidget {
  const TelaGestosSecretos({super.key, this.tracosFixos});

  /// Só para print: traços já pintados ao abrir.
  final List<List<Offset>>? tracosFixos;

  @override
  State<TelaGestosSecretos> createState() => _TelaGestosSecretosState();
}

class _TelaGestosSecretosState extends State<TelaGestosSecretos> {
  final _reconhecedor = ReconhecedorSinalDaCruz();
  final _tracos = <List<Offset>>[];
  List<Offset>? _atual;
  Timer? _espera;
  double _opacidade = 1;
  bool _reconhecido = false;
  DateTime? _ultimoToqueQuando;
  Offset? _ultimoToqueEm;

  @override
  void initState() {
    super.initState();
    if (widget.tracosFixos != null) _tracos.addAll(widget.tracosFixos!);
  }

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  void _desceu(PointerDownEvent e) {
    if (_reconhecido || _atual != null) return;
    _espera?.cancel();
    setState(() {
      _opacidade = 1;
      _atual = [e.localPosition];
    });
  }

  void _moveu(PointerMoveEvent e) {
    final atual = _atual;
    if (atual == null) return;
    if ((e.localPosition - atual.last).distance < 3) return;
    setState(() => atual.add(e.localPosition));
  }

  void _subiu(PointerUpEvent e) {
    final atual = _atual;
    if (atual == null) return;
    _atual = null;
    atual.add(e.localPosition);
    // Toque duplo sem pintar fecha a tela vermelha.
    final comprimento = _comprimento(atual);
    if (comprimento < 24) {
      final agora = DateTime.now();
      final ultimo = _ultimoToqueQuando;
      if (ultimo != null &&
          agora.difference(ultimo) <= const Duration(milliseconds: 450) &&
          _ultimoToqueEm != null &&
          (e.localPosition - _ultimoToqueEm!).distance <= 90) {
        Navigator.of(context).pop();
        return;
      }
      _ultimoToqueQuando = agora;
      _ultimoToqueEm = e.localPosition;
      setState(() {});
      return;
    }
    _tracos.add(atual);
    final tela = MediaQuery.sizeOf(context);
    final completou = _reconhecedor.registrar(
      TracoSinal(atual, DateTime.now()),
      tela,
    );
    setState(() {});
    // Soltou o dedo: espera 1,6 s para terminar de registrar
    // o movimento antes de reconhecer/apagar.
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      if (completou) {
        _reconhecido = true;
        Navigator.of(context).pop(GestoSecreto.cruz);
      } else if (_tracos.length >= 2) {
        // Desenho terminado e não reconhecido: apaga devagar.
        setState(() => _opacidade = 0);
        Future<void>.delayed(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          setState(() {
            _tracos.clear();
            _opacidade = 1;
          });
        });
      }
      // Um traço só: fica esperando o próximo (ex.: o braço
      // horizontal da cruz) sem apagar.
    });
  }

  double _comprimento(List<Offset> pontos) {
    var total = 0.0;
    for (var i = 1; i < pontos.length; i++) {
      total += (pontos[i] - pontos[i - 1]).distance;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3D0202),
      body: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _desceu,
        onPointerMove: _moveu,
        onPointerUp: _subiu,
        onPointerCancel: (_) => setState(() => _atual = null),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Vermelho forte e escuro, pincelada bem marcada:
            // a textura impasto tingida de vermelho profundo.
            Image.asset(
              'assets/capas/impasto-clara-1.webp',
              fit: BoxFit.cover,
              color: const Color(0xFF7A0808),
              colorBlendMode: BlendMode.multiply,
            ),
            Opacity(
              opacity: .55,
              child: Image.asset(
                'assets/capas/impasto-escura-1.webp',
                fit: BoxFit.cover,
                color: const Color(0xFFB01212),
                colorBlendMode: BlendMode.overlay,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.1,
                  colors: [Color(0x00000000), Color(0x66000000)],
                  stops: [.55, 1],
                ),
              ),
            ),
            // O traço do dedo mantém a textura do fundo:
            // é a mesma pintura, nas mesmas imagens e na
            // mesma posição, recortada pelo caminho do dedo
            // e tingida só de dourado. Nada de tinta lisa
            // por cima — a pincelada do fundo atravessa o
            // traço sem mudar, só a cor muda. E o traço é
            // ouro resplandecente (Cainã, 2026-12-27): não
            // é só amarelo vivo, é iluminação — um halo de
            // luz dourada desfocado ao redor do traço,
            // clareando o vermelho em volta, por baixo do
            // núcleo texturizado para não apagar o relevo.
            AnimatedOpacity(
              opacity: _opacidade,
              duration: const Duration(milliseconds: 650),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ResplendorTracoPainter([..._tracos, ?_atual]),
                    ),
                  ),
                  ClipPath(
                    clipper: _RecorteTracoClipper([..._tracos, ?_atual]),
                    clipBehavior: Clip.antiAlias,
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.matrix(<double>[
                        1.55, 0, 0, 0, 74, //
                        0, 1.18, 0, 0, 34, //
                        0, 0, 0.55, 0, 2, //
                        0, 0, 0, 1, 0,
                      ]),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/capas/impasto-clara-1.webp',
                            fit: BoxFit.cover,
                            color: const Color(0xFFFFE94D),
                            colorBlendMode: BlendMode.multiply,
                          ),
                          Opacity(
                            opacity: .65,
                            child: Image.asset(
                              'assets/capas/impasto-escura-1.webp',
                              fit: BoxFit.cover,
                              color: const Color(0xFFFFF59D),
                              colorBlendMode: BlendMode.overlay,
                            ),
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment.center,
                                radius: 1.1,
                                colors: [Color(0x00000000), Color(0x33000000)],
                                stops: [.55, 1],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O resplendor do traço: halo de luz dourada ao redor do
/// caminho do dedo, em camadas desfocadas de fora para
/// dentro (clarão largo e fraco, depois mais perto e mais
/// forte), somando luz sobre o vermelho como iluminação de
/// verdade. Fica por baixo do núcleo texturizado, então a
/// pincelada do fundo continua visível dentro do traço; o
/// halo é só a luz que o ouro espalha em volta.
class _ResplendorTracoPainter extends CustomPainter {
  const _ResplendorTracoPainter(this.tracos);
  final List<List<Offset>> tracos;

  @override
  void paint(Canvas canvas, Size size) {
    // (largura, desfoque, cor) da camada mais externa à
    // mais interna, encostando na borda do traço. Luz
    // suave (Cainã, 2026-12-27: "quase, mas um pouco mais
    // suave"): opacidades baixas e desfoque maior, para o
    // resplendor espalhar como clarão, sem virar neon.
    const camadas = <(double, double, Color)>[
      (144, 78, Color(0x1EFF9E00)),
      (100, 50, Color(0x2EFFB300)),
      (66, 30, Color(0x3EFFC400)),
      (45, 16, Color(0x4FFFD740)),
      (34, 8, Color(0x59FFE082)),
    ];
    for (final bruto in tracos) {
      if (bruto.isEmpty) continue;
      final traco = _suavizarTraco(bruto);
      final caminho = Path()..moveTo(traco.first.dx, traco.first.dy);
      if (traco.length == 1) {
        caminho.lineTo(traco.first.dx + .1, traco.first.dy);
      }
      for (final ponto in traco.skip(1)) {
        caminho.lineTo(ponto.dx, ponto.dy);
      }
      for (final (largura, desfoque, cor) in camadas) {
        canvas.drawPath(
          caminho,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = largura
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = cor
            ..blendMode = BlendMode.plus
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, desfoque),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ResplendorTracoPainter old) => true;
}

/// Média móvel dos pontos: a borda do traço (e o halo)
/// ficam lisos, sem serrilha dos pontos crus do dedo.
List<Offset> _suavizarTraco(List<Offset> pontos) {
  var atuais = pontos;
  for (var passada = 0; passada < 2; passada++) {
    atuais = [
      for (var i = 0; i < atuais.length; i++)
        if (i == 0 || i == atuais.length - 1)
          atuais[i]
        else
          Offset(
            (atuais[i - 1].dx + atuais[i].dx * 2 + atuais[i + 1].dx) / 4,
            (atuais[i - 1].dy + atuais[i].dy * 2 + atuais[i + 1].dy) / 4,
          ),
    ];
  }
  return atuais;
}

/// Recorta a pintura dourada pelo caminho do dedo: cada
/// traço vira uma faixa grossa (contorno deslocado para os
/// dois lados da linha, pontas redondas). Dentro da faixa
/// aparece a mesma textura do fundo, só dourada.
class _RecorteTracoClipper extends CustomClipper<Path> {
  const _RecorteTracoClipper(this.tracos);
  final List<List<Offset>> tracos;

  @override
  Path getClip(Size size) {
    final recorte = Path();
    for (final bruto in tracos) {
      if (bruto.isEmpty) continue;
      final traco = _suavizarTraco(bruto);
      if (traco.length == 1) {
        recorte.addOval(Rect.fromCircle(center: traco.first, radius: 15));
        continue;
      }
      final esquerda = <Offset>[];
      final direita = <Offset>[];
      var percorrido = 0.0;
      for (var i = 0; i < traco.length; i++) {
        if (i > 0) percorrido += (traco[i] - traco[i - 1]).distance;
        final anterior = traco[math.max(0, i - 1)];
        final proximo = traco[math.min(traco.length - 1, i + 1)];
        final direcao = proximo - anterior;
        final norma = direcao.distance == 0 ? 1.0 : direcao.distance;
        final perpendicular = Offset(-direcao.dy / norma, direcao.dx / norma);
        // Largura de pincelada grossa, variando de leve.
        final meia = 15 + math.sin(percorrido / 90) * 1.5;
        esquerda.add(traco[i] + perpendicular * meia);
        direita.add(traco[i] - perpendicular * meia);
      }
      final faixa = Path()..moveTo(esquerda.first.dx, esquerda.first.dy);
      for (final ponto in esquerda.skip(1)) {
        faixa.lineTo(ponto.dx, ponto.dy);
      }
      // Ponta redonda do fim e do começo do traço.
      _ponta(faixa, traco.last, esquerda.last, direita.last);
      for (final ponto in direita.reversed) {
        faixa.lineTo(ponto.dx, ponto.dy);
      }
      _ponta(faixa, traco.first, direita.first, esquerda.first);
      faixa.close();
      recorte.addPath(faixa, Offset.zero);
    }
    return recorte;
  }

  void _ponta(Path faixa, Offset centro, Offset de, Offset ate) {
    final raio = (de - centro).distance;
    final inicio = math.atan2(de.dy - centro.dy, de.dx - centro.dx);
    final fim = math.atan2(ate.dy - centro.dy, ate.dx - centro.dx);
    var varredura = fim - inicio;
    while (varredura > math.pi) {
      varredura -= 2 * math.pi;
    }
    while (varredura < -math.pi) {
      varredura += 2 * math.pi;
    }
    // Semicírculo pelo lado de fora da ponta.
    if (varredura > 0) varredura -= 2 * math.pi;
    for (var i = 1; i <= 8; i++) {
      final angulo = inicio + varredura * i / 8;
      faixa.lineTo(
        centro.dx + math.cos(angulo) * raio,
        centro.dy + math.sin(angulo) * raio,
      );
    }
  }

  @override
  bool shouldReclip(_RecorteTracoClipper old) => true;
}

/// Referências da Palavra da capela: versículos de consolo,
/// luz e presença, lidos da Bíblia do próprio app (texto
/// real, nunca inventado). Sorteia um por entrada, sem
/// repetir o da entrada anterior.
const referenciasCapela = <(String, int, int)>[
  ('PSA', 23, 1),
  ('PSA', 27, 1),
  ('PSA', 42, 2),
  ('PSA', 62, 2),
  ('PSA', 94, 19),
  ('PSA', 118, 24),
  ('ISA', 41, 10),
  ('ISA', 40, 31),
  ('ISA', 49, 15),
  ('JER', 29, 11),
  ('JER', 31, 3),
  ('LAM', 3, 22),
  ('JHN', 1, 5),
  ('JHN', 8, 12),
  ('JHN', 14, 27),
  ('JHN', 15, 5),
  ('MAT', 11, 28),
  ('MAT', 28, 20),
  ('LUK', 1, 37),
  ('ROM', 8, 39),
  ('PHP', 4, 13),
  ('1PE', 5, 7),
  ('REV', 21, 4),
  ('PRO', 3, 5),
  ('DEU', 31, 8),
  ('JOS', 1, 9),
  ('ZEP', 3, 17),
  ('MIC', 6, 8),
  ('ECC', 3, 1),
  ('GEN', 28, 15),
  ('EXO', 14, 14),
  ('NUM', 6, 24),
  ('1KI', 19, 12),
  ('EZK', 36, 26),
  ('GAL', 2, 20),
  ('2TI', 1, 7),
  ('1JN', 4, 19),
  ('SIR', 2, 6),
  ('MRK', 10, 27),
];

int _ultimaPalavra = -1;

/// Sorteia o índice da Palavra desta entrada, diferente do
/// da entrada anterior.
int sortearPalavraCapela(math.Random sorteio) {
  var indice = sorteio.nextInt(referenciasCapela.length);
  if (indice == _ultimaPalavra) {
    indice = (indice + 1) % referenciasCapela.length;
  }
  _ultimaPalavra = indice;
  return indice;
}

/// A capela: escuro, uma vela acesa com a chama viva e a
/// Palavra do momento embaixo. Nada mais na tela.
class CapelaSecretaScreen extends StatefulWidget {
  const CapelaSecretaScreen({super.key, this.versiculoFixo});

  /// Só para print/teste: fixa a Palavra mostrada.
  final Versiculo? versiculoFixo;

  @override
  State<CapelaSecretaScreen> createState() => _CapelaSecretaScreenState();
}

class _CapelaSecretaScreenState extends State<CapelaSecretaScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _chama;
  late final Future<Versiculo?> _palavra;

  @override
  void initState() {
    super.initState();
    _chama = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
    _palavra = _sortear();
  }

  Future<Versiculo?> _sortear() async {
    if (widget.versiculoFixo != null) return widget.versiculoFixo;
    final biblia = await Biblia.carregar();
    final (codigo, capitulo, numero) =
        referenciasCapela[sortearPalavraCapela(math.Random())];
    return biblia.versiculo(codigo, capitulo, numero);
  }

  @override
  void dispose() {
    _chama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07090F),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // A vela faz parte da pintura de fundo (impasto
          // gerado, uma coisa só): nada desenhado por cima.
          Image.asset(
            'assets/capas/capela-vela.webp',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          // A tela inteira pulsa com a luz da vela: clarão
          // quente centrado na chama pintada (terço superior),
          // expandindo e recolhendo devagar, como respiração.
          AnimatedBuilder(
            animation: _chama,
            builder: (context, _) {
              final pulso = Curves.easeInOut.transform(_chama.value);
              return IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -.34),
                      radius: 1.05 + .3 * pulso,
                      colors: [
                        const Color(0xFFFFB81F)
                            .withValues(alpha: .03 + .08 * pulso),
                        const Color(0xFFFF8A2A)
                            .withValues(alpha: .01 + .035 * pulso),
                        Colors.transparent,
                      ],
                      stops: const [0, .45, 1],
                    ),
                  ),
                ),
              );
            },
          ),
          // Escurece só a base, para a Palavra ler sobre a tinta.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0x8C05060A)],
                stops: [.55, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(36, 24, 36, 28),
              child: Column(
                children: [
                  const Spacer(flex: 7),
                  FutureBuilder<Versiculo?>(
                    future: _palavra,
                    builder: (context, snap) {
                      final versiculo = snap.data;
                      if (versiculo == null) {
                        return const SizedBox(height: 120);
                      }
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 1600),
                        curve: Curves.easeOut,
                        builder: (context, t, child) =>
                            Opacity(opacity: t, child: child),
                        child: Column(
                          children: [
                            Text(
                              '“${versiculo.texto.trim()}”',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'ShemaSerif',
                                fontSize: 21,
                                height: 1.45,
                                color: ShemaColors.creme,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              versiculo.referencia,
                              style: const TextStyle(
                                fontSize: 13,
                                letterSpacing: 2.2,
                                color: ShemaColors.dourado,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Spacer(flex: 2),
                  const Text(
                    '†',
                    style: TextStyle(fontSize: 15, color: Color(0x59FFF3DC)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
