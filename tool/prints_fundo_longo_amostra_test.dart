// Prints REAIS da AMOSTRA do fundo longo (Cainã,
// 2026-12-28, item 6): interna do Angelus 27/12 com UMA
// textura longa única (sem faixa copiada) e overscroll
// ancorado — topo, meio, fim, página inteira e o puxão
// segurado nos dois extremos, com frames do esticão.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/conteudo_carrosseis.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/theme.dart';

Future<void> _fontes() async {
  const dir =
      '/home/hatch/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
  final familias = <String, List<String>>{
    'Roboto': [
      '$dir/Roboto-Regular.ttf',
      '$dir/Roboto-Medium.ttf',
      '$dir/Roboto-Bold.ttf',
      '$dir/Roboto-Black.ttf',
    ],
    'MaterialIcons': ['$dir/MaterialIcons-Regular.otf'],
    'ShemaSerif': [
      'assets/fontes/NotoSerif-Bold.ttf',
      'assets/fontes/NotoSerif-BoldItalic.ttf',
    ],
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
  setUpAll(() async {
    await _fontes();
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (chamada) async => Directory.systemTemp.path,
    );
  });

  testWidgets('prints amostra fundo longo angelus', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/dabar-publico-amostra-fundo/prints',
    )..createSync(recursive: true);
    final dirFrames = Directory('${dir.path}/frames')..createSync();
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;

    Future<void> prepararFoto() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 450)),
        );
        await tester.pump(const Duration(milliseconds: 90));
      }
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      await tester.pump();
    }

    Future<void> capturar(String caminho) async {
      var fronteira =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      for (var i = 0; i < 30 && fronteira.debugNeedsPaint; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        fronteira =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      }
      final futuro = fronteira.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File(caminho).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> foto(String nome) async {
      await prepararFoto();
      await capturar('${dir.path}/$nome');
    }

    final pub = publicacoesInstagram.firstWhere(
      (p) => p.id == '2026-12-27-noticia-angelus',
    );
    expect(pub.id, '2026-12-27-noticia-angelus');
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        scrollBehavior: const RolagemFundoJunto(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: PublicacaoConteudoScreen(publicacao: pub),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    ScrollPosition posicao() =>
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    final log = StringBuffer();

    // 1) Topo, 2) meio, 3) fim.
    await foto('01-amostra-topo.png');
    final pos = posicao();
    log.writeln(
      'maxScrollExtent=${pos.maxScrollExtent.toStringAsFixed(1)} '
      'alturaConteudo=${(pos.maxScrollExtent + 844).toStringAsFixed(1)}',
    );
    pos.jumpTo(pos.maxScrollExtent * 0.45);
    await foto('02-amostra-meio.png');
    pos.jumpTo(pos.maxScrollExtent);
    await foto('03-amostra-fim.png');

    // 4) Overscroll no topo, dedo segurando + frames do
    // esticão (puxa, segura, solta e volta).
    pos.jumpTo(0);
    await prepararFoto();
    var frame = 0;
    Future<void> frameTopo() => capturar(
      '${dirFrames.path}/topo-${(frame++).toString().padLeft(2, '0')}.png',
    );
    await frameTopo();
    final gestoTopo = await tester.startGesture(const Offset(195, 470));
    for (var i = 0; i < 12; i++) {
      await gestoTopo.moveBy(const Offset(0, 26));
      await tester.pump(const Duration(milliseconds: 40));
      await frameTopo();
    }
    log.writeln('overscroll topo pixels=${pos.pixels} (esperado 0)');
    await capturar('${dir.path}/04-amostra-overscroll-topo-puxando.png');
    await gestoTopo.up();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      await frameTopo();
    }
    await tester.pumpAndSettle();

    // 5) Overscroll no fim, idem.
    pos.jumpTo(pos.maxScrollExtent);
    await prepararFoto();
    frame = 0;
    Future<void> frameFim() => capturar(
      '${dirFrames.path}/fim-${(frame++).toString().padLeft(2, '0')}.png',
    );
    await frameFim();
    final gestoFim = await tester.startGesture(const Offset(195, 420));
    for (var i = 0; i < 12; i++) {
      await gestoFim.moveBy(const Offset(0, -26));
      await tester.pump(const Duration(milliseconds: 40));
      await frameFim();
    }
    log.writeln(
      'overscroll fim pixels=${pos.pixels.toStringAsFixed(1)} '
      'max=${pos.maxScrollExtent.toStringAsFixed(1)}',
    );
    await capturar('${dir.path}/05-amostra-overscroll-fim-puxando.png');
    await gestoFim.up();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      await frameFim();
    }
    await tester.pumpAndSettle();

    // 6) Página inteira num viewport alto (render real,
    // só a janela é alta): prova o fundo longo único sem
    // repetição, da pintura ao fim.
    tester.view.physicalSize = Size(390, pos.maxScrollExtent + 844);
    await tester.pump(const Duration(milliseconds: 300));
    pos.jumpTo(0);
    await foto('06-amostra-pagina-inteira.png');

    File('${dir.path}/log.txt').writeAsStringSync(log.toString());
    // ignore: avoid_print
    print(log);
    expect(tester.takeException(), isNull);
  });
}
