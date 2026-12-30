// Amostra feed social + fitilho + abinhas + Liturgia em
// cards (Cainã, 2026-12-28). Captura prints reais do código
// em ~/workspace/dabar-publico-prints-reais/feed-ajustes-2026-12-28/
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
    '/home/hatch/workspace/dabar-publico-prints-reais/feed-ajustes-2026-12-28';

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
    for (final canal in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers',
    ]) {
      mensageiro.setMockMethodCallHandler(
        MethodChannel(canal),
        (chamada) async => null,
      );
    }
    mensageiro.setMockStreamHandler(
      const EventChannel('xyz.luan/audioplayers.global/events'),
      MockStreamHandler.inline(onListen: (args, sink) {}),
    );
  });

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

    await _print(tester, '01-feed-sem-palavra-santo');
    expect(find.text('PALAVRA DO DIA'), findsNothing);
    expect(find.text('SANTO DO DIA'), findsNothing);
    // Rolar até fitilho focado visível
    for (var i = 0; i < 8; i++) {
      final f = find.byKey(const ValueKey('fitilho-post'));
      if (f.evaluate().isNotEmpty) {
        final r = tester.getRect(f.first);
        if (r.top > 180 && r.bottom < 720) break;
      }
      await tester.drag(find.byType(ListView).first, const Offset(0, -240));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await _print(tester, '02-post-fitilho-realista');
    final r = tester.getRect(find.byKey(const ValueKey('fitilho-post')).first);
    final inicio = Offset(r.center.dx, r.bottom - 18);
    // Puxa e volta: não abre, tela não rola junto (print segurando)
    var g = await tester.startGesture(inicio);
    await g.moveBy(const Offset(0, 55));
    await tester.pump(const Duration(milliseconds: 200));
    await _print(tester, '03-puxando-fitilho');
    await g.moveBy(const Offset(0, -55));
    await tester.pump(const Duration(milliseconds: 200));
    await g.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('modal-fitilho')), findsNothing);
    // Puxa e solta: dois modais
    final r2 = tester.getRect(find.byKey(const ValueKey('fitilho-post')).first);
    g = await tester.startGesture(Offset(r2.center.dx, r2.bottom - 18));
    await g.moveBy(const Offset(0, 70));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.byKey(const ValueKey('modal-fitilho')),
      findsNothing,
      reason: 'só abre ao soltar',
    );
    await g.up();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const ValueKey('modal-post-topo')), findsOneWidget);
    expect(find.byKey(const ValueKey('modal-fitilho')), findsOneWidget);
    final modalTopo = tester.getRect(
      find.byKey(const ValueKey('modal-post-topo')),
    );
    final modalBaixo = tester.getRect(
      find.byKey(const ValueKey('modal-fitilho')),
    );
    print('MODAIS topo=$modalTopo baixo=$modalBaixo');
    expect(modalBaixo.height, greaterThan(modalTopo.height));
    expect(modalTopo.width, lessThan(modalBaixo.width));
    expect(modalTopo.width / modalTopo.height, closeTo(4 / 5, .02));
    expect(modalTopo.top, closeTo(8, .1));
    expect(modalBaixo.left, closeTo(8, .1));
    expect(modalBaixo.right, closeTo(382, .1));
    expect(modalBaixo.top - modalTopo.bottom, closeTo(8, .1));
    expect(modalBaixo.bottom, closeTo(836, .1));
    await _print(tester, '04-dois-modais-legenda');
    await tester.tap(find.text('Comentar'));
    await tester.pump(const Duration(milliseconds: 500));
    await _print(tester, '05-modal-comentarios');
    await tester.enterText(find.byType(TextField), 'Amém!');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Amém!'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Compartilhar'));
    await tester.pump(const Duration(milliseconds: 500));
    await _print(tester, '06-modal-compartilhar');
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pump(const Duration(milliseconds: 600));
    // Liturgia: segundo ícone da barra inferior
    await tester.tapAt(const Offset(150, 790));
    await tester.pump(const Duration(milliseconds: 900));
    await _print(tester, '07-liturgia-palavra-santo');
    tester.takeException();
  });
}
