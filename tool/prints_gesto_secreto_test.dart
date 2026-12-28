// Amostra gesto secreto corrigido (Cainã, 2026-12-28):
// duplo toque sobre botão não clica nele antes; coração
// não reconhecido apaga após ~1,5 s e volta vermelha
// limpa; cruz reconhecida abre a capela.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/capela_secreta.dart';
import 'package:dabar/sound.dart';

final _chave = GlobalKey();
const _pasta =
    '/home/hatch/workspace/dabar-publico-prints-reais/gesto-secreto-2026-12-28';

Future<void> _print(WidgetTester tester, String nome) async {
  await tester.pump(const Duration(milliseconds: 90));
  await tester.runAsync(() async {
    final limite =
        _chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final imagem = await limite.toImage(pixelRatio: 2);
    final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
    Directory(_pasta).createSync(recursive: true);
    File('$_pasta/$nome.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('amostra gesto secreto', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ShemaSom.instancia.aoTocarTeste = (_) {};
    addTearDown(() => ShemaSom.instancia.aoTocarTeste = null);
    var cliques = 0;
    final navegador = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navegador,
        builder: (context, child) => ToqueDuploSecretoDetector(
          aoToqueDuplo: () {
            navegador.currentState!.push(
              MaterialPageRoute(
                builder: (_) => TelaGestosSecretos(
                  aoGesto: (_) {
                    navegador.currentState!.pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const CapelaSecretaScreen(),
                      ),
                    );
                  },
                ),
              ),
            );
          },
          child: RepaintBoundary(key: _chave, child: child),
        ),
        home: Scaffold(
          body: Center(
            child: GestureDetector(
              onTap: () => cliques++,
              child: const Text('Leitura do dia', style: TextStyle(fontSize: 28)),
            ),
          ),
        ),
      ),
    );
    await _print(tester, '01-pagina-botao');
    // Duplo toque sobre o botão: não clica, abre vermelha.
    await tester.tap(find.text('Leitura do dia'));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.text('Leitura do dia'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(cliques, 0);
    expect(find.byType(TelaGestosSecretos), findsOneWidget);
    await _print(tester, '02-vermelha-limpa');
    // Coração desenhado.
    Offset coracao(double t) => Offset(
      195 + 6.2 * 16 * math.pow(math.sin(t), 3),
      390 -
          6.2 *
              (13 * math.cos(t) -
                  5 * math.cos(2 * t) -
                  2 * math.cos(3 * t) -
                  math.cos(4 * t)),
    );
    final g = await tester.startGesture(coracao(0));
    for (var i = 1; i <= 36; i++) {
      await g.moveTo(coracao(i / 36 * 2 * math.pi));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await _print(tester, '03-coracao-desenhado');
    await tester.pump(const Duration(milliseconds: 1600));
    await _print(tester, '04-coracao-apagando');
    await tester.pump(const Duration(milliseconds: 900));
    await _print(tester, '05-vermelha-limpa-de-novo');
    expect(find.byType(TelaGestosSecretos), findsOneWidget);
    // Cruz reconhecida abre a capela.
    await tester.dragFrom(const Offset(195, 120), const Offset(0, 520));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.dragFrom(const Offset(60, 300), const Offset(270, 0));
    await _print(tester, '06-cruz-desenhada');
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(CapelaSecretaScreen), findsOneWidget);
    await _print(tester, '07-capela-aberta');
  });
}
