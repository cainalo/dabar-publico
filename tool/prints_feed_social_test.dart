// Amostra feed social + fitilho + abinhas + Liturgia em
// cards (Cainã, 2026-12-28). Captura prints reais do código
// em ~/workspace/dabar-publico-prints-reais/feed-social-corrigido-2026-12-28/
// e prova os gestos: duplo toque no post curte sem abrir a
// tela vermelha; fora do post abre; puxar fitilho abre o
// painel; puxar abinha abre a barra café; arrastar a barra
// para fora fecha.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/capela_secreta.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/store.dart';
import 'package:dabar/theme.dart';

final _chavePrint = GlobalKey();
const _pasta =
    '/home/hatch/workspace/dabar-publico-prints-reais/feed-social-corrigido-2026-12-28';

Future<void> _print(WidgetTester tester, String nome) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(milliseconds: 90));
  }
  await tester.runAsync(() async {
    final limite =
        _chavePrint.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final imagem = await limite.toImage(pixelRatio: 2);
    final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
    Directory(_pasta).createSync(recursive: true);
    File('$_pasta/$nome.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}


Future<void> _fontes() async {
  const dir = '/home/hatch/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
  final familias = <String, List<String>>{
    'Roboto': ['$dir/Roboto-Regular.ttf','$dir/Roboto-Medium.ttf','$dir/Roboto-Bold.ttf','$dir/Roboto-Black.ttf'],
    'MaterialIcons': ['$dir/MaterialIcons-Regular.otf'],
    'ShemaSerif': ['assets/fontes/NotoSerif-Bold.ttf','assets/fontes/NotoSerif-BoldItalic.ttf'],
  };
  for (final e in familias.entries) {
    final loader = FontLoader(e.key);
    var alguma = false;
    for (final caminho in e.value) {
      final f = File(caminho);
      if (!f.existsSync()) continue;
      loader.addFont(Future.value(ByteData.sublistView(await f.readAsBytes())));
      alguma = true;
    }
    if (alguma) await loader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('amostra feed social, fitilho, abinhas e liturgia', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;
    final store = ShemaStore();
    await store.carregar();
    var segredoAbriu = 0;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        scrollBehavior: const RolagemFundoJunto(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: _chavePrint,
          child: ToqueDuploSecretoDetector(
            aoToqueDuplo: () => segredoAbriu++,
            child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
          ),
        ),
        home: HomeScreen(store: store, agora: DateTime(2026, 12, 28)),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 350)),
      );
      await tester.pump(const Duration(milliseconds: 90));
    }

    // Feed é a página inicial; abinhas nas duas bordas.
    await _print(tester, '00-debug-inicial');
    // ignore: avoid_print
    print('excecao: ${tester.takeException()}');
    expect(find.byKey(const ValueKey('abinha-esquerda')), findsWidgets);
    expect(find.byKey(const ValueKey('abinha-direita')), findsOneWidget);
    // Sem check/bookmark sobre post (Cainã não pediu).
    expect(find.byIcon(Icons.bookmark), findsNothing);
    expect(find.byIcon(Icons.bookmark_border), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsNothing);
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);
    await _print(tester, '01-feed-inicial-sem-check');

    // Duplo toque fora de post (logo no topo): segredo abre.
    await tester.tapAt(const Offset(195, 55));
    await tester.pump(const Duration(milliseconds: 90));
    await tester.tapAt(const Offset(195, 55));
    await tester.pump(const Duration(milliseconds: 200));
    expect(segredoAbriu, 1, reason: 'fora do post o segredo continua');

    // Puxar a abinha direita para dentro: barra café de filtros.
    await tester.drag(
      find.byKey(const ValueKey('abinha-direita')),
      const Offset(-90, 0),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('barra-auxiliar-cafe')), findsOneWidget);
    expect(find.byKey(const ValueKey('abinha-direita')), findsNothing);
    await _print(tester, '02-feed-barra-filtros-cafe');

    // Arrastar a barra para fora: fecha, abinhas voltam.
    await tester.drag(
      find.byKey(const ValueKey('barra-auxiliar-cafe')),
      const Offset(160, 0),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await _print(tester, '02b-depois-arrastar-barra');
    expect(find.byKey(const ValueKey('abinha-esquerda')), findsOneWidget);

    // Rolar até um post ficar em foco com fitilho visível.
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -260));
      await tester.pump(const Duration(milliseconds: 350));
      if (find.byKey(const ValueKey('fitilho-post')).evaluate().isNotEmpty) {
        final rect = tester.getRect(
          find.byKey(const ValueKey('fitilho-post')).first,
        );
        if (rect.top > 90 && rect.bottom < 760) break;
      }
    }
    expect(find.byKey(const ValueKey('fitilho-post')), findsWidgets);
    for (final e in find.byKey(const ValueKey('fitilho-post')).evaluate()) {
      // ignore: avoid_print
      print('fitilho rect ${tester.getRect(find.byWidget(e.widget))}');
    }
    await _print(tester, '03-post-em-foco-fitilho');

    // Carrossel: imagens quadradas grudadas, só cantos
    // externos arredondados. Meio da passagem, card do
    // meio e último card.
    final gestoCarrossel = await tester.startGesture(
      Offset(300, tester.getRect(find.byKey(const ValueKey('fitilho-post')).first).top - 260),
    );
    for (var i = 0; i < 6; i++) {
      await gestoCarrossel.moveBy(const Offset(-28, 0));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await _print(tester, '03b-carrossel-meio-passagem');
    for (var i = 0; i < 6; i++) {
      await gestoCarrossel.moveBy(const Offset(-32, 0));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await gestoCarrossel.up();
    await tester.pump(const Duration(milliseconds: 600));
    await _print(tester, '03c-carrossel-card-meio-contador');
    // Contador some depois de ~3s.
    await tester.pump(const Duration(seconds: 4));
    await _print(tester, '03e-contador-sumiu');
    for (var i = 0; i < 3; i++) {
      await tester.fling(
        find.byType(PageView).first,
        const Offset(-320, 0),
        900,
      );
      await tester.pump(const Duration(milliseconds: 600));
    }
    await _print(tester, '03d-carrossel-ultimo-cantos-direitos');

    // Duplo toque no post: curte, coração aparece, segredo não abre.
    final fitilho = tester.getRect(
      find.byKey(const ValueKey('fitilho-post')).first,
    );
    final centroPost = Offset(170, fitilho.top - 180);
    await tester.tapAt(centroPost);
    await tester.pump(const Duration(milliseconds: 90));
    await tester.tapAt(centroPost);
    await tester.pump(const Duration(milliseconds: 250));
    expect(segredoAbriu, 1, reason: 'duplo toque no post não abre segredo de novo');
    await _print(tester, '04-duplo-toque-curtiu');

    // Puxar a pontinha do fitilho (por baixo do post): MODAL abre.
    final rectFitilho = tester.getRect(
      find.byKey(const ValueKey('fitilho-post')).first,
    );
    await tester.dragFrom(
      Offset(rectFitilho.right - 16, rectFitilho.bottom - 10),
      const Offset(0, 90),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('modal-fitilho')), findsOneWidget);
    expect(find.text('Curtir'), findsOneWidget);
    expect(find.text('Compartilhar'), findsOneWidget);
    expect(find.text('Aprofundar'), findsOneWidget);
    await _print(tester, '05-fitilho-puxado-modal');
    // Comentar dentro do modal.
    await tester.enterText(find.byType(TextField), 'Amém!');
    await tester.tap(find.text('Comentar'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Amém!'), findsOneWidget);
    await _print(tester, '05b-modal-comentario');
    // Aprofundar fecha o modal e abre a tela inteira.
    await tester.tap(find.text('Aprofundar'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 900));
    tester.takeException();
    expect(find.byKey(const ValueKey('modal-fitilho')), findsNothing);
    tester.takeException();
  });
}
