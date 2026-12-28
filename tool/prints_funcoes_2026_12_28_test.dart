// Prints REAIS das funções novas do Verbum Logos Dabar
// (Cainã, 2026-12-28), para aprovação uma parte de cada vez:
// feed com Palavra/Santo do dia, arte story, Minha coleção,
// Busca agrupada, perfil do santo, Liturgia, interna do
// Conteúdo, Configurações, Sugestões, Notificações e feed em
// espanhol. Mesmo harness dos prints existentes: fontes
// reais, 390x844 e RepaintBoundary sobre as telas de verdade,
// com SharedPreferences semeado para os estados aparecerem
// como no aparelho (coleção cheia, santo seguido, rascunho
// de sugestão e notificações da manhã ligadas).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:dabar/conteudo_carrosseis.dart';
import 'package:dabar/idioma.dart';
import 'package:dabar/notificacoes.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/sound.dart';
import 'package:dabar/store.dart';
import 'package:dabar/tempo_liturgico.dart';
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

/// Player falso do harness do feed vivo: o poster real cobre
/// a área do reel; no aparelho o frame do vídeo cobre o poster.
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

/// Registro da coleção no formato gravado no aparelho.
Map<String, Object?> _registro(
  String tipo,
  String id, {
  bool favorito = false,
  bool lido = false,
  required String atualizadoEm,
}) => {
  'tipo': tipo,
  'id': id,
  'favorito': favorito,
  'lido': lido,
  'favoritoEm': favorito ? atualizadoEm : null,
  'lidoEm': lido ? atualizadoEm : null,
  'atualizadoEm': atualizadoEm,
};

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
    // Implementação Android do plugin, como no aparelho
    // (no hospedeiro do teste ela nasceria de outra
    // plataforma e a permissão nunca seria encontrada).
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    // Permissão de notificação concedida, como no aparelho:
    // sem isto os interruptores nasceriam desligados no teste
    // mesmo com as preferências ligadas.
    mensageiro.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (chamada) async => switch (chamada.method) {
        'initialize' => true,
        'areNotificationsEnabled' => true,
        'requestNotificationsPermission' => true,
        'getNotificationAppLaunchDetails' => {
          'notificationLaunchedApp': false,
        },
        _ => null,
      },
    );
  });

  testWidgets('prints reais das funções novas 2026-12-28', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/dabar-publico-prints-reais/'
      'funcoes-2026-12-28',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    addTearDown(() => idiomaAtual.value = IdiomaApp.portugues);
    // Como no aparelho Android: sem isto o plugin de
    // notificações se diz não suportado no teste e os
    // interruptores nascem desligados mesmo ligados.
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final chave = GlobalKey();

    // Estados reais semeados: coleção cheia (conteúdo,
    // versículo, oração e santo, favorito e/ou lido), santo
    // do dia seguido, rascunho de sugestão escrito e
    // notificações da manhã ligadas.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      'vld_colecao_v1': jsonEncode([
        _registro(
          'conteudo',
          '2026-12-24-historia-presepio',
          favorito: true,
          lido: true,
          atualizadoEm: '2026-12-28T03:50:00.000',
        ),
        _registro(
          'versiculo',
          'PSA|23|1',
          favorito: true,
          atualizadoEm: '2026-12-28T03:45:00.000',
        ),
        _registro(
          'oracao',
          'ave-maria',
          favorito: true,
          atualizadoEm: '2026-12-28T03:40:00.000',
        ),
        _registro(
          'santo',
          'Santos Inocentes',
          favorito: true,
          atualizadoEm: '2026-12-28T03:35:00.000',
        ),
        _registro(
          'conteudo',
          '2026-12-26-maria-guardava',
          favorito: true,
          atualizadoEm: '2026-12-27T21:10:00.000',
        ),
        _registro(
          'versiculo',
          'JHN|1|5',
          lido: true,
          atualizadoEm: '2026-12-27T20:55:00.000',
        ),
        _registro(
          'oracao',
          'angelus',
          lido: true,
          atualizadoEm: '2026-12-27T12:05:00.000',
        ),
        _registro(
          'conteudo',
          '2026-12-27-sao-joao-evangelista',
          lido: true,
          atualizadoEm: '2026-12-27T09:20:00.000',
        ),
        _registro(
          'santo',
          'Santo Estêvão, primeiro mártir',
          favorito: true,
          lido: true,
          atualizadoEm: '2026-12-26T18:30:00.000',
        ),
      ]),
      'vld_santos_seguidos_v1': jsonEncode([
        {
          'id': 'Santos Inocentes',
          'seguidoEm': '2026-12-28T03:35:00.000',
        },
      ]),
      'vld_sugestoes_rascunho_v1': jsonEncode({
        'tipo': 'sugestao',
        'onde': 'Conteúdo',
        'mensagem':
            'Seria bonito ter a Palavra do dia também em áudio, '
            'para ouvir de manhã enquanto me preparo.',
        'idioma': 'pt',
        'versao_app': '',
      }),
      // Manhã ligada: Angelus 06:00, Oferecimento 06:30 e
      // Liturgia do dia 07:00 (mais o Angelus do meio-dia).
      'notif_angelus_manha': true,
      'notif_oferecimento': true,
      'notif_liturgia': true,
      'notif_angelus_meio_dia': true,
      'notif_hora_angelus_manha': 6 * 60,
      'notif_hora_oferecimento': 6 * 60 + 30,
      'notif_hora_liturgia': 7 * 60,
      'notif_hora_angelus_meio_dia': 12 * 60,
      'notif_idioma_agendado': 'pt',
    });
    idiomaAtual.value = IdiomaApp.portugues;
    final store = ShemaStore();
    await store.carregar();
    await ColecaoPessoal.instancia.carregar();
    await SantosSeguidos.instancia.carregar();
    ShemaSom.instancia.ligado = false;
    VideoPlayerPlatform.instance = _PlayerFalso();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;

    Future<void> prepararFoto() async {
      // Intercala tempo real e pumps: imagem em base64 precisa
      // ler o asset, decodificar e reconstruir.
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

    Future<void> assentar() async {
      for (var j = 0; j < 20; j++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> rolarAte(Finder alvo, double alinhamento) async {
      await Scrollable.ensureVisible(
        tester.element(alvo),
        alignment: alinhamento,
        duration: Duration.zero,
      );
      await assentar();
    }

    // 01 — Topo do feed: Palavra do dia e Santo do dia
    // (Santos Inocentes, 28/12, já seguido).
    await montar(ConteudoScreen(store: store));
    await prepararFoto();
    expect(find.text('PALAVRA DO DIA'), findsWidgets);
    expect(find.text('SANTO DO DIA'), findsWidgets);
    expect(find.text('Santos Inocentes'), findsWidgets);
    expect(find.text('Seguindo'), findsWidgets);
    await foto('01-feed-topo-palavra-santo-do-dia.png');

    // 02 — Arte da Palavra do dia no formato Story: toca no
    // card da Palavra, escolhe Story e rola até a arte
    // inteira caber com os formatos.
    final centroPalavra = tester.getCenter(find.text('PALAVRA DO DIA').first);
    await tester.tapAt(centroPalavra + const Offset(40, 64));
    await assentar();
    await prepararFoto();
    expect(find.text('Story'), findsWidgets);
    await tester.tap(find.text('Story').first);
    await assentar();
    // Sem rolar: a arte story inteira e os formatos cabem
    // na tela; rolar cortava a referência no topo da arte.
    await foto('02-arte-palavra-story.png');

    // 03 — Minha coleção cheia, com os quatro tipos.
    await montar(MinhaColecaoScreen(store: store));
    await prepararFoto();
    expect(find.text('O presépio nasceu numa gruta'), findsWidgets);
    expect(find.text('Ave Maria'), findsWidgets);
    await foto('03-minha-colecao-cheia.png');

    // 04 — Busca com resultados agrupados (Conteúdo, Bíblia,
    // Santos) para "Estêvão".
    await montar(
      BuscaScreen(store: store, consultaInicial: 'Estêvão', autofocus: false),
    );
    await prepararFoto();
    expect(find.text('Conteúdo'), findsWidgets);
    expect(find.text('Bíblia'), findsWidgets);
    // Rola até a fronteira Conteúdo → Bíblia: no topo só o
    // primeiro grupo aparece e o agrupamento não se vê.
    await tester.drag(find.byType(ListView).last, const Offset(0, -650));
    await assentar();
    await foto('04-busca-resultados-agrupados.png');

    // 05 — Perfil do santo do dia, já seguido: botão Seguindo.
    await montar(
      HistoriaSantoScreen(
        decoracao: decoracaoDoDia(DateTime(2026, 12, 28)),
        santoNome: 'Santos Inocentes',
      ),
    );
    await prepararFoto();
    expect(find.text('Santos Inocentes'), findsWidgets);
    expect(find.text('Seguindo'), findsWidgets);
    await rolarAte(find.text('Seguindo').first, .62);
    await assentar();
    await foto('05-perfil-santo-seguindo.png');

    // 06 — Liturgia de 28/12 com "Ouvir as leituras".
    await montar(LiturgiaScreen(store: store, data: DateTime(2026, 12, 28)));
    await prepararFoto();
    expect(find.text('Ouvir as leituras'), findsWidgets);
    await rolarAte(find.text('Ouvir as leituras').first, .38);
    await assentar();
    await foto('06-liturgia-ouvir-leituras.png');

    // 07 — Interna do Conteúdo: Ouvir + Guardado + Já lido
    // (presépio semeado favorito e lido).
    final presepio = publicacoesInstagram.firstWhere(
      (p) => p.id == '2026-12-24-historia-presepio',
    );
    await montar(PublicacaoConteudoScreen(publicacao: presepio));
    await prepararFoto();
    expect(find.text('Ouvir'), findsWidgets);
    await rolarAte(find.text('Ouvir').first, .42);
    await assentar();
    expect(find.text('Guardado'), findsWidgets);
    expect(find.text('Já lido'), findsWidgets);
    await foto('07-interna-conteudo-ouvir-guardar-lido.png');

    // 08 — Configurações com Buscar e Sugestões e erros.
    await montar(ConfiguracoesScreen(store: store));
    await prepararFoto();
    expect(find.text('Buscar'), findsWidgets);
    expect(find.text('Sugestões e erros'), findsWidgets);
    await foto('08-configuracoes-buscar-sugestoes.png');

    // 09 — Sugestões e erros com rascunho escrito.
    await montar(SugestoesScreen(store: store));
    await prepararFoto();
    expect(find.text('Copiar e abrir @dabar.catolico'), findsWidgets);
    await foto('09-sugestoes.png');

    // 10 — Notificações: Liturgia da manhã às 07:00 ligada.
    await montar(const NotificacoesScreen());
    await prepararFoto();
    expect(find.text('Liturgia do dia'), findsWidgets);
    expect(find.text('07:00'), findsWidgets);
    await foto('10-notificacoes-manha.png');

    // 11 — Feed em espanhol: Palabra del día e Santo del día.
    idiomaAtual.value = IdiomaApp.espanol;
    await montar(ConteudoScreen(store: store));
    await prepararFoto();
    expect(find.text('PALABRA DEL DÍA'), findsWidgets);
    expect(find.text('SANTO DEL DÍA'), findsWidgets);
    await foto('11-feed-espanhol.png');
    idiomaAtual.value = IdiomaApp.portugues;

    tester.takeException();
  });
}
