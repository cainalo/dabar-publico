// Quadros REAIS do feed vivo (Cainã, 2026-12-28): card
// centralizado levantando ao rolar e reel autoplay em
// foco sem som, para montar o vídeo curto de demonstração.
// Plataforma de vídeo falsa: poster = capa real sob os
// controles; no aparelho o frame do vídeo cobre o poster.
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

  testWidgets('frames feed vivo', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/dabar-publico-prints-reais/'
      'feed-vivo-2026-12-28',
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

    // Feed vivo: quadros rolando — card central levanta,
    // reel entra em foco e toca sozinho sem som.
    idiomaAtual.value = IdiomaApp.portugues;
    VideoPlayerPlatform.instance = _PlayerFalso();
    await montar(ConteudoScreen(store: store));
    await prepararFoto();
    var quadro = 0;
    Future<void> frame() async {
      quadro++;
      await foto('frame-${quadro.toString().padLeft(2, '0')}.png');
    }

    await frame();
    for (var k = 0; k < 10; k++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -260));
      for (var j = 0; j < 8; j++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await frame();
    }
    // Centraliza o primeiro reel até o autoplay sem som.
    for (
      var k = 0;
      k < 16 && find.byIcon(Icons.volume_off).evaluate().isEmpty;
      k++
    ) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -110));
      for (var j = 0; j < 12; j++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await frame();
    }
    expect(find.byIcon(Icons.volume_off), findsWidgets);
    await frame();
    await frame();
    idiomaAtual.value = IdiomaApp.portugues;
  });
}
