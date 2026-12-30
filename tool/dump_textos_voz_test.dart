/// Extrai os textos falados exatos para gerar as gravações
/// Serena/Forte (`tool/gerar_voz_leituras.py`).
///
/// Rodar: `flutter test tool/dump_textos_voz_test.dart`
/// Saída: `.tmp-voz/textos.json` com itens
/// `{chave, idioma: pt|es, texto}` já normalizados para fala
/// (mesma normalização da fila de leitura).
///
/// Cobertura: páginas internas inteiras (PT e ES) e a janela
/// rolante da Liturgia abaixo — leitura por referência
/// reutilizável (chave sem data) + intro de cada dia. Para
/// rolar a janela, mudar [inicioLiturgia]/[diasLiturgia],
/// rodar de novo e gerar; gravações antigas de referência
/// continuam no catálogo e voltam a servir no ciclo.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/conteudo_carrosseis.dart';
import 'package:dabar/liturgia.dart';
import 'package:dabar/voz_gravada_leitura.dart';

/// Janela da Liturgia gravada neste pacote.
final inicioLiturgia = DateTime(2026, 12, 29);
const diasLiturgia = 14;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dump textos de voz', () async {
    final itens = <Map<String, String>>[];
    final vistos = <String>{};
    void adicionar(String chave, String idioma, String texto) {
      if (!vistos.add('$idioma:$chave')) return;
      itens.add({'chave': chave, 'idioma': idioma, 'texto': texto});
    }

    // Páginas internas: título, citação — referência e o
    // aprofundamento inteiro, nos dois idiomas (mesmo texto
    // que o botão Ouvir/Escuchar monta na tela).
    for (final p in publicacoesInstagram) {
      adicionar(
        'conteudo:${p.id}',
        'pt',
        normalizarParaFala(
          [
            p.titulo,
            '${p.citacao} — ${p.referencia}',
            ...p.aprofundamento,
          ].join('\n\n'),
        ),
      );
      adicionar(
        'conteudo:${p.id}',
        'es',
        normalizarParaFala(
          [
            p.tituloEs,
            '${p.citacaoEs} — ${p.referenciaEs}',
            ...p.aprofundamentoEs,
          ].join('\n\n'),
          idioma: IdiomaLeitura.espanol,
        ),
      );
    }

    // Liturgia da janela: intro do dia + cada leitura por
    // referência reutilizável (rótulo, título, referência e
    // versículos da Bíblia embutida, como na tela).
    final biblia = await Biblia.carregar();
    for (var i = 0; i < diasLiturgia; i++) {
      final data = inicioLiturgia.add(Duration(days: i));
      final liturgia = liturgiaDoDia(data);
      adicionar(
        chaveGravacaoDiaLiturgia(data),
        'pt',
        normalizarParaFala('${liturgia.titulo}.'),
      );
      for (final leitura in liturgia.leituras) {
        final versiculos = biblia.resolver(leitura.referencia);
        if (versiculos.isEmpty) continue;
        adicionar(
          chaveGravacaoLiturgia(
            rotulo: leitura.rotulo,
            titulo: leitura.titulo,
            referencia: leitura.referencia,
          ),
          'pt',
          normalizarParaFala(
            [
              '${leitura.rotulo}.',
              if (leitura.titulo.isNotEmpty) '${leitura.titulo}.',
              '${leitura.referencia}.',
              versiculos.map((v) => v.texto.trim()).join(' '),
            ].join('\n'),
          ),
        );
      }
    }

    final pasta = Directory('.tmp-voz')..createSync(recursive: true);
    File('${pasta.path}/textos.json').writeAsStringSync(jsonEncode(itens));
    final chars = itens.fold<int>(0, (a, e) => a + e['texto']!.length);
    // ignore: avoid_print
    print('itens=${itens.length} chars=$chars');
  });
}
