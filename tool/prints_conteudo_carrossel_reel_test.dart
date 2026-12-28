// Prints REAIS 13–14 do Conteúdo (Cainã, 2026-12-27):
// carrossel inteiro navegável no feed (card 3/5 com
// indicador) e reel real tocando dentro do app (poster =
// capa real sob o player; no aparelho, o frame do vídeo
// cobre o poster — aqui a plataforma de vídeo é falsa,
// só para o estado "tocando" com controles aparecer).
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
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

class _PlayerFalso extends VideoPlayerPlatform {
  final _porPlayer = <int, StreamController<VideoEvent>>{};
  int _proximo = 0;
  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async =>
      ++_proximo;
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    final eventos = _porPlayer.putIfAbsent(
      playerId,
      () => StreamController<VideoEvent>.broadcast(),
    );
    scheduleMicrotask(
      () => eventos.add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: const Duration(seconds: 32),
          size: const Size(1080, 1920),
        ),
      ),
    );
    return eventos.stream;
  }

  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> seekTo(int playerId, Duration position) async {}
  @override
  Future<Duration> getPosition(int playerId) async =>
      const Duration(seconds: 12);
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Widget buildView(int playerId) => const SizedBox.expand();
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

  testWidgets('prints reais conteudo carrossel e reel', (tester) async {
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

    // 13. Feed com carrossel no meio da navegação: card 3/5.
    idiomaAtual.value = IdiomaApp.portugues;
    VideoPlayerPlatform.instance = _PlayerFalso();
    await montar(ConteudoScreen(store: store));
    await prepararFoto();
    for (var k = 0; k < 2; k++) {
      await tester.drag(find.byType(PageView).first, const Offset(-320, 0));
      for (var j = 0; j < 20; j++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    expect(find.text('3/5'), findsOneWidget);
    await foto('13-conteudo-feed-carrossel-card3-real.png');

    // 14. Reel tocando no feed: controles, progresso e
    // botão Aprofundar visíveis, 9:16 sem corte.
    await tester.scrollUntilVisible(
      find.text('Aprofundar'),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Aprofundar').first);
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Desce um pouco para o reel inteiro (com o botão
    // Aprofundar no topo) caber no print.
    await tester.drag(find.byType(ListView).last, const Offset(0, 80));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.byIcon(Icons.play_arrow).first);
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byIcon(Icons.pause), findsWidgets);
    await foto('14-conteudo-feed-reel-tocando-real.png');

    // 15. Interna no desenho já definido: pintura própria
    // fundindo na textura, botão Ver a publicação.
    await montar(
      PublicacaoConteudoScreen(publicacao: publicacoesInstagram.first),
    );
    await foto('15-conteudo-interna-pintura-propria-real.png');

    // 16. Modal do carrossel real aberto no meio (3/5).
    await tester.ensureVisible(find.text('Ver a publicação').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver a publicação').first);
    await tester.pumpAndSettle();
    for (var k = 0; k < 2; k++) {
      await tester.drag(find.byType(PageView).last, const Offset(-320, 0));
      await tester.pumpAndSettle();
    }
    expect(find.text('3/5'), findsOneWidget);
    await foto('16-conteudo-modal-carrossel-card3-real.png');
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    // 17. Interna escura (Sagrada Família) com pintura própria.
    await montar(PublicacaoConteudoScreen(publicacao: publicacoesInstagram[1]));
    await foto('17-conteudo-interna-escura-pintura-propria-real.png');

    // 18. Modal do reel tocando por cima da interna.
    final reel = publicacoesInstagram[4];
    await montar(PublicacaoConteudoScreen(publicacao: reel));
    await tester.ensureVisible(find.text('Ver o reel').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver o reel').first);
    await tester.pumpAndSettle();
    // Autoplay em foco, sem som; selo de mudo visível.
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byIcon(Icons.pause), findsWidgets);
    expect(find.byIcon(Icons.volume_off), findsOneWidget);
    await foto('18-conteudo-modal-reel-tocando-real.png');
    idiomaAtual.value = IdiomaApp.portugues;
  });
}
