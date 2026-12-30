// Prints REAIS do Estudo da Eucaristia no VLD (Cainã,
// 2026-12-29), para aprovação antes de publicar: trilha,
// etapa 1, citação/fontes, trilha em espanhol e busca.
// Mesmo harness dos prints existentes: fontes reais,
// 390x844, RepaintBoundary sobre as telas de verdade.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  });
  testWidgets('prints do estudo da Eucaristia', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/dabar-publico-prints-reais/estudo-eucaristia-2026-12-29',
    )..createSync(recursive: true);

    final chave = GlobalKey();
    SharedPreferences.setMockInitialValues({
      'vld_estudo_eucaristia_v1': ['mapa', 'escritura'],
    });
    idiomaAtual.value = IdiomaApp.portugues;
    final store = ShemaStore();
    await store.carregar();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;

    Future<void> prepararFoto() async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 350)),
        );
        await tester.pump(const Duration(milliseconds: 90));
      }
      for (var i = 0; i < 12; i++) {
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

    // 01 — Trilha com progresso (2 etapas concluídas).
    await montar(Scaffold(body: EstudoScreen(store: store)));
    await prepararFoto();
    expect(find.text('A Eucaristia'), findsOneWidget);
    expect(find.text('2 de 12 etapas'), findsOneWidget);
    await foto('01-trilha.png');

    // 02 — Etapa 1, topo e abertura.
    await tester.tap(find.text('Reconhecer Cristo no partir do pão'));
    await prepararFoto();
    expect(find.text('ETAPA 1 DE 12'), findsOneWidget);
    await foto('02-etapa-1-topo.png');

    // 03 — Etapa 1, citação e fontes (rolando até o fim).
    await tester.scrollUntilVisible(
      find.text('Ler integral'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await foto('03-etapa-1-citacao-fontes.png');

    // 04 — Busca global achando o estudo.
    await montar(
      BuscaScreen(
        store: store,
        consultaInicial: 'transubstanciação',
        autofocus: false,
      ),
    );
    await prepararFoto();
    expect(find.text('Estudo'), findsWidgets);
    await foto('04-busca-estudo.png');

    // 05 — Trilha em espanhol, idêntica mudando só o idioma.
    idiomaAtual.value = IdiomaApp.espanol;
    await montar(Scaffold(body: EstudoScreen(store: store)));
    await prepararFoto();
    expect(find.text('La Eucaristía'), findsOneWidget);
    await foto('05-trilha-espanhol.png');
    idiomaAtual.value = IdiomaApp.portugues;
  });
}
