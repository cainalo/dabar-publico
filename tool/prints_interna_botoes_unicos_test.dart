// Print real antes/depois (Cainã, 2026-12-28, item 2):
// página interna do Conteúdo com os botões "Ver a
// publicação"/"Ver este post no Instagram" duplicados no
// topo e no fim — depois, um conjunto só, no fim.
// Rodar com --dart-define=FASE=antes|depois.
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
import 'package:dabar/theme.dart';

const _fase = String.fromEnvironment('FASE', defaultValue: 'depois');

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
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (chamada) async => Directory.systemTemp.path,
        );
  });

  testWidgets('prints interna botoes unicos $_fase', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/dabar-publico-prints-reais/'
      'interna-botoes-unicos-2026-12-28',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    addTearDown(() => idiomaAtual.value = IdiomaApp.portugues);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;

    Future<void> foto(String nome) async {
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

    Future<void> montar() async {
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
          home: PublicacaoConteudoScreen(
            publicacao: publicacoesInstagram.first,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> irAoFim(String rotulo) async {
      await tester.ensureVisible(find.text(rotulo).last);
      await tester.pumpAndSettle();
      // Rola um pouco mais para o conjunto inteiro caber
      // com as fontes acima, sem corte embaixo.
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -140),
      );
      await tester.pumpAndSettle();
    }

    // PT: topo e fim da interna.
    idiomaAtual.value = IdiomaApp.portugues;
    await montar();
    await foto('01-interna-pt-topo-$_fase.png');
    await irAoFim('Ver a publicação');
    await foto('02-interna-pt-fim-$_fase.png');

    // ES só no depois: prova o conjunto único traduzido.
    if (_fase == 'depois') {
      idiomaAtual.value = IdiomaApp.espanol;
      await montar();
      await foto('03-interna-es-topo-depois.png');
      await irAoFim('Ver la publicación');
      await foto('04-interna-es-fim-depois.png');
      idiomaAtual.value = IdiomaApp.portugues;
    }
  });
}
