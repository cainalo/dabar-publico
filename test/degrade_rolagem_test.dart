// Rolagem sem corte (Cainã, 2026-12-26): nada de faixa ou
// degradê cortando em cima/embaixo — o conteúdo atravessa
// inteiro por trás das barras do topo e da base.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/theme.dart';

void main() {
  testWidgets('rolagem sem faixa de degradê cortando', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DegradeRolagem(child: SizedBox.expand(key: Key('conteudo'))),
      ),
    );
    expect(find.byKey(const Key('conteudo')), findsOneWidget);
    final degrades = tester
        .widgetList<Container>(find.byType(Container))
        .where((c) => (c.decoration as BoxDecoration?)?.gradient != null);
    expect(degrades, isEmpty);
  });
}
