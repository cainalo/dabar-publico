// Prints REAIS do app público renderizado pelo Flutter
// (pedido do Cainã, 2026-12-26: nada de exemplo composto).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/capela_secreta.dart';
import 'package:dabar/conteudo_acervo.dart';
import 'package:dabar/marca.dart';
import 'package:dabar/oracoes.dart';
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

  testWidgets('prints reais impasto', (tester) async {
    final dir = Directory('/home/hatch/workspace/dabar-publico-prints-reais')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    ShemaSom.instancia.ligado = false;

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;

    Future<void> foto(String nome) async {
      // Intercala tempo real e pumps: imagem em base64 precisa
      // ler o asset, decodificar e reconstruir — uma espera só
      // capturava santo/terço ainda sem pintura.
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

    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: AberturaShema(aoEntrar: () {}, agora: DateTime(2026, 12, 26)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('00-entrada-vld-real.png');

    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: HomeScreen(store: store, agora: DateTime(2026, 12, 26)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('01-liturgia-real.png');

    // Barra inferior: 4 ícones (Liturgia, Conteúdo, Orações,
    // Bíblia), sem Preparações.
    final nomes = [
      '02-conteudo-real.png',
      '03-oracoes-real.png',
      '04-biblia-real.png',
    ];
    for (var i = 1; i <= 3; i++) {
      await tester.tapAt(Offset(390 * (i + 0.5) / 4, 844 - 92));
      for (var j = 0; j < 20; j++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await foto(nomes[i - 1]);
    }
    // Bíblia em duas páginas: botão lateral passa pro Novo
    // Testamento e volta pro Antigo.
    await tester.tap(find.bySemanticsLabel('Passar para o Novo Testamento'));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('04c-biblia-novo-testamento-real.png');
    await tester.tap(find.bySemanticsLabel('Voltar para o Antigo Testamento'));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Menu flutuante da Bíblia aberto.
    await tester.tap(find.byIcon(Icons.menu));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('04b-biblia-menu-flutuante-real.png');
    await tester.tap(find.byIcon(Icons.close));
    for (var j = 0; j < 10; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Bíblia: abrir Gênesis (capítulos) e conferir ícones/logo.
    await tester.tap(find.bySemanticsLabel('Gênesis'));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('05-biblia-capitulos-real.png');
    await tester.tap(find.text('1').first);
    for (var j = 0; j < 24; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('05b-biblia-capitulo-ilustrado-real.png');
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -420),
    );
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('05c-biblia-capitulo-rolado-real.png');
    // Voltar (capítulo -> capítulos -> Bíblia) e abrir
    // Configurações pelo ícone do topo. Rolar de volta ao
    // topo para o cabeçalho reaparecer antes de tocar.
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, 900),
    );
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.byIcon(Icons.settings).first);
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('06-configuracoes-real.png');
    // Conteúdo: abrir o primeiro artigo aprofundado.
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: ConteudoScreen(store: store),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // Card escuro do Conteúdo: título/introdução claros e
    // legíveis sobre o véu preto (contraste, Cainã 2026-12-27).
    await tester.drag(find.byType(ListView).last, const Offset(0, -560));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('02f-conteudo-card-escuro-real.png');
    await tester.drag(find.byType(ListView).last, const Offset(0, 560));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Filtro do Conteúdo em menu flutuante aberto.
    await tester.tapAt(const Offset(46, 680));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('02c-conteudo-filtro-flutuante-real.png');
    await tester.tapAt(const Offset(46, 680));
    for (var j = 0; j < 10; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.text('O presépio nasceu numa gruta'));
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('02b-artigo-conteudo-real.png');
    // Artigo rolado: imagem, textura e texto rolam juntos (tela comprida).
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -520),
    );
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('02d-artigo-rolado-real.png');
    // Artigo de capa escura: véu preto sobre a imagem expandida.
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: ArtigoConteudoScreen(artigo: acervoPerfil[1]),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('02e-artigo-escuro-real.png');
    // Terço numa Ave Maria da dezena: contagem e Ouvir sempre.
    store.perfil.vozAutomaticaTerco = true;
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: TercoScreen(
          store: store,
          conjunto: ConjuntoMisterios.gozosos,
          passoInicial: 18,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('07-terco-real.png');
    // Folha da marca nova (wordmarks) para aprovação.
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: const Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: ArteEntradaVld(tamanho: 230)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('08-wordmark-entrada-real.png');

    // Oração aberta e santo do dia/história: contraste e formato.
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: OracaoScreen(store: store, oracao: oracaoPaiNosso),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('09-oracao-real.png');
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: SantoScreen(
          store: store,
          decoracao: decoracaoDoDia(DateTime(2026, 12, 26)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('10-santo-real.png');
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: HistoriaSantoScreen(
          decoracao: decoracaoDoDia(DateTime(2026, 12, 26)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await foto('11-historia-santo-real.png');
    // Arte estilizada do versículo para partilhar.
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: const ArteVersiculosScreen(
          versiculos: [
            Versiculo(
              1,
              1,
              'No princípio, Deus criou os céus e a terra.',
              livroCodigo: 'gen',
              livroNome: 'Gênesis',
            ),
            Versiculo(
              1,
              3,
              'Disse Deus: “Haja luz”, e houve luz.',
              livroCodigo: 'gen',
              livroNome: 'Gênesis',
            ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('12-arte-versiculo-real.png');

    // Capela secreta: vela e Palavra no escuro.
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: const CapelaSecretaScreen(
          versiculoFixo: Versiculo(
            1,
            5,
            'A luz brilha nas trevas, e as trevas não a venceram.',
            livroCodigo: 'JHN',
            livroNome: 'João',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('13-capela-secreta-real.png');

    // Amostra 2026-12-27: Juízes 21 (pintura nova, títulos
    // cursivos) e arte de partilhar versículo.
    final bibliaAmostra = await Biblia.carregar();
    final juizes = bibliaAmostra.porCodigo('JDG')!;
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: LeituraBibliaScreen(
          titulo: 'Juízes 21',
          versiculos: juizes.versiculosDoCapitulo(21),
          livro: juizes,
          capitulo: 21,
          store: store,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('05d-juizes-21-real.png');
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -500),
    );
    for (var j = 0; j < 20; j++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('05e-juizes-21-rolado-real.png');

    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(
          key: chave,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
        home: ArteVersiculosScreen(
          versiculos: juizes.versiculosDoCapitulo(21).take(2).toList(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('15-arte-versiculo-real.png');

    // Tela vermelha dos gestos: cruz pintada em dourado.
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) =>
            RepaintBoundary(key: chave, child: child ?? const SizedBox()),
        home: TelaGestosSecretos(
          tracosFixos: [
            [
              for (var i = 0; i <= 20; i++)
                Offset(195 + (i.isEven ? 2 : -2), 90 + i * 32.0),
            ],
            [
              for (var i = 0; i <= 20; i++)
                Offset(45 + i * 15.0, 255 + (i.isEven ? 2 : -2)),
            ],
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('14-tela-vermelha-gestos-real.png');
    tester.takeException();
  });
}
