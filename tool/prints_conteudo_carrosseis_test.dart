// Prints REAIS do Conteúdo novo (Cainã, 2026-12-27):
// carrosséis reais do @dabar.catolico no feed, página interna
// aprofundada, configurações com idioma e Conteúdo em espanhol.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/conteudo_carrosseis.dart';
import 'package:dabar/idioma.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/store.dart';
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

  testWidgets('prints reais conteudo carrosseis', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/dabar-publico-prints-reais/'
      'conteudo-carrosseis-2026-12-27',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    addTearDown(() => idiomaAtual.value = IdiomaApp.portugues);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();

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
      for (var i = 0; i < 18; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      await tester.pump();
    }

    Future<void> foto(String nome) async {
      await prepararFoto();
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

    Future<void> rolar(Finder alvo, double dy) async {
      await tester.drag(alvo, Offset(0, dy));
      for (var j = 0; j < 20; j++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    // 1. Feed PT: capas reais, xadrez clara/escura.
    idiomaAtual.value = IdiomaApp.portugues;
    await montar(ConteudoScreen(store: store));
    await foto('01-conteudo-feed-pt-real.png');
    await rolar(find.byType(ListView).last, -620);
    await foto('02-conteudo-feed-pt-rolado-real.png');

    // 2. Página interna aprofundada PT (capa clara) e rolada.
    await montar(
      PublicacaoConteudoScreen(publicacao: publicacoesInstagram.first),
    );
    await foto('03-conteudo-interna-pt-real.png');
    await rolar(find.byType(SingleChildScrollView).last, -700);
    await foto('04-conteudo-interna-pt-aprofundamento-real.png');

    // 3. Página interna escura (Sagrada Família, 27/12).
    await montar(PublicacaoConteudoScreen(publicacao: publicacoesInstagram[1]));
    await foto('05-conteudo-interna-escura-pt-real.png');
    await rolar(find.byType(SingleChildScrollView).last, -700);
    await foto('06-conteudo-interna-escura-pt-aprofundamento-real.png');

    // 4. Carrossel publicado + legenda (fim da página interna).
    for (var k = 0; k < 14; k++) {
      await rolar(find.byType(SingleChildScrollView).last, -900);
    }
    await foto('07-conteudo-interna-carrossel-legenda-real.png');

    // 5. Configurações com a opção de idioma.
    await montar(ConfiguracoesScreen(store: store));
    await foto('08-configuracoes-idioma-real.png');

    // 6. Conteúdo em espanhol: feed com filtro aberto e interna.
    idiomaAtual.value = IdiomaApp.espanol;
    await montar(ConteudoScreen(store: store));
    await tester.tapAt(const Offset(46, 680));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('09-conteudo-feed-es-filtro-real.png');
    await montar(
      PublicacaoConteudoScreen(publicacao: publicacoesInstagram.first),
    );
    await foto('10-conteudo-interna-es-real.png');
    await rolar(find.byType(SingleChildScrollView).last, -700);
    await foto('11-conteudo-interna-es-aprofundamento-real.png');

    // 7. Configurações em espanhol.
    await montar(ConfiguracoesScreen(store: store));
    await foto('12-configuracoes-es-real.png');
    idiomaAtual.value = IdiomaApp.portugues;
  });
}
