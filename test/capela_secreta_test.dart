// Gestos secretos: toque duplo abre a tela vermelha; nela,
// desenhar a cruz (vertical, depois horizontal) e esperar
// reconhece e abre a capela. Rolagem comum não abre.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/capela_secreta.dart';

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

  test('rolagem comum e horizontal sozinho não abrem', () {
    final r = ReconhecedorSinalDaCruz();
    // Rolar a página: vertical curto, do meio para cima.
    expect(
      r.registrar(
        traco(const Offset(195, 600), const Offset(195, 250), agora),
        tela,
      ),
      isFalse,
    );
    // Passar para o lado sem o vertical antes: nada.
    expect(
      r.registrar(
        traco(
          const Offset(30, 250),
          const Offset(360, 250),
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
    await tester.pump();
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
              child: ElevatedButton(
                onPressed: () async {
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

  testWidgets('capela mostra a Palavra, sem botão nem menu', (tester) async {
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
  });
}
