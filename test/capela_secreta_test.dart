// Gestos secretos: toque duplo abre a tela vermelha; nela,
// desenhar a cruz (vertical, depois horizontal) e esperar
// reconhece e abre a capela. Rolagem comum não abre.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/capela_secreta.dart';
import 'package:dabar/sound.dart';

TracoSinal traco(Offset de, Offset ate, DateTime fim) => TracoSinal([
  for (var i = 0; i <= 10; i++) Offset.lerp(de, ate, i / 10)!,
], fim);

void main() {
  const tela = Size(390, 844);
  final agora = DateTime(2026, 12, 27, 3, 45);

  test('vertical grande + horizontal cruzando completa o sinal', () {
    final r = ReconhecedorSinalDaCruz();
    expect(
      r.registrar(
        traco(const Offset(195, 40), const Offset(200, 760), agora),
        tela,
      ),
      isFalse,
    );
    expect(
      r.registrar(
        traco(
          const Offset(30, 250),
          const Offset(360, 255),
          agora.add(const Duration(seconds: 1)),
        ),
        tela,
      ),
      isTrue,
    );
  });

  test('horizontal sozinho e cruz deformada não abrem', () {
    final r = ReconhecedorSinalDaCruz();
    // Horizontal sozinho não abre; vira começo de tentativa
    // e o próximo traço que não cruza também não.
    expect(
      r.registrar(
        traco(const Offset(30, 250), const Offset(360, 250), agora),
        tela,
      ),
      isFalse,
    );
    expect(
      r.registrar(
        traco(
          const Offset(30, 600),
          const Offset(360, 600),
          agora.add(const Duration(seconds: 1)),
        ),
        tela,
      ),
      isFalse,
    );
    // Vertical grande mas horizontal baixo demais (não é cruz).
    expect(
      r.registrar(
        traco(const Offset(195, 40), const Offset(195, 760), agora),
        tela,
      ),
      isFalse,
    );
    expect(
      r.registrar(
        traco(
          const Offset(30, 700),
          const Offset(360, 700),
          agora.add(const Duration(seconds: 1)),
        ),
        tela,
      ),
      isFalse,
    );
    // Horizontal que não cruza a linha do vertical.
    final r2 = ReconhecedorSinalDaCruz();
    r2.registrar(
      traco(const Offset(60, 40), const Offset(60, 760), agora),
      tela,
    );
    expect(
      r2.registrar(
        traco(
          const Offset(150, 250),
          const Offset(380, 250),
          agora.add(const Duration(seconds: 1)),
        ),
        tela,
      ),
      isFalse,
    );
    // Demorou demais entre um traço e outro.
    final r3 = ReconhecedorSinalDaCruz();
    r3.registrar(
      traco(const Offset(195, 40), const Offset(195, 760), agora),
      tela,
    );
    expect(
      r3.registrar(
        traco(
          const Offset(30, 250),
          const Offset(360, 250),
          agora.add(const Duration(seconds: 9)),
        ),
        tela,
      ),
      isFalse,
    );
  });

  test('cruz pequena e torta, em qualquer lugar, reconhece', () {
    final r = ReconhecedorSinalDaCruz();
    // Vertical pequeno e inclinado, canto inferior esquerdo.
    expect(
      r.registrar(
        traco(const Offset(80, 620), const Offset(105, 745), agora),
        tela,
      ),
      isFalse,
    );
    // Braço curto e torto cruzando a parte de cima.
    expect(
      r.registrar(
        traco(
          const Offset(45, 675),
          const Offset(145, 655),
          agora.add(const Duration(seconds: 1)),
        ),
        tela,
      ),
      isTrue,
    );
    // Ordem trocada também vale.
    final r2 = ReconhecedorSinalDaCruz();
    r2.registrar(
      traco(const Offset(240, 200), const Offset(340, 185), agora),
      tela,
    );
    expect(
      r2.registrar(
        traco(
          const Offset(295, 150),
          const Offset(285, 300),
          agora.add(const Duration(seconds: 1)),
        ),
        tela,
      ),
      isTrue,
    );
    // Rabisco pequeno demais não.
    final r3 = ReconhecedorSinalDaCruz();
    r3.registrar(
      traco(const Offset(100, 100), const Offset(102, 130), agora),
      tela,
    );
    expect(
      r3.registrar(
        traco(
          const Offset(85, 110),
          const Offset(120, 110),
          agora.add(const Duration(seconds: 1)),
        ),
        tela,
      ),
      isFalse,
    );
  });

  test('cruz com rabisco/curva não reconhece', () {
    final r = ReconhecedorSinalDaCruz();
    final curva = TracoSinal([
      for (var i = 0; i <= 20; i++)
        Offset(195 + 70 * math.sin(i / 20 * math.pi * 2), 100 + i * 20),
    ], agora);
    r.registrar(curva, tela);
    expect(
      r.registrar(
        traco(
          const Offset(80, 220),
          const Offset(310, 220),
          agora.add(const Duration(seconds: 1)),
        ),
        tela,
      ),
      isFalse,
    );
  });

  test('formas puras novas reconhecem, rabisco não', () {
    List<Offset> circulo() => [
      for (var i = 0; i <= 40; i++)
        Offset(
          195 + 90 * math.cos(i / 40 * 2 * math.pi),
          400 + 90 * math.sin(i / 40 * 2 * math.pi),
        ),
    ];
    expect(reconhecerFormaPura(circulo()), GestoSecreto.circulo);
    final triangulo = <Offset>[];
    const vertices = [
      Offset(195, 250),
      Offset(90, 450),
      Offset(300, 450),
      Offset(195, 250),
    ];
    for (var v = 0; v < 3; v++) {
      for (var i = 0; i < 16; i++) {
        triangulo.add(Offset.lerp(vertices[v], vertices[v + 1], i / 16)!);
      }
    }
    expect(reconhecerFormaPura(triangulo), GestoSecreto.triangulo);
    final arco = [
      for (var i = 0; i <= 36; i++)
        Offset(
          195 + 95 * math.cos(.7 + i / 36 * (2 * math.pi - 1.4)),
          400 + 95 * math.sin(.7 + i / 36 * (2 * math.pi - 1.4)),
        ),
    ];
    expect(reconhecerFormaPura(arco), GestoSecreto.arco);
    final peixe = <Offset>[
      for (var i = 0; i <= 20; i++)
        Offset(70 + i * 12.5, 400 - 70 * math.sin(i / 20 * math.pi)),
      for (var i = 1; i <= 20; i++)
        Offset(320 - i * 12.5, 400 + 70 * math.sin(i / 20 * math.pi)),
    ];
    expect(reconhecerFormaPura(peixe), GestoSecreto.peixe);
    expect(
      reconhecerFormaPura([
        for (var i = 0; i < 30; i++) Offset(80 + i * 8, 400 + 70 * math.sin(i)),
      ]),
      isNull,
    );
    // Coração não é círculo nem gesto nenhum.
    expect(
      reconhecerFormaPura([
        for (var i = 0; i <= 24; i++)
          Offset(
            195 + 80 * math.sin(i / 24 * 2 * math.pi),
            400 -
                60 * math.cos(i / 24 * 2 * math.pi) +
                25 * math.cos(i / 24 * 2 * math.pi) *
                    math.cos(i / 24 * 2 * math.pi),
          ),
      ]),
      isNull,
    );
  });

  test('Palavra sorteada não repete a anterior', () {
    final sorteio = math.Random(7);
    var anterior = -1;
    for (var i = 0; i < 60; i++) {
      final indice = sortearPalavraCapela(sorteio);
      expect(indice, isNot(anterior));
      expect(indice, inInclusiveRange(0, referenciasCapela.length - 1));
      anterior = indice;
    }
  });

  testWidgets('toque duplo chama; rolagem não', (tester) async {
    var toques = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ToqueDuploSecretoDetector(
          aoToqueDuplo: () => toques++,
          child: const Scaffold(body: SizedBox.expand()),
        ),
      ),
    );
    await tester.tapAt(const Offset(195, 400));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tapAt(const Offset(200, 405));
    await tester.pump();
    expect(toques, 1);
    // Arrastar duas vezes não é toque duplo.
    await tester.dragFrom(const Offset(195, 600), const Offset(0, -300));
    await tester.dragFrom(const Offset(195, 600), const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 400));
    expect(toques, 1);
  });

  testWidgets('tela vermelha: cruz pintada reconhece após a espera', (
    tester,
  ) async {
    GestoSecreto? gesto;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: GestureDetector(
                onTap: () async {
                  gesto = await Navigator.of(context).push<GestoSecreto>(
                    MaterialPageRoute(
                      builder: (_) => const TelaGestosSecretos(),
                    ),
                  );
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final tamanho = tester.getSize(find.byType(TelaGestosSecretos));
    await tester.dragFrom(
      Offset(tamanho.width / 2, 60),
      Offset(0, tamanho.height * .75),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.dragFrom(
      Offset(40, tamanho.height * .3),
      Offset(tamanho.width * .8, 0),
    );
    await tester.pump(const Duration(milliseconds: 800));
    // Ainda esperando registrar: não abriu.
    expect(gesto, isNull);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(gesto, GestoSecreto.cruz);
  });


  testWidgets('duplo toque não dispara o clique de baixo antes', (
    tester,
  ) async {
    var cliques = 0, duplos = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ToqueDuploSecretoDetector(
          aoToqueDuplo: () => duplos++,
          child: Scaffold(
            body: Center(
              child: GestureDetector(
                onTap: () => cliques++,
                child: const Text('leitura'),
              ),
            ),
          ),
        ),
      ),
    );
    // Clique simples: espera o delayzinho e só então clica.
    await tester.tap(find.text('leitura'));
    await tester.pump();
    expect(cliques, 0, reason: 'segurando para saber se é duplo');
    await tester.pump(const Duration(milliseconds: 400));
    expect(cliques, 1);
    expect(duplos, 0);
    // Duplo toque no botão: abre o segredo SEM clicar nele.
    await tester.tap(find.text('leitura'));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.text('leitura'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(duplos, 1);
    expect(cliques, 1, reason: 'página de baixo não trocou/clicou');
  });

  testWidgets('desenho não reconhecido apaga e não acumula', (tester) async {
    GestoSecreto? gesto;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: GestureDetector(
                onTap: () async {
                  gesto = await Navigator.of(context).push<GestoSecreto>(
                    MaterialPageRoute(
                      builder: (_) => const TelaGestosSecretos(),
                    ),
                  );
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final tamanho = tester.getSize(find.byType(TelaGestosSecretos));
    // Coração: não é gesto reconhecido.
    final coracao = await tester.startGesture(
      Offset(tamanho.width / 2, tamanho.height * .35),
    );
    for (var i = 1; i <= 24; i++) {
      final t = i / 24 * 2 * math.pi;
      await coracao.moveTo(
        Offset(
          tamanho.width / 2 + 80 * math.sin(t),
          tamanho.height * .42 -
              60 * math.cos(t) +
              25 * math.cos(t) * math.cos(t),
        ),
      );
    }
    await coracao.up();
    await tester.pump(const Duration(milliseconds: 1000));
    // Ainda dentro da espera de ~1,5 s: desenho visível.
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      1,
    );
    await tester.pump(const Duration(milliseconds: 700));
    // Passou a espera sem continuar: apagando.
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      0,
    );
    await tester.pump(const Duration(milliseconds: 900));
    expect(gesto, isNull);
    // Vermelha limpa: a cruz agora reconhece (se o coração
    // tivesse acumulado, o traço extra invalidaria).
    await tester.dragFrom(
      Offset(tamanho.width / 2, 60),
      Offset(0, tamanho.height * .75),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.dragFrom(
      Offset(40, tamanho.height * .3),
      Offset(tamanho.width * .8, 0),
    );
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();
    expect(gesto, GestoSecreto.cruz);
  });

  testWidgets('capela mostra a Palavra, sem botão nem menu', (tester) async {
    ShemaSom.instancia.aoTocarTeste = (_) {};
    addTearDown(() => ShemaSom.instancia.aoTocarTeste = null);
    await tester.pumpWidget(
      const MaterialApp(
        home: CapelaSecretaScreen(
          versiculoFixo: Versiculo(
            1,
            5,
            'A luz brilha nas trevas, e as trevas não a venceram.',
            livroCodigo: 'JHN',
            livroNome: 'João',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('A luz brilha nas trevas'), findsOneWidget);
    expect(find.text('João 1,5'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isFalse);
    // Tocar na vela troca música/pulsação sem sair nem quebrar.
    await tester.tapAt(const Offset(195, 260));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('A luz brilha nas trevas'), findsOneWidget);
  });
}
