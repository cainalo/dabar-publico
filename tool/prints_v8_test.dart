// Prints da 1.1.0 (aprofundamento), fora da suíte padrão:
// ~/workspace/dabar-publico-prints-v8/, um por função nova.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dabar/screens.dart';
import 'package:dabar/store.dart';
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

  testWidgets('prints v8', (tester) async {
    final dir = Directory('${Platform.environment['HOME']}/workspace/dabar-publico-prints-v8');
    dir.createSync(recursive: true);
    final store = ShemaStore();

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


    await foto(HomeScreen(store: store), '01-inicio.png');
    await foto(FerramentasScreen(store: store, aoIr: (_) {}), '02-ferramentas.png');
    await foto(HomeScreen(store: store, paginaInicial: PaginaDabar.conteudo), '03-feed-tags.png');
    await foto(ArtigoScreen(artigo: acervoPerfil.first, store: store), '04-publicacao-aberta.png');
  });
}
