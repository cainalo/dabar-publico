// Conteúdo (Cainã, 2026-12-27): espelho das publicações
// REAIS do @dabar.catolico — só publicação real com link
// exato, carrosséis inteiros navegáveis no feed, reels reais
// offline reproduzíveis, xadrez como publicado, página
// interna aprofundada PT/ES e pacote de 28/12 ativado
// com os links reais dos posts publicados.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:dabar/conteudo_carrosseis.dart';
import 'package:dabar/idioma.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/theme.dart';

/// Player falso para o teste: inicializa 9:16 e toca/pausa
/// sem plataforma real (o vídeo de verdade é asset offline).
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
      const Duration(seconds: 5);
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Widget buildView(int playerId) => const SizedBox.expand();
}

/// Opacidade-alvo do contador discreto do carrossel
/// (Cainã, 2026-12-28): aparece ao trocar de card, fica
/// ~3 segundos e some — não fica fixo sobre o post.
double _opacidadeContador(WidgetTester tester, String texto) {
  final contador = find.ancestor(
    of: find.text(texto),
    matching: find.byType(AnimatedOpacity),
  );
  expect(contador, findsWidgets, reason: 'contador $texto');
  return tester.widget<AnimatedOpacity>(contador.first).opacity;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => idiomaAtual.value = IdiomaApp.portugues);

  test('só publicação real: link exato, cards reais em arquivo', () {
    expect(publicacoesInstagram.length, 25);
    final links = <String>{};
    for (final p in publicacoesInstagram) {
      expect(p.linkInstagram, isNotNull, reason: p.id);
      expect(
        p.linkInstagram,
        startsWith('https://www.instagram.com/'),
        reason: p.id,
      );
      expect(
        p.linkInstagram,
        contains(p.ehReel ? '/reel/' : '/p/'),
        reason: p.id,
      );
      expect(links.add(p.linkInstagram!), isTrue, reason: p.id);
      if (p.ehReel) {
        // Reel: capa real 9:16 + vídeo real offline (+ b64).
        expect(p.cards.length, 1, reason: p.id);
        expect(File(p.video!).existsSync(), isTrue, reason: p.video);
        expect(
          File(p.video!).lengthSync(),
          greaterThan(10000000),
          reason: p.video,
        );
        // b64 do vídeo partido em .parteNN (limite de 16 MiB
        // do push); o materializador junta e decoda.
        final videoB64 = p.video!
            .replaceFirst('assets/conteudo/', 'assets/conteudo_b64/')
            .replaceFirst('.mp4', '.mp4.b64');
        final partes =
            Directory(videoB64.substring(0, videoB64.lastIndexOf('/')))
                .listSync()
                .where((e) => e.path.contains('video.mp4.b64.parte'))
                .toList();
        expect(partes.length, greaterThanOrEqualTo(2), reason: videoB64);
      } else {
        expect(p.cards.length, greaterThanOrEqualTo(4), reason: p.id);
      }
      for (final card in p.cards) {
        expect(File(card).existsSync(), isTrue, reason: card);
        // Espelho base64 para o repositório/materializador.
        final b64 = card
            .replaceFirst('assets/conteudo/', 'assets/conteudo_b64/')
            .replaceFirst('.webp', '.webp.b64');
        expect(File(b64).existsSync(), isTrue, reason: b64);
      }
      // Pintura interna própria (não é a capa do post) + b64.
      expect(
        File(p.imagemInterna).existsSync(),
        isTrue,
        reason: p.imagemInterna,
      );
      expect(
        File(
          p.imagemInterna
              .replaceFirst(
                'assets/conteudo_interna/',
                'assets/conteudo_interna_b64/',
              )
              .replaceFirst('.webp', '.webp.b64'),
        ).existsSync(),
        isTrue,
        reason: p.id,
      );
      expect(p.legenda, isNotEmpty, reason: p.id);
      expect(p.legendaEs, isNotEmpty, reason: p.id);
      expect(p.aprofundamento.length, greaterThanOrEqualTo(3), reason: p.id);
      expect(p.aprofundamentoEs.length, p.aprofundamento.length, reason: p.id);
      expect(p.fontes, isNotEmpty, reason: p.id);
      expect(p.fontesEs, isNotEmpty, reason: p.id);
    }
    // Mais recente primeiro.
    final datas = [for (final p in publicacoesInstagram) p.data];
    final ordenadas = [...datas]..sort((a, b) => b.compareTo(a));
    expect(datas, ordenadas);
    // Xadrez como publicado: 25–27/12 alternam, com a única
    // emenda real dos reels: a Liturgia de 27/12 (escura)
    // seguiu o reel Palavra do dia (capa escura), porque o
    // pacote de 27/12 começou escuro pela última capa de
    // carrossel de 26/12 (clara), sem contar os reels.
    final recentes = publicacoesInstagram
        .where((p) => p.data.compareTo('2026-12-25') >= 0)
        .toList();
    for (var i = 1; i < recentes.length; i++) {
      if (recentes[i - 1].id == '2026-12-27-liturgia' &&
          recentes[i].id == '2026-12-26-reel-palavra-do-dia') {
        continue;
      }
      expect(
        recentes[i].clara,
        isNot(recentes[i - 1].clara),
        reason: '${recentes[i - 1].id} -> ${recentes[i].id}',
      );
    }
    // Reels de 26/12 na posição real da grade: depois dos
    // carrosséis de 26/12, antes de 27/12; no feed (mais
    // recente primeiro, depois do pacote de 28/12):
    // Palavra, Estêvão, Caminho.
    final ids = [for (final p in publicacoesInstagram) p.id];
    expect(ids.sublist(0, 4), [
      '2026-12-28-noticia-angelus',
      '2026-12-28-palavra-raquel',
      '2026-12-28-santos-inocentes',
      '2026-12-28-liturgia',
    ]);
    expect(ids.sublist(8, 11), [
      '2026-12-26-reel-palavra-do-dia',
      '2026-12-26-reel-santo-estevao',
      '2026-12-26-reel-o-que-e-o-caminho',
    ]);
    expect(ids[7], '2026-12-27-liturgia');
    expect(ids[11], '2026-12-26-noticia-urbi-et-orbi');
  });

  test('28/12 ativado: links reais, topo do feed, xadrez', () {
    final pacote = publicacoesInstagram.sublist(0, 4);
    expect(
      {for (final p in pacote) p.id: p.linkInstagram},
      {
        '2026-12-28-noticia-angelus':
            'https://www.instagram.com/p/DhfYD3MG-41/',
        '2026-12-28-palavra-raquel': 'https://www.instagram.com/p/DhfXpzKG93h/',
        '2026-12-28-santos-inocentes':
            'https://www.instagram.com/p/DhfXNccGxBA/',
        '2026-12-28-liturgia': 'https://www.instagram.com/p/DhfW2LRG-SC/',
      },
    );
    // Clara, escura, clara, escura — e emenda com o Angelus
    // de 27/12 (claro) logo abaixo.
    expect([for (final p in pacote) p.clara], [true, false, true, false]);
    expect(publicacoesInstagram[4].id, '2026-12-27-noticia-angelus');
    expect(publicacoesInstagram[4].clara, isTrue);
    for (final p in pacote) {
      expect(p.data, '2026-12-28', reason: p.id);
      for (final card in p.cards) {
        expect(File(card).existsSync(), isTrue, reason: card);
      }
      expect(
        File(p.imagemInterna).existsSync(),
        isTrue,
        reason: p.imagemInterna,
      );
    }
  });

  test('idioma persiste no aparelho', () async {
    SharedPreferences.setMockInitialValues({});
    await definirIdioma(IdiomaApp.espanol);
    expect(idiomaAtual.value, IdiomaApp.espanol);
    idiomaAtual.value = IdiomaApp.portugues;
    await carregarIdioma();
    expect(idiomaAtual.value, IdiomaApp.espanol);
    await definirIdioma(IdiomaApp.portugues);
  });

  testWidgets('feed: capas reais 4:5, sem título de página no topo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: shemaTheme(), home: const ConteudoScreen()),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Conteúdo'), findsNothing);
    final capa = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == publicacoesInstagram.first.capa,
    );
    expect(capa, findsOneWidget);
    final tamanho = tester.getSize(capa);
    expect(tamanho.width / tamanho.height, closeTo(4 / 5, 0.01));
  });

  testWidgets(
    'interna: pintura própria, sem cards do post; modal abre e fecha',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final publicacao = publicacoesInstagram.first;
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: PublicacaoConteudoScreen(publicacao: publicacao),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(publicacao.titulo), findsOneWidget);
      // Conjunto único no fim (Cainã, 2026-12-28): nada
      // duplicado no topo, em PT nem em ES (abaixo).
      expect(find.text('Ver este post no Instagram'), findsOneWidget);
      expect(find.text('Ver a publicação'), findsOneWidget);
      // A pintura interna é a própria do conteúdo; nenhum
      // card do post aparece na página interna.
      final imagens = tester
          .widgetList<Image>(find.byType(Image))
          .map((w) => (w.image as AssetImage).assetName)
          .toList();
      expect(imagens, contains(publicacao.imagemInterna));
      for (final card in publicacao.cards) {
        expect(imagens, isNot(contains(card)), reason: card);
      }
      // Botão abre o carrossel real em modal por cima.
      await tester.ensureVisible(find.text('Ver a publicação').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver a publicação').first);
      await tester.pumpAndSettle();
      expect(find.text('1/5'), findsOneWidget);
      // Contador discreto: nasce escondido, aparece ao
      // trocar de card e some depois de ~3 segundos.
      expect(_opacidadeContador(tester, '1/5'), 0);
      expect(find.text('Legenda da publicação'), findsOneWidget);
      final modal = find.byType(PageView).last;
      await tester.drag(modal, const Offset(-320, 0));
      await tester.pumpAndSettle();
      expect(find.text('2/5'), findsOneWidget);
      expect(_opacidadeContador(tester, '2/5'), 1);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 400));
      expect(_opacidadeContador(tester, '2/5'), 0);
      await tester.drag(modal, const Offset(-320, 0));
      await tester.pumpAndSettle();
      expect(find.text('3/5'), findsOneWidget);
      expect(_opacidadeContador(tester, '3/5'), 1);
      // Fechar volta à página interna.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('3/5'), findsNothing);
      expect(find.text(publicacao.titulo), findsOneWidget);
    },
  );

  testWidgets('conteúdo em espanhol acompanha o idioma', (tester) async {
    idiomaAtual.value = IdiomaApp.espanol;
    final publicacao = publicacoesInstagram.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: PublicacaoConteudoScreen(publicacao: publicacao),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(publicacao.tituloEs), findsOneWidget);
    expect(find.text('Ver esta publicación en Instagram'), findsOneWidget);
    expect(find.text('Ver la publicación'), findsOneWidget);
  });

  testWidgets('feed: carrossel arrastável, contador discreto e fitilho modal', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: shemaTheme(), home: const ConteudoScreen()),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // Contador discreto (Cainã, 2026-12-28): começa
    // escondido no card 1, aparece ao trocar de card,
    // fica ~3 segundos e some. Não fica fixo.
    expect(find.text('1/5'), findsWidgets);
    expect(_opacidadeContador(tester, '1/5'), 0);
    final carrossel = find.byType(PageView).first;
    await tester.drag(carrossel, const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(find.text('2/5'), findsOneWidget);
    expect(_opacidadeContador(tester, '2/5'), 1);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 400));
    expect(_opacidadeContador(tester, '2/5'), 0);
    await tester.drag(carrossel, const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(find.text('3/5'), findsOneWidget);
    expect(_opacidadeContador(tester, '3/5'), 1);

    // Fitilho do post em foco: puxar a pontinha por
    // baixo do post abre o modal com curtir, comentar,
    // compartilhar e Aprofundar (Cainã, 2026-12-28).
    // Centraliza o post no feed: em foco, ele levanta e
    // o fitilho sai por baixo dele.
    Finder fitilhoVisivel() {
      for (final e in find.byKey(const ValueKey('fitilho-post')).evaluate()) {
        final candidato = find.byWidget(e.widget);
        final opacidade = find.ancestor(
          of: candidato,
          matching: find.byType(AnimatedOpacity),
        );
        if (opacidade.evaluate().isNotEmpty &&
            tester.widget<AnimatedOpacity>(opacidade.first).opacity == 1) {
          final rect = tester.getRect(candidato);
          // O fitilho DESTE post: pontinha logo abaixo
          // do carrossel dele, dentro da tela.
          final rectCarrossel = tester.getRect(carrossel);
          if (rect.top > 90 &&
              rect.bottom < 760 &&
              (rect.bottom - rectCarrossel.bottom).abs() < 80) {
            return candidato;
          }
        }
      }
      return find.byKey(const ValueKey('fitilho-post')).first;
    }

    bool temFitilhoVisivel() {
      final candidato = fitilhoVisivel();
      final opacidade = find.ancestor(
        of: candidato,
        matching: find.byType(AnimatedOpacity),
      );
      return opacidade.evaluate().isNotEmpty &&
          tester.widget<AnimatedOpacity>(opacidade.first).opacity == 1;
    }

    for (var i = 0; i < 8 && !temFitilhoVisivel(); i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -120));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(temFitilhoVisivel(), isTrue, reason: 'fitilho no post em foco');
    final fitilho = fitilhoVisivel();
    final rectFitilho = tester.getRect(fitilho);
    await tester.dragFrom(
      Offset(rectFitilho.right - 16, rectFitilho.bottom - 10),
      const Offset(0, 90),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.byKey(const ValueKey('modal-fitilho')), findsOneWidget);
    expect(find.text('Curtir'), findsOneWidget);
    expect(find.text('Compartilhar'), findsOneWidget);
    expect(find.text('Aprofundar'), findsOneWidget);
    expect(find.text('Comentários'), findsOneWidget);
    // Aprofundar fecha o modal e abre a interna inteira.
    await tester.tap(find.text('Aprofundar'));
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('modal-fitilho')), findsNothing);
    expect(find.text(publicacoesInstagram.first.titulo), findsOneWidget);
    expect(find.text('Ver este post no Instagram'), findsOneWidget);
  });

  testWidgets('reel: interna sem player; modal toca/pausa e fecha', (
    tester,
  ) async {
    VideoPlayerPlatform.instance = _PlayerFalso();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final reel = publicacoesInstagram.firstWhere(
      (p) => p.id == '2026-12-26-reel-palavra-do-dia',
    );
    expect(reel.ehReel, isTrue);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: PublicacaoConteudoScreen(publicacao: reel),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Ver este reel no Instagram'), findsOneWidget);
    expect(find.text('Ver o reel'), findsOneWidget);
    expect(find.text(reel.titulo), findsOneWidget);
    // Sem capa/player do post na interna: só pintura própria.
    final imagens = tester
        .widgetList<Image>(find.byType(Image))
        .map((w) => (w.image as AssetImage).assetName)
        .toList();
    expect(imagens, contains(reel.imagemInterna));
    expect(imagens, isNot(contains(reel.capa)));
    await tester.ensureVisible(find.text('Ver o reel').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver o reel').first);
    await tester.pumpAndSettle();
    expect(find.text('O roteiro do reel'), findsOneWidget);
    // Modal em foco: autoplay sem som (selo de mudo visível).
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.pause), findsWidgets);
    expect(find.byIcon(Icons.volume_off), findsOneWidget);
    // Primeiro toque liga o som; segundo pausa.
    await tester.tapAt(const Offset(195, 330));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.volume_off), findsNothing);
    expect(find.byIcon(Icons.pause), findsWidgets);
    await tester.tapAt(const Offset(195, 330));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.play_arrow), findsWidgets);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('O roteiro do reel'), findsNothing);
    expect(find.text(reel.titulo), findsOneWidget);
  });

  testWidgets('reel no feed tem botão Aprofundar próprio', (tester) async {
    VideoPlayerPlatform.instance = _PlayerFalso();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: shemaTheme(), home: const ConteudoScreen()),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(
      find.text('Aprofundar'),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Aprofundar'), findsWidgets);
    await tester.ensureVisible(find.text('Aprofundar').first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 140));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aprofundar').first);
    // O toque espera a janela do duplo toque de curtir
    // do post social antes de abrir a interna.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Ver este reel no Instagram'), findsOneWidget);
  });

  testWidgets('feed vivo: reel em foco autoplay sem som, fora pausa', (
    tester,
  ) async {
    VideoPlayerPlatform.instance = _PlayerFalso();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: shemaTheme(), home: const ConteudoScreen()),
    );
    await tester.pump(const Duration(milliseconds: 600));
    // Rola até o primeiro reel ficar no centro da tela.
    await tester.scrollUntilVisible(
      find.text('Aprofundar'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Aprofundar').first);
    await tester.pumpAndSettle();
    // Ajusta até o reel centralizar e entrar em foco.
    for (
      var i = 0;
      i < 14 && find.byIcon(Icons.volume_off).evaluate().isEmpty;
      i++
    ) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -90));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 250));
    }
    // Autoplay em foco, sem som: pausa e selo de mudo.
    expect(find.byIcon(Icons.volume_off), findsWidgets);
    // Rola para longe: o reel sai de foco e pausa (some o mudo
    // tocando; volta o play grande).
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -700));
      await tester.pumpAndSettle();
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.volume_off), findsNothing);
  });
}
