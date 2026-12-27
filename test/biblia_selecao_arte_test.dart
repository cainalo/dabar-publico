// Cainã, 2026-12-27: seleção de versículos individuais (não
// intervalo), referência um a um e arte estilizada para
// Instagram/WhatsApp/story.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/store.dart';
import 'package:dabar/theme.dart';

Versiculo v(int capitulo, int numero, {String livro = 'Gênesis'}) => Versiculo(
  capitulo,
  numero,
  'Texto do versículo $numero do capítulo $capitulo.',
  livroCodigo: 'gen',
  livroNome: livro,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('referência da seleção é um a um, sem intervalo', () {
    expect(referenciaDaSelecao([v(1, 1), v(1, 3), v(1, 5)]), 'Gênesis 1,1.3.5');
    expect(
      referenciaDaSelecao([v(1, 46), v(1, 49), v(2, 7)]),
      'Gênesis 1,46.49; 2,7',
    );
    expect(referenciaDaSelecao([v(1, 1)]), 'Gênesis 1,1');
  });

  testWidgets('segurar e tocar liga só o versículo tocado', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    final versiculos = [for (var i = 1; i <= 6; i++) v(1, i)];
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        scrollBehavior: const RolagemFundoJunto(),
        builder: (context, child) =>
            FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        home: LeituraBibliaScreen(
          titulo: 'Gênesis 1',
          versiculos: versiculos,
          store: store,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // Segura o 1, toca o 4: o 2 e o 3 NÃO entram (sem intervalo).
    await tester.longPress(
      find.textContaining('versículo 1', findRichText: true),
    );
    await tester.pump();
    await tester.tap(find.textContaining('versículo 4', findRichText: true));
    await tester.pump();
    expect(find.textContaining('Gênesis 1,1.4'), findsOneWidget);
    expect(find.text('Arte para partilhar'), findsOneWidget);
    // Tocar de novo no 4 desliga só ele.
    await tester.tap(find.textContaining('versículo 4', findRichText: true));
    await tester.pump();
    expect(find.textContaining('Gênesis 1,1 ·'), findsOneWidget);
  });

  testWidgets('arte do versículo: formatos e compartilhar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        builder: (context, child) =>
            FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        home: ArteVersiculosScreen(versiculos: [v(1, 1), v(1, 3)]),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Post'), findsOneWidget);
    expect(find.text('Story'), findsOneWidget);
    expect(find.text('Quadrado'), findsOneWidget);
    expect(find.text('Compartilhar arte'), findsOneWidget);
    expect(find.text('Salvar na galeria'), findsOneWidget);
    expect(find.textContaining('GÊNESIS 1,1.3'), findsOneWidget);
    await tester.ensureVisible(find.text('Story'));
    await tester.pump();
    await tester.tap(find.text('Story'));
    await tester.pump();
    expect(find.text('Arte clara'), findsNothing);
    // Arte sem imagem/cena (Cainã, 2026-12-27): nenhuma
    // pintura de capítulo/livro nem fundo com cena — só
    // textura impasto, moldura de pinceladas e a logo.
    final assets = tester
        .widgetList<Image>(find.byType(Image))
        .map((w) => w.image)
        .whereType<AssetImage>()
        .map((a) => a.assetName)
        .toList();
    expect(
      assets.where(
        (a) =>
            a.startsWith('assets/capitulos/') ||
            a.startsWith('assets/livros/') ||
            a.contains('palavra') ||
            a.contains('lamparina') ||
            a.contains('capela'),
      ),
      isEmpty,
    );
    expect(assets, contains('assets/capas/impasto-clara-1.webp'));
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
