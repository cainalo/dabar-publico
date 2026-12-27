// Conteúdo (Cainã, 2026-12-26): fundo impasto de pincelada
// grossa expandindo a pintura, botão para o post específico
// no Instagram em cada conteúdo e fundo fixo sem piscada.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/conteudo_acervo.dart';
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

  test('transição de página só fade dos elementos, scaffold transparente',
      () {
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
}
