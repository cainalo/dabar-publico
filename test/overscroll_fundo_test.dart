// Cainã, 2026-12-27: overscroll das páginas iniciais com
// fundo e texto juntos, igual ao conteúdo aberto.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/theme.dart';

void main() {
  testWidgets('puxar além da borda move fundo e conteúdo juntos', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const RolagemFundoJunto(),
        builder: (context, child) =>
            FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        home: Scaffold(
          backgroundColor: Colors.transparent,
          body: ListView(
            children: const [
              SizedBox(height: 120, child: Text('topo')),
              SizedBox(height: 120, child: Text('meio')),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final antes = tester.widget<FundoImpasto>(find.byType(FundoImpasto)).desloc;
    final gesto = await tester.startGesture(const Offset(200, 300));
    await gesto.moveBy(const Offset(0, 160));
    await tester.pump();
    final durante = tester
        .widget<FundoImpasto>(find.byType(FundoImpasto))
        .desloc;
    // O fundo acompanhou o puxão além da borda (não ficou parado
    // enquanto o texto esticava sozinho).
    expect(durante, isNot(antes));
    await gesto.up();
    await tester.pumpAndSettle();
    final depois = tester
        .widget<FundoImpasto>(find.byType(FundoImpasto))
        .desloc;
    expect(depois, closeTo(antes, 1));
  });
}
