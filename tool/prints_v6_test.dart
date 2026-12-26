// Prints da 1.1.0 (aprofundamento), fora da suíte padrão:
// ~/workspace/dabar-publico-prints-v6/, um por função nova.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dabar/aprofundamento.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/liturgia.dart';
import 'package:dabar/oracoes.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/voz_leitura.dart';
import 'package:dabar/store.dart';
import 'package:dabar/tempo_liturgico.dart';
import 'package:dabar/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _fontes() async {
  final dir =
      '${Platform.environment['HOME']}/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
  final familias = <String, List<String>>{
    'Roboto': [
      '$dir/Roboto-Regular.ttf',
      '$dir/Roboto-Medium.ttf',
      '$dir/Roboto-Bold.ttf',
      '$dir/Roboto-Black.ttf',
    ],
    'MaterialIcons': ['$dir/MaterialIcons-Regular.otf'],
    'ShemaSerif': [
      '/usr/share/fonts/truetype/noto/NotoSerif-Regular.ttf',
      '/usr/share/fonts/truetype/noto/NotoSerif-Bold.ttf',
      '/usr/share/fonts/truetype/noto/NotoSerif-Italic.ttf',
      '/usr/share/fonts/truetype/noto/NotoSerif-BoldItalic.ttf',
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

class _VozPrint implements VozLeitura {
  @override
  Future<List<VozDoAparelho>> vozes() async => const [];
  @override
  Future<ResultadoVoz> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String vozAparelho = '',
    String? oracaoId,
  }) async => ResultadoVoz.falando;
  @override
  Future<void> parar() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Marcações de exemplo só para o print da página organizada.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    'busca_biblia_recentes': ['luz trevas', 'guardava coração'],
    'shema_biblia_marcacoes_v1': jsonEncode([
      {
        'livro': 'LUK',
        'nome': 'Lucas',
        'abrev': 'Lc',
        'capitulo': 2,
        'numero': 19,
        'texto': 'Maria guardava todas estas coisas, meditando-as no coração.',
        'cor': 0,
        'favorito': true,
        'nota': 'Guardar sem endurecer',
        'atualizadoEm': '2026-12-25T10:00:00.000',
      },
      {
        'livro': 'JHN',
        'nome': 'João',
        'abrev': 'Jo',
        'capitulo': 1,
        'numero': 5,
        'texto': 'A luz brilha nas trevas, e as trevas não a venceram.',
        'cor': 3,
        'nota': '',
        'atualizadoEm': '2026-12-25T09:00:00.000',
      },
      {
        'livro': 'PSA',
        'nome': 'Salmos',
        'abrev': 'Sl',
        'capitulo': 138,
        'numero': 23,
        'texto': 'Sonda-me, ó Deus, e conhece o meu coração.',
        'cor': 4,
        'sublinhado': true,
        'nota': 'Exame da noite',
        'atualizadoEm': '2026-12-25T08:00:00.000',
      },
    ]),
  });
  setUpAll(_fontes);

  testWidgets('prints v6 aprofundamento', (tester) async {
    final dir = Directory(
      '${Platform.environment['HOME']}/workspace/dabar-publico-prints-v6',
    );
    dir.createSync(recursive: true);
    final store = ShemaStore();
    final natal = DateTime(2026, 12, 25);

    Future<void> foto(Widget tela, String nome) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      final chave = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(key: chave, child: tela),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1800)),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final fronteira =
            chave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagem = await fronteira.toImage(pixelRatio: 2);
        final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(dados!.buffer.asUint8List());
      });
    }

    Future<void> fotoInteragindo(
      Widget tela,
      String nome,
      Future<void> Function() interagir,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      final chave = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(key: chave, child: tela),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1200)),
      );
      await tester.pump();
      await interagir();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1200)),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final fronteira =
            chave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagem = await fronteira.toImage(pixelRatio: 2);
        final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(dados!.buffer.asUint8List());
      });
    }

    final biblia = await tester.runAsync(Biblia.carregar);
    final liturgia = liturgiaDoDia(natal);
    final evangelho = evangelhoDoDia(liturgia)!;
    final lectio = lectioDoDia(
      liturgia,
      biblia!.resolver(evangelho.referencia),
    );

    await foto(HomeScreen(store: store), '01-inicio-atalhos.png');
    await foto(
      StoriesCaminhoScreen(store: store, telas: lectio, voz: _VozPrint()),
      '02-lectio-capa.png',
    );
    await foto(
      StoriesCaminhoScreen(store: store, telas: lectio, paginaInicial: 1),
      '03-lectio-ler.png',
    );
    await foto(
      StoriesCaminhoScreen(
        store: store,
        telas: exameGuiado(),
        paginaInicial: 1,
        voz: _VozPrint(),
      ),
      '04-exame.png',
    );
    await foto(CombateScreen(store: store), '05-combate.png');
    await foto(RotinaScreen(store: store, agora: natal), '06-rotina.png');
    await foto(
      StoriesCaminhoScreen(
        store: store,
        voz: _VozPrint(),
        telas: rotinaTelas(
          rotinaManha(tempoPascal: false),
          'A O   A C O R D A R',
        ),
        paginaInicial: 1,
      ),
      '07-rotina-manha.png',
    );
    await foto(CatequeseScreen(store: store, agora: natal), '08-catequese.png');
    await foto(
      StoriesCaminhoScreen(
        store: store,
        telas: catequeseDoArtigo(acervoPerfil.first),
        paginaInicial: 1,
        voz: _VozPrint(),
      ),
      '09-catequese-story.png',
    );
    await foto(
      CaminhoSantoScreen(
        store: store,
        decoracao: decoracaoDoDia(DateTime(2026, 10, 4)),
        santoNome: 'São Francisco de Assis',
      ),
      '10-caminho-santo.png',
    );
    await foto(const LembretesScreen(), '11-lembretes.png');
    await fotoInteragindo(
      BuscaBibliaScreen(store: store),
      '12-busca-biblia.png',
      () async {
        await tester.enterText(find.byType(TextField), 'luz trevas');
        await tester.tap(find.text('Buscar').last);
        await tester.pump(const Duration(milliseconds: 600));
      },
    );
    await fotoInteragindo(
      MarcacoesScreen(store: store),
      '13-marcacoes.png',
      () async {
        // Botão redondo de filtros, embaixo à esquerda.
        await tester.tapAt(const Offset(44, 844 - 44));
        await tester.pump(const Duration(milliseconds: 600));
      },
    );
  });
}
