// Capítulo da Bíblia (Cainã, 2026-12-27): a ilustração é
// parte do desenho do fundo da tela, igual ao conteúdo
// aberto — de ponta a ponta, SEM card (sem margem, sem
// canto arredondado, sem sombra), fundindo na textura
// impasto que continua atrás dos versículos.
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
    expect(pintura, findsOneWidget);
    final rect = tester.getRect(pintura);
    expect(rect.left, lessThanOrEqualTo(0));
    expect(rect.right, greaterThanOrEqualTo(390));
    expect(rect.top, 0);
    expect(rect.height, closeTo(844 * 0.54, 2));

    // Nenhum recorte arredondado de card sobre a pintura.
    expect(
      find.ancestor(of: pintura, matching: find.byType(ClipRRect)),
      findsNothing,
    );

    // Título na tela comprida, abaixo do desenho, e o
    // versículo sobre a textura que continua.
    expect(find.bySemanticsLabel('Gênesis'), findsOneWidget);
    // O título começa onde o desenho termina, sem a
    // pintura passar por baixo dele.
    final titulo = tester.getRect(find.bySemanticsLabel('Gênesis'));
    expect(titulo.top, greaterThanOrEqualTo(rect.bottom - 1));
    expect(find.bySemanticsLabel('Capítulo 1'), findsOneWidget);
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
    // Duas páginas: botão lateral passa pro Novo Testamento.
    expect(
      find.bySemanticsLabel('Passar para o Novo Testamento'),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel('Passar para o Novo Testamento'));
    await tester.pumpAndSettle();
    expect(find.text('Novo Testamento'), findsOneWidget);
    expect(find.text('Evangelhos e Atos'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Voltar para o Antigo Testamento'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
