// Fundo longo (Cainã, 2026-12-28, aprovado e integrado):
// TODAS as internas do Conteúdo usam UMA textura longa
// única grudada no topo e no fim da página — sem faixa de
// 28px copiada/espelhada, sem bloco repetido e sem
// espelho da pintura — com overscroll ancorado (topo no
// topo, fim no fim, só estica um pouco).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/conteudo_carrosseis.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/theme.dart';

const _fundoLongo = 'assets/fundo/impasto-longo-amostra-angelus.webp';
const _blocoAntigo = 'assets/fundo/impasto-bloco-tela-amostra.webp';

Finder _imagem(String asset) => find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is AssetImage &&
      (w.image as AssetImage).assetName == asset,
);

Future<void> _montar(WidgetTester tester, PublicacaoInstagram pub) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      scrollBehavior: const RolagemFundoJunto(),
      theme: shemaTheme(),
      builder: (context, child) =>
          FundoImpastoApp(child: child ?? const SizedBox.shrink()),
      home: PublicacaoConteudoScreen(publicacao: pub),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

ScrollPosition _posicao(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).first).position;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fundo longo único, grudado no topo e no fim', (tester) async {
    final pub = publicacoesInstagram.firstWhere(
      (p) => p.id == '2026-12-27-noticia-angelus',
    );
    expect(pub.id, '2026-12-27-noticia-angelus');
    await _montar(tester, pub);

    // Uma textura longa só e a pintura uma vez (sem
    // espelho acima do topo, sem faixas, sem o bloco
    // repetido da amostra antiga).
    expect(_imagem(_fundoLongo), findsOneWidget);
    expect(_imagem(_blocoAntigo), findsNothing);
    expect(_imagem(pub.imagemInterna), findsOneWidget);
    // Interna clara: textura sem filtro de tom escuro.
    expect(
      find.ancestor(
        of: _imagem(_fundoLongo),
        matching: find.byType(ColorFiltered),
      ),
      findsNothing,
    );

    // Topo da pintura e da textura grudados no topo da
    // tela; a textura cobre a largura e passa da tela.
    final alturaArte = 390 * 900 / 720;
    expect(tester.getRect(_imagem(pub.imagemInterna)).top, 0);
    expect(
      tester.getRect(_imagem(pub.imagemInterna)).height,
      closeTo(alturaArte, 1),
    );
    final fundo = tester.getRect(_imagem(_fundoLongo));
    expect(fundo.top, 0);
    expect(fundo.height, greaterThan(844));
    expect(fundo.left, 0);
    expect(fundo.right, 390);

    // Fim da textura grudado no fim do conteúdo: rolando
    // até o fim, o fim dela encosta no fim da tela, sem
    // sobrar fundo abaixo do conteúdo.
    final pos = _posicao(tester);
    pos.jumpTo(pos.maxScrollExtent);
    await tester.pump();
    expect(
      tester.getRect(_imagem(_fundoLongo)).bottom,
      closeTo(844, 1),
      reason: 'textura cobre até o fim da página, sem sobra',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('overscroll ancorado no topo e no fim', (tester) async {
    await _montar(
      tester,
      publicacoesInstagram.firstWhere(
        (p) => p.id == '2026-12-27-noticia-angelus',
      ),
    );
    final pos = _posicao(tester);

    // Puxar para baixo no topo: o conteúdo NÃO desce
    // (pixels fica 0, pintura grudada no topo) — só o
    // esticão ancorado aparece.
    final gestoTopo = await tester.startGesture(const Offset(195, 470));
    for (var i = 0; i < 15; i++) {
      await gestoTopo.moveBy(const Offset(0, 24));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(pos.pixels, 0, reason: 'topo não desgruda nem desce');
    expect(
      tester
          .getRect(
            _imagem(
              publicacoesInstagram
                  .firstWhere((p) => p.id == '2026-12-27-noticia-angelus')
                  .imagemInterna,
            ),
          )
          .top,
      0,
    );
    await gestoTopo.up();
    await tester.pumpAndSettle();
    expect(pos.pixels, 0);

    // Puxar para cima no fim: idem, fim grudado no fim.
    pos.jumpTo(pos.maxScrollExtent);
    await tester.pump();
    final gestoFim = await tester.startGesture(const Offset(195, 420));
    for (var i = 0; i < 15; i++) {
      await gestoFim.moveBy(const Offset(0, -24));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(
      pos.pixels,
      closeTo(pos.maxScrollExtent, 0.5),
      reason: 'fim não desgruda nem sobe continuando a textura',
    );
    expect(tester.getRect(_imagem(_fundoLongo)).bottom, closeTo(844, 1));
    await gestoFim.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('interna seguinte também página inteira ancorada', (
    tester,
  ) async {
    // Aprovado para todas: a interna seguinte (escura)
    // também tem textura longa única, pintura uma vez e
    // overscroll ancorado — nada de espelho/faixas nem
    // elástico de antes.
    final pub = publicacoesInstagram[1];
    await _montar(tester, pub);
    expect(_imagem(_fundoLongo), findsOneWidget);
    expect(_imagem(_blocoAntigo), findsNothing);
    expect(_imagem(pub.imagemInterna), findsOneWidget);
    expect(tester.getRect(_imagem(pub.imagemInterna)).top, 0);
    final pos = _posicao(tester);
    final gesto = await tester.startGesture(const Offset(195, 470));
    for (var i = 0; i < 10; i++) {
      await gesto.moveBy(const Offset(0, 24));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(pos.pixels, 0, reason: 'topo grudado, não desce');
    await gesto.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
