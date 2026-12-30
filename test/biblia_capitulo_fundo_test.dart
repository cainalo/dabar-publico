// Capítulo da Bíblia (Cainã, 2026-12-28): todos os
// capítulos claros, página inteira — a ilustração é parte
// do desenho do fundo da tela, igual ao conteúdo aberto,
// de ponta a ponta, SEM card (sem margem, sem canto
// arredondado, sem sombra), sobre UMA textura longa clara
// que continua atrás dos versículos. Sem espelho acima do
// topo e sem faixa da base repetida: overscroll ancorado.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ilustração do capítulo é fundo, sem card', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const livro = LivroBiblia(
      codigo: 'GEN',
      nome: 'Gênesis',
      abrev: 'Gn',
      capitulos: [
        ['No princípio, Deus criou os céus e a terra.'],
        ['Assim foram acabados os céus e a terra.'],
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: LeituraBibliaScreen(
          titulo: 'Gênesis 1',
          versiculos: livro.versiculosDoCapitulo(1),
          livro: livro,
          capitulo: 1,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    // A pintura do capítulo ocupa a largura inteira,
    // encostada no topo, com a MESMA geometria do
    // conteúdo aberto (54% da tela) e terminando acima
    // do título (Cainã, 2026-12-27): é fundo, não card.
    final pintura = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/capitulos/gen-01.webp',
    );
    // Página inteira clara: a pintura aparece UMA vez só
    // (sem espelho acima do topo, sem faixas da base) e
    // atrás dela vai o fundo HQ próprio deste capítulo
    // (1024x3072), claro, sem filtro escurecendo a página.
    expect(pintura, findsOneWidget);
    final textura = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName ==
              'assets/fundo_capitulos/gen-01.webp',
    );
    expect(textura, findsOneWidget);
    expect(
      find.ancestor(of: textura, matching: find.byType(ColorFiltered)),
      findsNothing,
      reason: 'capítulo claro, sem tom azul/escuro',
    );
    final rect = tester.getRect(pintura);
    // A textura cobre do topo ao fim do conteúdo.
    final texturaRect = tester.getRect(textura);
    expect(texturaRect.top, 0);
    expect(texturaRect.left, 0);
    expect(texturaRect.right, 390);
    expect(texturaRect.height, greaterThanOrEqualTo(844));
    expect(rect.left, lessThanOrEqualTo(0));
    expect(rect.right, greaterThanOrEqualTo(390));
    expect(rect.top, 0);
    // Arte página inteira 720×900 na largura da tela,
    // título desenhado nela (sem título de código).
    expect(rect.height, closeTo(390 * 900 / 720, 2));

    // Nenhum recorte arredondado de card sobre a pintura.
    expect(
      find.ancestor(of: pintura, matching: find.byType(ClipRRect)),
      findsNothing,
    );

    // Título desenhado na própria arte: código não
    // desenha título nenhum neste capítulo; o leitor de
    // tela ouve livro e capítulo num rótulo só.
    expect(find.bySemanticsLabel('Gênesis'), findsNothing);
    expect(find.bySemanticsLabel('Capítulo 1'), findsNothing);
    expect(find.bySemanticsLabel('Gênesis / Capítulo 1'), findsOneWidget);
    expect(
      find.textContaining('No princípio', findRichText: true),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('livros: card-post 4:5, título na pintura, sem capítulos', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => Biblia.carregar());
    await tester.pumpWidget(
      MaterialApp(theme: shemaTheme(), home: const BibliaScreen()),
    );
    await tester.pumpAndSettle();

    Finder pintura(String codigo) => find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/livros/$codigo.webp',
    );
    final genesis = tester.getRect(pintura('gen'));
    // Card igual ao do Conteúdo: margem lateral, 4:5.
    expect(genesis.left, 18);
    expect(genesis.width, 248);
    // Categoria em rolagem horizontal, cards do mesmo tamanho:
    // Êxodo ao lado, idêntico, espiando na borda.
    final exodo = tester.getRect(pintura('exo'));
    expect(exodo.size, genesis.size);
    expect(exodo.left, greaterThan(genesis.right));
    expect(genesis.width / genesis.height, closeTo(4 / 5, 0.01));
    // Título pintado na imagem: sem texto por cima, sem
    // contagem de capítulos nem de livros da seção.
    expect(find.text('Gênesis'), findsNothing);
    expect(find.bySemanticsLabel('Gênesis'), findsOneWidget);
    expect(find.text('50 capítulos'), findsNothing);
    expect(find.text('5 livros'), findsNothing);
    // Duas páginas: botão NT embaixo, simétrico ao menu.
    expect(
      find.bySemanticsLabel('Passar para o Novo Testamento'),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel('Passar para o Novo Testamento'));
    await tester.pumpAndSettle();
    expect(find.text('AT'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Voltar para o Antigo Testamento'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
