// Prints reais em espanhol (2026-12-28): Bíblia, leitura,
// Liturgia, Orações, oração, terço, perfil, configurações e
// créditos — renderizados do código, para aprovação do Cainã.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/idioma.dart';
import 'package:dabar/oracoes.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/sound.dart';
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

  testWidgets('prints reais PT x ES lado a lado', (tester) async {
    final base = Directory(
      '/home/hatch/workspace/dabar-publico-prints-espanhol/pt-es-2026-12-28',
    )..createSync(recursive: true);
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

    Future<void> foto(Directory dir, String nome) async {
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

    final biblia = (await tester.runAsync(() => Biblia.carregar()))!;
    final genesis = biblia.porCodigo('GEN')!;

    for (final idioma in IdiomaApp.values) {
      idiomaAtual.value = idioma;
      final dir = Directory(
        '${base.path}/${idioma == IdiomaApp.espanol ? 'es' : 'pt'}',
      )..createSync(recursive: true);
      await montar(BibliaScreen(store: store));
      await foto(dir, '01-biblia.png');
      await montar(
        LeituraBibliaScreen(
          titulo: '${nomeLivroIdioma(genesis.nome)} 1',
          versiculos: genesis.versiculosDoCapitulo(1),
          livro: genesis,
          capitulo: 1,
          store: store,
        ),
      );
      await foto(dir, '02-genesis-1.png');
      await montar(LiturgiaScreen(store: store, data: DateTime(2026, 12, 28)));
      await foto(dir, '03-liturgia.png');
      await montar(OracoesScreen(store: store, agora: DateTime(2026, 12, 28)));
      await foto(dir, '04-oracoes.png');
      await montar(OracaoScreen(store: store, oracao: oracaoPaiNosso));
      await foto(dir, '05-pai-nosso.png');
      await montar(
        TercoInicioScreen(store: store, agora: DateTime(2026, 12, 28)),
      );
      await foto(dir, '06-terco.png');
      await montar(ConteudoScreen(store: store));
      await foto(dir, '07-conteudo.png');
      await montar(PerfilScreen(store: store));
      await foto(dir, '08-perfil.png');
      await montar(ConfiguracoesScreen(store: store));
      await foto(dir, '09-configuracoes.png');
      await montar(BuscaScreen(store: store, autofocus: false));
      await foto(dir, '10-busca.png');
      await montar(const CreditosVldScreen());
      await foto(dir, '11-creditos.png');
    }
  });
}
