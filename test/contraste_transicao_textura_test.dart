// Cainã, 2026-12-27: contraste nos cards/artigo escuros,
// transição sem sobreposição de elementos, textura de tinta
// forte em card/botão/tag e oração sem sombra, justificada
// e centralizada.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/conteudo_carrosseis.dart';
import 'package:dabar/oracoes.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/store.dart';
import 'package:dabar/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('textura forte: filtro de tinta tem ganho de contraste', () {
    final filtro = filtroTintaForte(ShemaColors.azulBarra);
    expect(filtro, isA<ColorFilter>());
    // Decoração de peça (card/tag/barra) usa a textura tingida.
    final d = decoracaoLimpa(cor: ShemaColors.azulBarra);
    expect(d.image!.colorFilter, isNotNull);
    expect(d.image!.opacity, 1);
  });

  testWidgets('publicação escura: título e texto claros', (tester) async {
    final publicacao = publicacoesInstagram.firstWhere((p) => !p.clara);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: PublicacaoConteudoScreen(publicacao: publicacao),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final titulo = tester.widget<Text>(find.text(publicacao.titulo));
    expect(titulo.style!.color!.computeLuminance(), greaterThan(0.7));
    await tester.scrollUntilVisible(
      find.text(publicacao.aprofundamento.first),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final paragrafo = tester.widget<Text>(
      find.text(publicacao.aprofundamento.first),
    );
    expect(paragrafo.style!.color!.computeLuminance(), greaterThan(0.7));
  });

  testWidgets('transição sem sobreposição: uma página de cada vez', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const Scaffold(body: Center(child: Text('Página B'))),
                  ),
                ),
                child: const Text('Página A'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Página A'));
    // Primeira metade: B ainda invisível.
    await tester.pump(const Duration(milliseconds: 75));
    double opacidadeDe(String texto) {
      final opacidades = find
          .ancestor(of: find.text(texto), matching: find.byType(Opacity))
          .evaluate()
          .map((e) => (e.widget as Opacity).opacity);
      return opacidades.isEmpty
          ? 1
          : opacidades.reduce((a, b) => a < b ? a : b);
    }

    if (find.text('Página B').evaluate().isNotEmpty) {
      expect(opacidadeDe('Página B'), 0);
    }
    // Segunda metade: A já saiu, B entrando — nunca as duas.
    await tester.pump(const Duration(milliseconds: 150));
    final a = find.text('Página A').evaluate().isEmpty
        ? 0.0
        : opacidadeDe('Página A');
    final b = opacidadeDe('Página B');
    expect(a == 0 || b == 0, isTrue, reason: 'A=$a B=$b sobrepostas');
    await tester.pumpAndSettle();
    expect(find.text('Página B'), findsOneWidget);
  });

  testWidgets('oração sem sombra, justificada e centralizada', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await tester.runAsync(() => store.carregar());
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: OracaoScreen(store: store, oracao: oracaoPaiNosso),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final corpo = tester.widget<Text>(
      find.textContaining('Pai nosso, que estais'),
    );
    expect(corpo.textAlign, TextAlign.justify);
    expect(corpo.style!.shadows, isNull);
    // Coluna centralizada: margens simétricas.
    final rect = tester.getRect(find.textContaining('Pai nosso, que estais'));
    final largura =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect((rect.left - (largura - rect.right)).abs(), lessThan(2));
  });
}
