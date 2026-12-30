// Fundo página inteira (Cainã, 2026-12-28, aprovado e
// integrado — substitui o bloco repetido da amostra):
// Êxodo 1 claro é UMA pintura comprida só e a interna do
// Angelus 27/12 usa UMA textura longa única atrás da
// pintura. Nunca bloco repetido, nunca faixa de 28px
// copiada/espelhada. Overscroll ancorado (topo grudado
// no topo, fim grudado no fim, puxar só estica um pouco).
// Gera os prints reais.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/conteudo_carrosseis.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/sound.dart';
import 'package:dabar/store.dart';
import 'package:dabar/theme.dart';

const _blocoAntigo = 'assets/fundo/impasto-bloco-tela-amostra.webp';
const _texturaLonga = 'assets/fundo/impasto-longo-amostra-angelus.webp';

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

  testWidgets('pagina inteira sem bloco: exodo claro e interna angelus', (
    tester,
  ) async {
    // Prints: na máquina do Cainã vão para a pasta de
    // sempre; no CI /home/hatch não existe nem é gravável
    // (era a falha dos runs 263/264) — cai para build/,
    // que existe e é ignorado pelo git nos dois ambientes.
    Directory dir;
    try {
      dir = Directory(
        '/home/hatch/workspace/dabar-publico-amostra-fundo-bloco/prints',
      )..createSync(recursive: true);
    } on FileSystemException {
      dir = Directory('build/prints/dabar-publico-amostra-fundo-bloco')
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
    await foto('01-exodo-claro-topo.png');
    // Êxodo página inteira: uma pintura comprida só, sem
    // bloco repetido e sem textura separada atrás.
    expect(_imagem(_blocoAntigo), findsNothing);
    expect(_imagem(_texturaLonga), findsNothing);
    expect(_imagem('assets/capitulos/exo-01.webp'), findsOneWidget);
    final paginaRect = tester.getRect(_imagem('assets/capitulos/exo-01.webp'));
    expect(paginaRect.width, 390);
    expect(paginaRect.top, lessThanOrEqualTo(0));
    // Fundo HQ próprio do capítulo (1.12.0): uma imagem
    // comprida só atrás da cena e dos versículos, cobrindo
    // mais que a tela, sem bloco repetido.
    expect(_imagem('assets/fundo_capitulos/exo-01.webp'), findsOneWidget);
    final fundoRect =
        tester.getRect(_imagem('assets/fundo_capitulos/exo-01.webp'));
    expect(fundoRect.width, 390);
    expect(fundoRect.top, lessThanOrEqualTo(0));
    expect(fundoRect.height, greaterThan(844));

    var pos = posicao();
    pos.jumpTo(700);
    await foto('02-exodo-claro-rolado.png');
    pos.jumpTo(pos.maxScrollExtent);
    await foto('03-exodo-claro-fim.png');

    // Overscroll ancorado no topo: puxar não desgruda.
    pos.jumpTo(0);
    await tester.pump();
    final gestoTopo = await tester.startGesture(const Offset(195, 470));
    for (var i = 0; i < 15; i++) {
      await gestoTopo.moveBy(const Offset(0, 24));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(pos.pixels, 0, reason: 'topo grudado, não desce');
    await foto('04-exodo-overscroll-topo-puxando.png');
    await gestoTopo.up();
    await tester.pumpAndSettle();

    // ---- Interna Angelus 27/12 ----
    final pub = publicacoesInstagram.firstWhere(
      (p) => p.id == '2026-12-27-noticia-angelus',
    );
    expect(pub.id, '2026-12-27-noticia-angelus');
    await montar(PublicacaoConteudoScreen(publicacao: pub));
    await foto('05-interna-angelus-topo.png');
    // Interna: textura longa única + pintura uma vez,
    // sem bloco repetido nem espelho/faixas.
    expect(_imagem(_blocoAntigo), findsNothing);
    expect(_imagem(_texturaLonga), findsOneWidget);
    expect(_imagem(pub.imagemInterna), findsOneWidget);
    expect(tester.getRect(_imagem(pub.imagemInterna)).top, 0);
    final texturaRect = tester.getRect(_imagem(_texturaLonga));
    expect(texturaRect.top, 0);
    expect(texturaRect.width, 390);
    expect(texturaRect.height, greaterThan(844));
    pos = posicao();
    pos.jumpTo(900);
    await foto('06-interna-angelus-rolada.png');
    pos.jumpTo(pos.maxScrollExtent);
    await foto('07-interna-angelus-fim.png');

    // Overscroll ancorado no fim.
    final gestoFim = await tester.startGesture(const Offset(195, 420));
    for (var i = 0; i < 15; i++) {
      await gestoFim.moveBy(const Offset(0, -24));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(
      pos.pixels,
      closeTo(pos.maxScrollExtent, 0.5),
      reason: 'fim grudado, não sobe continuando a textura',
    );
    await foto('08-interna-overscroll-fim-puxando.png');
    await gestoFim.up();
    await tester.pumpAndSettle();
    // O player de voz cria um EventChannel por instância
    // (xyz.luan/audioplayers/events/<uuid>), sem mock
    // possível por nome exato: essa exceção conhecida do
    // ambiente de teste não é falha da página.
    final excecao = tester.takeException();
    expect(
      excecao == null ||
          (excecao is MissingPluginException &&
              excecao.message?.contains('audioplayers/events') == true),
      isTrue,
      reason: 'exceção inesperada: $excecao',
    );
    // foto() espera tempo real de decode a cada print
    // (8 prints no bloco, 4 na página inteira): o teto
    // padrão de 30s estoura num CI mais lento, mesmo
    // com todas as asserções passando.
  }, timeout: const Timeout(Duration(minutes: 3)));
}
