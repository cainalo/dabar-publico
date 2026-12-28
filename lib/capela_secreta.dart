/// Capela secreta (Cainã, 2026-12-27): toque duplo em
/// qualquer página abre a tela vermelha dos gestos; nela,
/// desenhar o sinal da cruz com o dedo abre uma capela
/// escondida: uma vela acesa no escuro, silêncio e uma
/// Palavra sorteada só para aquele momento. Sem botão e
/// sem menu: sair só com toque duplo (voltar do Android
/// bloqueado). É segredo: nada no app anuncia.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:audioplayers/audioplayers.dart';

import 'biblia.dart';
import 'sound.dart';
import 'theme.dart';

/// Um traço do dedo: pontos na ordem e quando terminou.
class TracoSinal {
  const TracoSinal(this.pontos, this.fim);
  final List<Offset> pontos;
  final DateTime fim;
}

/// Reconhece o sinal da cruz em dois traços (Cainã,
/// 2026-12-27, flexibilizado): pode ser pequeno, em
/// qualquer lugar da tela, levemente torto, e em qualquer
/// ordem — um traço mais vertical e um mais horizontal que
/// se cruzem, com o braço cruzando a metade de cima do
/// vertical (não no pé, senão vira T de cabeça para baixo).
/// Antes exigia traços de ponta a ponta da tela e quase
/// perfeitos; na tela vermelha só se desenha gesto, então
/// dá para ser generoso sem disparar por engano.
class ReconhecedorSinalDaCruz {
  TracoSinal? _primeiro;
  void reiniciar() => _primeiro = null;

  bool registrar(TracoSinal traco, Size tela) {
    if (tela.isEmpty || traco.pontos.length < 2) return false;
    final primeiro = _primeiro;
    if (primeiro == null ||
        traco.fim.difference(primeiro.fim) >
            const Duration(milliseconds: 6000)) {
      _primeiro = traco;
      return false;
    }
    if (_formaCruz(primeiro, traco)) {
      _primeiro = null;
      return true;
    }
    // Não formou: o traço novo vira o começo da próxima
    // tentativa (ex.: refez o vertical depois de errar).
    _primeiro = traco;
    return false;
  }

  bool _formaCruz(TracoSinal a, TracoSinal b) {
    // Um é o vertical, o outro o horizontal, em qualquer ordem.
    final (vertical, horizontal) = _inclinacao(a) <= _inclinacao(b)
        ? (a, b)
        : (b, a);
    final v = _extremos(vertical);
    final h = _extremos(horizontal);
    // Tamanho mínimo: cruz pequena vale, rabisco não.
    if (v.altura < 56 || h.largura < 48) return false;
    // Vertical de verdade (aceita torto até ~35°) e
    // horizontal de verdade (idem).
    if (v.largura > v.altura * .45) return false;
    if (h.altura > h.largura * .45) return false;
    // Gesto puro, sem rabisco: cada traço quase reto,
    // sem voltar sobre si nem fazer curva/laço.
    if (!_tracoPuro(vertical) || !_tracoPuro(horizontal)) return false;
    // Cruzam: o horizontal atravessa a faixa do vertical e
    // a altura dele cai dentro do vertical, na metade de
    // cima (com folga de 20% para o torto).
    final yBraco = (h.topo + h.base) / 2;
    final xVertical = (v.esquerda + v.direita) / 2;
    if (xVertical < h.esquerda - 12 || xVertical > h.direita + 12) {
      return false;
    }
    final posicao = (yBraco - v.topo) / v.altura;
    return posicao > .12 && posicao < .62;
  }

  bool _tracoPuro(TracoSinal traco) {
    final pontos = traco.pontos;
    final corda = (pontos.last - pontos.first).distance;
    if (corda < 40) return false;
    var caminho = 0.0;
    for (var i = 1; i < pontos.length; i++) {
      caminho += (pontos[i] - pontos[i - 1]).distance;
    }
    // Rabisco/curva anda muito mais que a linha entre pontas.
    if (caminho > corda * 1.18) return false;
    // Desvio lateral da reta das pontas pequeno.
    final direcao = (pontos.last - pontos.first) / corda;
    for (final ponto in pontos) {
      final rel = ponto - pontos.first;
      final lateral = (rel.dx * direcao.dy - rel.dy * direcao.dx).abs();
      if (lateral > corda * .14 + 8) return false;
    }
    return true;
  }

  double _inclinacao(TracoSinal traco) {
    final e = _extremos(traco);
    return e.altura == 0 ? 99 : e.largura / e.altura;
  }

  ({
    double esquerda,
    double direita,
    double topo,
    double base,
    double largura,
    double altura,
  })
  _extremos(TracoSinal traco) {
    var esquerda = traco.pontos.first.dx, direita = esquerda;
    var topo = traco.pontos.first.dy, base = topo;
    for (final p in traco.pontos) {
      esquerda = math.min(esquerda, p.dx);
      direita = math.max(direita, p.dx);
      topo = math.min(topo, p.dy);
      base = math.max(base, p.dy);
    }
    return (
      esquerda: esquerda,
      direita: direita,
      topo: topo,
      base: base,
      largura: direita - esquerda,
      altura: base - topo,
    );
  }
}

/// Gestos secretos reconhecidos na tela vermelha: cruz
/// (Capela), círculo (Adoração), arco em C (Getsêmani),
/// triângulo (Cenáculo) e peixe (Túmulo vazio).
enum GestoSecreto { cruz, circulo, triangulo, arco, peixe }

/// Forma pura de um traço só, sem rabisco: círculo fechado
/// (Adoração), triângulo (Cenáculo), arco em C (Getsêmani)
/// e peixe/ictis (túmulo vazio). Curva torta, laço ou traço
/// repetido não reconhece.
GestoSecreto? reconhecerFormaPura(List<Offset> pontos) {
  if (pontos.length < 12) return null;
  var esq = pontos.first.dx, dir = esq, topo = pontos.first.dy, base = topo;
  var caminho = 0.0;
  for (var i = 0; i < pontos.length; i++) {
    final q = pontos[i];
    esq = math.min(esq, q.dx);
    dir = math.max(dir, q.dx);
    topo = math.min(topo, q.dy);
    base = math.max(base, q.dy);
    if (i > 0) caminho += (q - pontos[i - 1]).distance;
  }
  final largura = dir - esq, altura = base - topo;
  if (largura < 70 || altura < 55) return null;
  final diag = math.sqrt(largura * largura + altura * altura);
  final fechamento = (pontos.last - pontos.first).distance / diag;
  final centro = Offset((esq + dir) / 2, (topo + base) / 2);
  // Cantos fortes em pontos simplificados.
  final passo = math.max(1, pontos.length ~/ 36);
  final simples = [for (var i = 0; i < pontos.length; i += passo) pontos[i]];
  var cantos = 0;
  for (var i = 1; i < simples.length - 1; i++) {
    final a = simples[i] - simples[i - 1];
    final b = simples[i + 1] - simples[i];
    if (a.distance < 4 || b.distance < 4) continue;
    final cos = (a.dx * b.dx + a.dy * b.dy) / (a.distance * b.distance);
    if (cos < .78) cantos++;
  }
  final razao = caminho / diag;
  if (fechamento < .20 && razao > 1.55 && razao < 2.65) {
    // Círculo antes do triângulo: círculo tremido com quinas
    // do dedo continua círculo pelo desvio radial baixo.
    final aspecto = largura / altura;
    // Coração (largo, desvio radial maior) NÃO é
      // círculo: não reconhece e apaga (Cainã, 2026-12-28).
      if (aspecto > .78 && aspecto < 1.25) {
      var soma = 0.0, soma2 = 0.0;
      for (final q in pontos) {
        final r = (q - centro).distance;
        soma += r;
        soma2 += r * r;
      }
      final media = soma / pontos.length;
      final desvio = math.sqrt(
        math.max(0, soma2 / pontos.length - media * media),
      );
      if (media > 0 && desvio / media < .13) return GestoSecreto.circulo;
    }
    // Peixe: lente larga com as duas pontas, não qualquer
    // forma larga (triângulo largo continua triângulo).
    if (largura > altura * 1.45 && cantos >= 1) return GestoSecreto.peixe;
    if (cantos >= 2 && cantos <= 6) return GestoSecreto.triangulo;
    return null;
  }
  // Arco em C: aberto à direita, cobertura angular ampla.
  if (fechamento > .30 && fechamento < .95 && razao > 1.15 && razao < 2.1) {
    final angulos =
        pontos
            .map((q) => math.atan2(q.dy - centro.dy, q.dx - centro.dx))
            .toList()
          ..sort();
    var maiorFalha = 0.0;
    for (var i = 1; i < angulos.length; i++) {
      maiorFalha = math.max(maiorFalha, angulos[i] - angulos[i - 1]);
    }
    maiorFalha = math.max(
      maiorFalha,
      angulos.first + 2 * math.pi - angulos.last,
    );
    final cobertura = 2 * math.pi - maiorFalha;
    if (cobertura > 3.7 &&
        cobertura < 5.6 &&
        pontos.first.dx > centro.dx &&
        pontos.last.dx > centro.dx) {
      return GestoSecreto.arco;
    }
  }
  return null;
}

/// Zonas onde o toque duplo tem outro dono (post do feed:
/// duplo toque curte). Fora delas, o toque duplo continua
/// abrindo a tela vermelha secreta (Cainã, 2026-12-28).
class ZonasSemToqueSecreto {
  static final _chaves = <GlobalKey>{};
  static void registrar(GlobalKey chave) => _chaves.add(chave);
  static void remover(GlobalKey chave) => _chaves.remove(chave);
  static bool contem(Offset ponto) {
    for (final chave in _chaves) {
      final caixa = chave.currentContext?.findRenderObject();
      if (caixa is RenderBox && caixa.hasSize && caixa.attached) {
        final origem = caixa.localToGlobal(Offset.zero);
        if ((origem & caixa.size).contains(ponto)) return true;
      }
    }
    return false;
  }
}

/// Escuta o toque duplo por cima de qualquer página
/// (Cainã, 2026-12-28): o clique simples de baixo ESPERA
/// o delayzinho do reconhecimento — se vier o segundo
/// toque, abre a tela vermelha secreta sem a página de
/// baixo ter trocado/clicado em nada antes (ex.: na
/// Liturgia, o primeiro toque não entra na leitura).
/// Se não vier, o clique simples acontece normalmente,
/// só um fio depois. É o comportamento da arena de
/// gestos do Flutter com onTap+onDoubleTap por cima:
/// o toque de baixo só vence quando o duplo expira.
/// Rolagem e arrastar vencem os dois e não contam.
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
  Offset? _posicaoDuplo;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      // onTap vazio é o que segura o clique de baixo até
      // saber se é duplo; sem ele, o primeiro toque
      // disparava na página antes da tela vermelha.
      onTap: () {},
      onDoubleTapDown: (d) => _posicaoDuplo = d.globalPosition,
      onDoubleTap: () {
        final posicao = _posicaoDuplo;
        _posicaoDuplo = null;
        // Duplo toque dentro de post do feed é curtida,
        // não segredo.
        if (posicao != null && ZonasSemToqueSecreto.contem(posicao)) return;
        widget.aoToqueDuplo();
      },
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
/// espera um pouco (~1,5 s) para
/// terminar de registrar o movimento; se o desenho for o
/// sinal da cruz, devolve [GestoSecreto.cruz] e quem chamou
/// abre a capela. Gesto não reconhecido apaga devagar, para
/// tentar de novo. Toque duplo ou voltar do Android fecha.
class TelaGestosSecretos extends StatefulWidget {
  const TelaGestosSecretos({
    super.key,
    this.tracosFixos,
    this.aoCruz,
    this.aoGesto,
  });

  /// Cruz reconhecida: quem chamou troca a tela vermelha
  /// direto pela capela (pushReplacement com fade entre as
  /// duas), sem sair para a página de baixo e piscar o
  /// fundo branco no meio (Cainã, 2026-12-27). Sem o
  /// callback, devolve [GestoSecreto.cruz] no pop.
  final VoidCallback? aoCruz;
  final void Function(GestoSecreto)? aoGesto;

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
  int _geracaoApagar = 0;
  GestoSecreto? _ultimoGesto;
  double _opacidade = 1;
  bool _reconhecido = false;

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
    _geracaoApagar++;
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
    final comprimento = _comprimento(atual);
    if (comprimento < 24) {
      // Toque curto não cancela o reconhecimento em curso:
      // reagenda a espera se já havia traço desenhado.
      setState(() {});
      if (_tracos.isNotEmpty) _agendarReconhecimento(null, null, 0);
      return;
    }
    // Cruz pura: terceiro traço/rabisco invalida a tentativa.
    final extra = _tracos.length >= 2;
    if (extra) _reconhecedor.reiniciar();
    _tracos.add(atual);
    final tela = MediaQuery.sizeOf(context);
    final forma = _tracos.length == 1 ? reconhecerFormaPura(atual) : null;
    final completou =
        !extra &&
        _reconhecedor.registrar(TracoSinal(atual, DateTime.now()), tela);
    final gesto = completou ? GestoSecreto.cruz : forma;
    _ultimoGesto = gesto;
    setState(() {});
    _agendarReconhecimento(gesto, forma, comprimento);
  }

  // Soltou o dedo: espera ~1,5 s para ver se continua
  // desenhando (Cainã, 2026-12-28). Continuou, a espera
  // recomeça. Não continuou: gesto reconhecido abre a
  // tela; não reconhecido APAGA o desenho e volta à
  // vermelha limpa — nunca acumula risco sobre risco.
  // Vale para qualquer desenho, inclusive um traço só
  // (ex.: coração, ou o vertical da cruz sem o braço).
  void _agendarReconhecimento(
    GestoSecreto? gesto,
    GestoSecreto? forma,
    double comprimento,
  ) {
    _espera?.cancel();
    final geracao = ++_geracaoApagar;
    _espera = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      // Toque curto reagendou sem gesto: reavalia os traços.
      final gestoFinal = gesto ?? _ultimoGesto;
      if (gestoFinal != null) {
        _reconhecido = true;
        if (widget.aoGesto != null) {
          widget.aoGesto!(gestoFinal);
        } else if (gestoFinal == GestoSecreto.cruz && widget.aoCruz != null) {
          widget.aoCruz!();
        } else {
          Navigator.of(context).pop(gestoFinal);
        }
        return;
      }
      // Não reconhecido: apaga devagar e limpa tudo,
      // inclusive o reconhecedor, para o próximo gesto
      // começar do zero. Geração nova (desenhou de novo
      // durante o apagar) cancela a limpeza.
      setState(() => _opacidade = 0);
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (!mounted || geracao != _geracaoApagar) return;
        _reconhecedor.reiniciar();
        _ultimoGesto = null;
        setState(() {
          _tracos.clear();
          _opacidade = 1;
        });
      });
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
    return PopScope(
      canPop: false,
      child: Scaffold(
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
                                  colors: [
                                    Color(0x00000000),
                                    Color(0x33000000),
                                  ],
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
  const CapelaSecretaScreen({
    super.key,
    this.versiculoFixo,
    this.arte = 'assets/capas/capela-vela.webp',
    this.faixaInicial = 0,
  });
  final String arte;
  final int faixaInicial;

  /// Só para print/teste: fixa a Palavra mostrada.
  final Versiculo? versiculoFixo;

  @override
  State<CapelaSecretaScreen> createState() => _CapelaSecretaScreenState();
}

class _CapelaSecretaScreenState extends State<CapelaSecretaScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _chama;
  late final Future<Versiculo?> _palavra;
  AudioPlayer? _musica;
  late int _faixa;
  double _intensidadePulso = 1;
  Timer? _esperaToqueVela;
  static const _faixas = [
    'audio/capela-classica-1.ogg',
    'audio/capela-classica-2.ogg',
    'audio/capela-classica-3.ogg',
  ];

  @override
  void initState() {
    super.initState();
    _chama = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
    _faixa = widget.faixaInicial % _faixas.length;
    _palavra = _sortear();
    unawaited(_tocarMusica());
  }

  Future<void> _tocarMusica() async {
    if (!ShemaSom.instancia.ligado || ShemaSom.instancia.aoTocarTeste != null) {
      return;
    }
    try {
      await ShemaSom.instancia.pararTrilha();
      _musica ??= AudioPlayer();
      await _musica!.setReleaseMode(ReleaseMode.loop);
      await _musica!.setVolume(.24);
      await _musica!.play(AssetSource(_faixas[_faixa]));
    } catch (_) {}
  }

  void _tocarVela() {
    // Toque simples espera um fio: se vier o segundo toque
    // (saída só por toque duplo), não troca música/pulso.
    if (_esperaToqueVela?.isActive ?? false) {
      _esperaToqueVela!.cancel();
      return;
    }
    _esperaToqueVela = Timer(const Duration(milliseconds: 280), () {
      if (!mounted) return;
      setState(() {
        _faixa = (_faixa + 1) % _faixas.length;
        _intensidadePulso = _intensidadePulso >= 2.4
            ? 1
            : _intensidadePulso + .7;
      });
      unawaited(_tocarMusica());
    });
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
    _esperaToqueVela?.cancel();
    unawaited(_musica?.dispose() ?? Future<void>.value());
    unawaited(ShemaSom.instancia.trilhaHome());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF07090F),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // A vela faz parte da pintura de fundo (impasto
            // gerado, uma coisa só): nada desenhado por cima.
            Image.asset(
              widget.arte,
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
            // Tocar na vela troca a música clássica e
            // fortalece a pulsação da luz.
            Positioned(
              left: MediaQuery.sizeOf(context).width * .24,
              right: MediaQuery.sizeOf(context).width * .24,
              top: MediaQuery.sizeOf(context).height * .10,
              height: MediaQuery.sizeOf(context).height * .46,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _tocarVela,
                child: const SizedBox.expand(),
              ),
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
                        radius: 1.05 + .3 * pulso * _intensidadePulso,
                        colors: [
                          const Color(0xFFFFB81F).withValues(
                            alpha: (.03 + .08 * pulso * _intensidadePulso)
                                .clamp(0, .32),
                          ),
                          const Color(0xFFFF8A2A).withValues(
                            alpha: (.01 + .035 * pulso * _intensidadePulso)
                                .clamp(0, .16),
                          ),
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
      ),
    );
  }
}
