// Fundo HQ por capítulo (Cainã, 2026-12-28, amostra
// aprovada): Êxodo 1 com a pintura 720x900 (cena e título
// pintado intacto) sobre o fundo impasto nítido próprio
// 1024x3072, contínuo atrás dos versículos até o fim da
// rolagem. Sem bloco repetido, sem alfa sobre o título
// (a dissolução é só na base da pintura, abaixo dele),
// sem recorte de textura. Overscroll ancorado. Prints reais.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/sound.dart';
import 'package:dabar/store.dart';
import 'package:dabar/theme.dart';

const _pagina = 'assets/capitulos/exo-01.webp';
const _fundo = 'assets/fundo_capitulos/exo-01.webp';

Finder _imagem(String asset) => find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is AssetImage &&
      (w.image as AssetImage).assetName == asset,
);

Future<void> _fontes() async {
  // FLUTTER_ROOT vem do `flutter test` (local e CI); o
  // caminho fixo antigo só existia nesta máquina e no CI
  // as fontes reais não carregavam (métrica de texto outra).
  final raizFlutter = Platform.environment['FLUTTER_ROOT'];
  final dir = raizFlutter != null
      ? '$raizFlutter/bin/cache/artifacts/material_fonts'
      : '/home/hatch/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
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

  testWidgets('pagina inteira: exodo 1 claro', (tester) async {
    // Prints: na máquina do Cainã vão para a pasta de
    // sempre; no CI /home/hatch não existe nem é gravável
    // (era a falha dos runs 263/264) — cai para build/,
    // que existe e é ignorado pelo git nos dois ambientes.
    Directory dir;
    try {
      dir = Directory(
        '/home/hatch/workspace/dabar-publico-amostra-pagina-inteira/prints',
      )..createSync(recursive: true);
    } on FileSystemException {
      dir = Directory('build/prints/dabar-publico-amostra-pagina-inteira')
        ..createSync(recursive: true);
    }
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await tester.runAsync(() => store.carregar());
    ShemaSom.instancia.ligado = false;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;

    Future<void> foto(String nome) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 350)),
        );
        await tester.pump(const Duration(milliseconds: 90));
      }
      for (var i = 0; i < 14; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      await tester.pump();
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
        File('${dir.path}/$nome').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> montar(Widget home) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          debugShowCheckedModeBanner: false,
          scrollBehavior: const RolagemFundoJunto(),
          theme: shemaTheme(),
          builder: (context, child) => RepaintBoundary(
            key: chave,
            child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
          ),
          home: home,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    ScrollPosition posicao() =>
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;

    // ---- Êxodo 1 claro ----
    final biblia = (await tester.runAsync(() => Biblia.carregar()))!;
    final livro = biblia.porCodigo('EXO')!;
    await montar(
      LeituraBibliaScreen(
        titulo: '${livro.nome} 1',
        versiculos: livro.versiculosDoCapitulo(1),
        livro: livro,
        capitulo: 1,
        store: store,
      ),
    );
    await foto('01-exodo-pagina-inteira-topo.png');
    // Pintura uma vez só + fundo HQ próprio do capítulo:
    // sem bloco repetido, sem textura compartilhada e sem
    // pintura espelhada.
    expect(_imagem(_pagina), findsOneWidget);
    expect(_imagem(_fundo), findsOneWidget);
    expect(
      _imagem('assets/fundo/impasto-bloco-tela-amostra.webp'),
      findsNothing,
    );
    expect(
      _imagem('assets/fundo/impasto-longo-amostra-angelus.webp'),
      findsNothing,
    );
    final paginaRect = tester.getRect(_imagem(_pagina).first);
    expect(paginaRect.width, 390);
    // Cobre o topo da tela (sangra sob o inset, sem
    // faixa de outra textura acima da pintura).
    expect(paginaRect.top, lessThanOrEqualTo(0));
    expect(paginaRect.left, 0);

    // Pintura inteira na largura da tela (720x900).
    expect(paginaRect.height, closeTo(390 * 900 / 720, 2));
    var pos = posicao();
    // ignore: avoid_print
    print('ALTURA_CONTEUDO=${pos.maxScrollExtent + 844}');
    // O fundo HQ cobre a altura inteira do conteúdo:
    // rolagem máxima + altura da área rolável.
    final fundoRect = tester.getRect(_imagem(_fundo).first);
    expect(fundoRect.top, lessThanOrEqualTo(0));
    expect(
      fundoRect.height,
      closeTo(pos.maxScrollExtent + pos.viewportDimension, 1),
    );
    expect(fundoRect.height, greaterThan(844));
    pos.jumpTo(pos.maxScrollExtent / 2);
    await foto('02-exodo-pagina-inteira-meio.png');
    pos.jumpTo(pos.maxScrollExtent);
    await foto('03-exodo-pagina-inteira-fim.png');

    // Overscroll ancorado no topo: puxar não desgruda.
    pos.jumpTo(0);
    await tester.pump();
    final gestoTopo = await tester.startGesture(const Offset(195, 470));
    for (var i = 0; i < 15; i++) {
      await gestoTopo.moveBy(const Offset(0, 24));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(pos.pixels, 0, reason: 'topo grudado, não desce');
    await foto('04-exodo-pagina-inteira-overscroll-topo.png');
    await gestoTopo.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // foto() espera tempo real de decode a cada print
    // (8 prints no bloco, 4 na página inteira): o teto
    // padrão de 30s estoura num CI mais lento, mesmo
    // com todas as asserções passando.
  }, timeout: const Timeout(Duration(minutes: 3)));
}
