import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/theme.dart';

void main() {
  testWidgets('fundo impasto rola junto na vertical e fica fixo no lateral', (
    tester,
  ) async {
    final controlador = PageController();
    await tester.pumpWidget(
      MaterialApp(
        home: FundoImpastoApp(
          child: PageView(
            controller: controlador,
            children: [
              ListView.builder(
                itemCount: 40,
                itemBuilder: (_, i) => SizedBox(height: 80, child: Text('A$i')),
              ),
              ListView.builder(
                itemCount: 40,
                itemBuilder: (_, i) => SizedBox(height: 80, child: Text('B$i')),
              ),
            ],
          ),
        ),
      ),
    );
    double desloc() =>
        tester.widget<FundoImpasto>(find.byType(FundoImpasto)).desloc;
    expect(desloc(), 0);
    await tester.drag(find.text('A2'), const Offset(0, -300));
    await tester.pumpAndSettle();
    final aposVertical = desloc();
    expect(aposVertical, lessThan(-100));
    // Troca lateral: fundo fica na mesma posição.
    controlador.jumpToPage(1);
    await tester.pumpAndSettle();
    expect(desloc(), aposVertical);
    // Rolar a página nova move o fundo a partir dali.
    await tester.drag(find.text('B2'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(desloc(), lessThan(aposVertical - 50));
  });

  testWidgets('página dos livros: fundo rola junto, não flutuante', (
    tester,
  ) async {
    // Estrutura real da Bíblia: PageView principal > página >
    // PageView AT/NT > lista vertical dos livros (depth 2).
    await tester.pumpWidget(
      MaterialApp(
        home: FundoImpastoApp(
          child: PageView(
            children: [
              PageView(
                children: [
                  ListView.builder(
                    itemCount: 40,
                    itemBuilder: (_, i) =>
                        SizedBox(height: 80, child: Text('Livro $i')),
                  ),
                  const SizedBox.shrink(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    double desloc() =>
        tester.widget<FundoImpasto>(find.byType(FundoImpasto)).desloc;
    expect(desloc(), 0);
    await tester.drag(find.text('Livro 2'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(desloc(), lessThan(-100));
  });

  test('peça de tinta: decoração tem textura impasto tingida', () {
    final d = decoracaoLimpa(cor: ShemaColors.azulBarra);
    expect(d.image, isNotNull);
    expect(d.image!.colorFilter, isNotNull);
  });
}
