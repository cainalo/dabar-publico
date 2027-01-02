import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Trava de cobertura (2026-12-27): o total 1.328 escondia
/// Daniel (dan-* × código DAG), Malaquias 4 sem pintura e
/// Joel com pintura sobrando. Cada capítulo do dado precisa
/// da pintura própria alcançável pelo caminho que o app
/// monta, e nenhum arquivo pode sobrar morto no APK.
void main() {
  test('todo capítulo tem pintura própria alcançável, sem sobra', () {
    final dados = jsonDecode(
      utf8.decode(
        gzip.decode(File('assets/biblia/bpm.json.gz').readAsBytesSync()),
      ),
    ) as Map<String, dynamic>;
    final livros = dados['livros'] as List<dynamic>;
    expect(livros.length, 73);
    final esperados = <String>{};
    for (final livro in livros) {
      final codigo = (livro['codigo'] as String).toLowerCase();
      final capitulos = livro['capitulos'] as List<dynamic>;
      for (var c = 1; c <= capitulos.length; c++) {
        esperados.add('$codigo-${c.toString().padLeft(2, '0')}.webp');
      }
    }
    expect(esperados.length, 1328);
    final noDisco = Directory('assets/capitulos')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    expect(noDisco.difference(esperados), isEmpty, reason: 'pintura sobrando');
    expect(
      esperados.difference(noDisco),
      isEmpty,
      reason: 'capítulo sem pintura',
    );
    final b64 = Directory('assets/capitulos_b64')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    expect(b64, {for (final nome in esperados) '$nome.b64'});
  });

  test('todo capítulo tem fundo HQ próprio, com espelho b64', () {
    // Fundo próprio 768x2304 por capítulo (leve, 2026-12-30): mesmo
    // nome da pintura, um arquivo por capítulo, sem sobra,
    // e o espelho .b64 que o push em lotes exige.
    final pinturas = Directory('assets/capitulos')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    expect(pinturas.length, 1328);
    final fundos = Directory('assets/fundo_capitulos')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    expect(fundos, pinturas);
    final b64 = Directory('assets/fundo_capitulos_b64')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    expect(b64, {for (final nome in pinturas) '$nome.b64'});
    // Nenhum fundo é arquivo vazio/minúsculo (HQ de verdade).
    for (final nome in pinturas) {
      expect(
        File('assets/fundo_capitulos/$nome').lengthSync(),
        greaterThan(50000),
        reason: 'fundo pequeno demais: $nome',
      );
    }
  });

  test('títulos pintados sem órfão no bundle', () {
    final titulos = Directory('assets/titulos')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    // 73 livros + Bíblia + 2 testamentos + 6 categorias +
    // palavra Capítulo + 10 algarismos + títulos auxiliares.
    expect(titulos.length, greaterThanOrEqualTo(93));
    expect(titulos, isNot(contains('capitulo-1.webp')));
    expect(titulos, isNot(contains('capitulo-21.webp')));
    final b64 = Directory('assets/titulos_b64')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    expect(b64, {for (final nome in titulos) '$nome.b64'});
  });
}
