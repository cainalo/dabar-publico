// Prints da tela de atualização e do tour (fora da suíte padrão).
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dabar/store.dart';
import 'package:dabar/theme.dart';
import 'package:dabar/update.dart';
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
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({});
  setUpAll(_fontes);

  testWidgets('prints atualizacao e tour', (tester) async {
    final dir = Directory(
      '${Platform.environment['HOME']}/workspace/dabar-publico-prints-update',
    );
    dir.createSync(recursive: true);
    // Novidades reais do NOVIDADES.md da 1.1.0+2, pelo mesmo
    // parser que lê o corpo da release.
    final novidades = novidadesDaRelease(
      File('NOVIDADES.md').readAsStringSync(),
    );
    expect(novidades.length, 8);
    final atualizacao = AtualizacaoInfo(
      versao: '1.0.0+1',
      urlDownload: 'https://example.invalid/Dabar.apk',
      novidades: novidades,
    );

    Future<void> capturar(GlobalKey chave, String nome) async {
      await tester.runAsync(() async {
        final fronteira =
            chave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagem = await fronteira.toImage(pixelRatio: 2);
        final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(dados!.buffer.asUint8List());
      });
    }

    Future<GlobalKey> foto(Widget tela, String nome) async {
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
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 900)),
      );
      await tester.pump();
      await capturar(chave, nome);
      return chave;
    }

    await foto(
      TelaAtualizacao(atualizacao: atualizacao, store: ShemaStore()),
      '01-atualizacao.png',
    );

    // Baixando: baixador falso que avisa progresso e não termina.
    final pendente = Completer<File>();
    final chaveBaixando = await foto(
      TelaAtualizacao(
        atualizacao: atualizacao,
        store: ShemaStore(),
        pastaApk: Directory.systemTemp,
        baixadorApk: (url, destino, {aoProgresso}) {
          aoProgresso?.call(42 * 1024 * 1024, 100 * 1024 * 1024);
          return pendente.future;
        },
      ),
      '02-antes-de-baixar.png',
    );
    await tester.tap(find.text('Baixar atualização'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Baixando'), findsWidgets);
    await capturar(chaveBaixando, '03-baixando.png');

    await foto(
      TourAtualizacao(versao: '1.0.0', novidades: novidades),
      '04-tour.png',
    );
  });
}
