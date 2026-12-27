// Conteúdo (Cainã, 2026-12-26): fundo impasto de pincelada
// grossa expandindo a pintura, botão para o post específico
// no Instagram em cada conteúdo e fundo fixo sem piscada.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/conteudo_acervo.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/theme.dart';

void main() {
  test('todo conteúdo tem link do post específico e textura impasto', () {
    expect(acervoPerfil, isNotEmpty);
    for (final artigo in acervoPerfil) {
      expect(artigo.linkInstagram, isNotNull, reason: artigo.id);
      expect(
        artigo.linkInstagram,
        startsWith('https://www.instagram.com/'),
        reason: artigo.id,
      );
      expect(artigo.linkInstagram, contains('/p/'), reason: artigo.id);
      expect(
        artigo.texturaImpasto,
        startsWith('assets/capas/impasto-'),
        reason: artigo.id,
      );
    }
  });

  test('transição de página só fade dos elementos, scaffold transparente', () {
    final tema = shemaTheme();
    expect(tema.scaffoldBackgroundColor, Colors.transparent);
    for (final plataforma in TargetPlatform.values) {
      expect(
        tema.pageTransitionsTheme.builders[plataforma],
        isNotNull,
        reason: '$plataforma',
      );
    }
  });
  testWidgets(
    'conteúdo aberto: textura impasto rola junto com imagem e texto',
    (tester) async {
      final artigo = acervoPerfil.first;
      await tester.pumpWidget(
        MaterialApp(home: ArtigoConteudoScreen(artigo: artigo)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      Finder textura() => find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == artigo.texturaImpasto,
      );
      expect(textura(), findsWidgets);
      // Textura infinita: vários ladrilhos cobrindo o texto inteiro.
      expect(textura().evaluate().length, greaterThan(2));

      // A primeira textura é a de trás da rolagem (overscroll);
      // a que rola junto é a seguinte, dentro do conteúdo.
      final topoTexturaAntes = tester.getTopLeft(textura().at(1)).dy;
      final topoTituloAntes = tester.getTopLeft(find.text(artigo.titulo)).dy;

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -420),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Fundo NÃO é fixo: sobe junto, no mesmo tanto que o texto.
      final deslocamentoTextura =
          topoTexturaAntes - tester.getTopLeft(textura().at(1)).dy;
      final deslocamentoTitulo =
          topoTituloAntes - tester.getTopLeft(find.text(artigo.titulo)).dy;
      expect(deslocamentoTextura, greaterThan(300));
      expect(deslocamentoTextura, closeTo(deslocamentoTitulo, 1));
    },
  );
}
