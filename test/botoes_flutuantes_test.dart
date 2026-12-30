// Regra dos botões flutuantes (Cainã, 2026-12-27): menu à
// esquerda menor e perto da barra; voltar à direita acima
// da barra, mesmo tamanho, sem seta no topo.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/theme.dart';

void main() {
  testWidgets('voltar fica embaixo à direita, nada no topo', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        navigatorObservers: [ObservadorRotaAtual()],
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(
                      body: Column(children: [Cabecalho(titulo: 'Detalhe')]),
                    ),
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    final voltar = find.byIcon(Icons.arrow_back);
    expect(voltar, findsOneWidget);
    final centro = tester.getCenter(voltar);
    // Direita e embaixo, logo acima da barra inferior.
    expect(centro.dx, greaterThan(390 - 18 - tamanhoBotaoFlutuante));
    expect(centro.dy, greaterThan(844 - baseBotoesFlutuantes - 60));
    expect(centro.dy, lessThan(844 - baseBotoesFlutuantes + 10));
    // Tamanho discreto padrão.
    final tamanho = tester.getSize(
      find.ancestor(of: voltar, matching: find.byType(Vidro)).first,
    );
    // 56 + fio de borda do vidro dos dois lados.
    expect(tamanho.width, closeTo(tamanhoBotaoFlutuante, 4));
    expect(tamanho.height, closeTo(tamanhoBotaoFlutuante, 4));
  });

  testWidgets('voltar arrasta sem segurar e volta ao retornar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        navigatorObservers: [ObservadorRotaAtual()],
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: Column(
                        children: [
                          const Cabecalho(titulo: 'Detalhe'),
                          Builder(
                            builder: (contexto) => TextButton(
                              onPressed: () => Navigator.of(contexto).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const Scaffold(body: Text('outra')),
                                ),
                              ),
                              child: const Text('seguir'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final inicial = tester.getCenter(find.byIcon(Icons.arrow_back));
    // Arrasta direto, sem segurar (sem long press).
    await tester.drag(find.byIcon(Icons.arrow_back), const Offset(-160, -260));
    await tester.pumpAndSettle();
    final arrastado = tester.getCenter(find.byIcon(Icons.arrow_back));
    expect(arrastado.dx, lessThan(inicial.dx - 100));
    expect(arrastado.dy, lessThan(inicial.dy - 150));
    // Sai para outra página e retorna: posição inicial de volta.
    await tester.tap(find.text('seguir'));
    await tester.pumpAndSettle();
    final contexto = tester.element(find.text('outra'));
    Navigator.of(contexto).pop();
    await tester.pumpAndSettle();
    final retornado = tester.getCenter(find.byIcon(Icons.arrow_back));
    expect(retornado.dx, closeTo(inicial.dx, 2));
    expect(retornado.dy, closeTo(inicial.dy, 2));
  });

  test('menu e voltar usam o mesmo tamanho discreto', () {
    expect(tamanhoBotaoFlutuante, 56);
    expect(baseBotoesFlutuantes, 88);
  });
}
