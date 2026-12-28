import 'package:flutter_test/flutter_test.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/palavra_dia.dart';

PalavraDia _falsa(String codigo) => PalavraDia(
  codigo,
  1,
  1,
  GrupoPalavraDia.antigoTestamento,
  'texto $codigo',
  'Referencia $codigo 1,1',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('pool curado', () {
    test('mínimo de 120, equilibrado 32 por grupo', () {
      expect(poolPalavraDia.length, greaterThanOrEqualTo(120));
      expect(poolPalavraDia.length, 128);
      final contagem = contagemPorGrupoPalavraDia();
      for (final grupo in GrupoPalavraDia.values) {
        expect(contagem[grupo], 32, reason: grupo.rotuloPt);
      }
    });

    test('sem referência repetida e espanhol preenchido e curto', () {
      final chaves = poolPalavraDia.map((p) => p.chave).toSet();
      expect(chaves.length, poolPalavraDia.length);
      for (final palavra in poolPalavraDia) {
        expect(palavra.textoEs.trim(), isNotEmpty, reason: palavra.chave);
        expect(palavra.referenciaEs.trim(), isNotEmpty, reason: palavra.chave);
        expect(
          palavra.textoEs.length,
          lessThanOrEqualTo(220),
          reason: palavra.chave,
        );
        expect(palavra.capitulo, greaterThan(0), reason: palavra.chave);
        expect(palavra.numero, greaterThan(0), reason: palavra.chave);
      }
    });

    test('grupo confere com o livro', () {
      const evangelhos = {'MAT', 'MRK', 'LUK', 'JHN'};
      const ordemNt = [
        'ACT',
        'ROM',
        '1CO',
        '2CO',
        'GAL',
        'EPH',
        'PHP',
        'COL',
        '1TH',
        '2TH',
        '1TI',
        '2TI',
        'TIT',
        'PHM',
        'HEB',
        'JAS',
        '1PE',
        '2PE',
        '1JN',
        '2JN',
        '3JN',
        'JUD',
        'REV',
      ];
      for (final palavra in poolPalavraDia) {
        switch (palavra.grupo) {
          case GrupoPalavraDia.salmos:
            expect(palavra.codigo, 'PSA', reason: palavra.chave);
          case GrupoPalavraDia.evangelho:
            expect(evangelhos, contains(palavra.codigo), reason: palavra.chave);
          case GrupoPalavraDia.novoTestamento:
            expect(ordemNt, contains(palavra.codigo), reason: palavra.chave);
          case GrupoPalavraDia.antigoTestamento:
            expect(palavra.codigo, isNot('PSA'), reason: palavra.chave);
            expect(
              evangelhos,
              isNot(contains(palavra.codigo)),
              reason: palavra.chave,
            );
            expect(
              ordemNt,
              isNot(contains(palavra.codigo)),
              reason: palavra.chave,
            );
        }
      }
    });

    test('referência ES dos Salmos: católica primeiro, hebraica '
        'entre parênteses, título contado no versículo', () {
      PalavraDia salmo(int capitulo, int numero) => poolPalavraDia.singleWhere(
        (p) =>
            p.codigo == 'PSA' && p.capitulo == capitulo && p.numero == numero,
      );
      // Pastor: salmo 22 católico = 23 hebraico, mesmo versículo.
      expect(salmo(23, 1).referenciaEs, 'Salmo 22 (23),1');
      // Coração puro: título de 2 versículos desloca 51,10 -> 50,12.
      expect(salmo(51, 10).referenciaEs, 'Salmo 50 (51),12');
      expect(salmo(51, 17).referenciaEs, 'Salmo 50 (51),19');
      // Título de 1 versículo desloca o versículo.
      expect(salmo(19, 1).referenciaEs, 'Salmo 18 (19),2');
      expect(salmo(34, 8).referenciaEs, 'Salmo 33 (34),9');
      expect(salmo(42, 1).referenciaEs, 'Salmo 41 (42),2');
      expect(salmo(46, 1).referenciaEs, 'Salmo 45 (46),2');
      // 147 hebraico se divide em 146/147: o v.3 cai no 146.
      expect(salmo(147, 3).referenciaEs, 'Salmo 146 (147),3');
      expect(salmo(119, 105).referenciaEs, 'Salmo 118 (119),105');
      // Numerações coincidentes: um número só.
      expect(salmo(1, 2).referenciaEs, 'Salmo 1,2');
      expect(salmo(150, 6).referenciaEs, 'Salmo 150,6');
    });
  });

  group('texto em português vem da Bíblia embutida', () {
    test('toda referência do pool existe na Bíblia real e é curta', () async {
      final biblia = await Biblia.carregar();
      for (final palavra in poolPalavraDia) {
        final texto = palavra.textoPt(biblia);
        expect(texto, isNotNull, reason: palavra.chave);
        expect(texto!.trim(), isNotEmpty, reason: palavra.chave);
        expect(
          texto.length,
          lessThanOrEqualTo(200),
          reason: '${palavra.chave}: $texto',
        );
        expect(
          palavra.referenciaPt(biblia),
          endsWith('${palavra.capitulo},${palavra.numero}'),
          reason: palavra.chave,
        );
        expect(palavra.textoEm(biblia, espanhol: false), texto);
        expect(palavra.textoEm(biblia, espanhol: true), palavra.textoEs);
        expect(
          palavra.referenciaEm(biblia, espanhol: true),
          palavra.referenciaEs,
        );
      }
    });

    test('textoPt lê da Bíblia passada, não de texto digitado', () {
      final bibliaFalsa = Biblia([
        LivroBiblia(
          codigo: 'GEN',
          nome: 'Gênesis',
          abrev: 'Gn',
          capitulos: [
            [
              for (var v = 1; v < 27; v++) 'versículo $v',
              'sentinela da Bíblia embutida',
            ],
          ],
        ),
      ]);
      final genesis = poolPalavraDia.first;
      expect(genesis.codigo, 'GEN');
      expect(genesis.textoPt(bibliaFalsa), 'sentinela da Bíblia embutida');
      expect(genesis.referenciaPt(bibliaFalsa), 'Gênesis 1,27');
    });
  });

  group('sorteio determinístico', () {
    test('mesma data, mesma palavra; hora não muda', () {
      final data = DateTime(2026, 12, 28);
      expect(palavraDoDia(data), palavraDoDia(DateTime(2026, 12, 28, 23, 59)));
      expect(
        palavraDoDia(data).chave,
        palavraNoIndiceDia(indiceDiaPalavraDia(data)).chave,
      );
    });

    test('época fixa e índice do dia', () {
      expect(epocaPalavraDia, DateTime.utc(2026, 1, 1));
      expect(indiceDiaPalavraDia(DateTime(2026, 1, 1)), 0);
      expect(indiceDiaPalavraDia(DateTime(2026, 1, 2)), 1);
      expect(indiceDiaPalavraDia(DateTime(2025, 12, 31)), -1);
      expect(indiceDiaPalavraDia(DateTime(2027, 1, 1)), 365);
    });

    test('ciclo inteiro sem repetir, nos dois sentidos da época', () {
      for (final inicio in [-256, -128, 0, 128, 1280]) {
        final chaves = {
          for (var i = 0; i < poolPalavraDia.length; i++)
            palavraNoIndiceDia(inicio + i).chave,
        };
        expect(
          chaves.length,
          poolPalavraDia.length,
          reason: 'ciclo a partir do dia $inicio',
        );
        expect(chaves, poolPalavraDia.map((p) => p.chave).toSet());
      }
    });

    test('virada de ciclo nunca repete o dia anterior', () {
      for (var ciclo = -5; ciclo < 20; ciclo++) {
        final anterior = ordemDoCicloPalavraDia(ciclo);
        final seguinte = ordemDoCicloPalavraDia(ciclo + 1);
        expect(
          seguinte.first.chave,
          isNot(anterior.last.chave),
          reason: 'virada $ciclo -> ${ciclo + 1}',
        );
      }
      // E nenhum par de dias seguidos repete, atravessando viradas.
      var anterior = palavraNoIndiceDia(-300).chave;
      for (var dia = -299; dia < 600; dia++) {
        final atual = palavraNoIndiceDia(dia).chave;
        expect(atual, isNot(anterior), reason: 'dia $dia');
        anterior = atual;
      }
    });

    test('ordem do ciclo é permutação e muda de ciclo para ciclo', () {
      final ordens = [
        for (var ciclo = 0; ciclo < 4; ciclo++)
          ordemDoCicloPalavraDia(ciclo).map((p) => p.chave).join(','),
      ];
      expect(ordens.toSet().length, ordens.length);
      for (final ordem in ordens) {
        expect(ordem.split(',').toSet().length, poolPalavraDia.length);
      }
      // Determinística: pedir de novo devolve a mesma ordem.
      expect(
        ordemDoCicloPalavraDia(3).map((p) => p.chave).join(','),
        ordens[3],
      );
    });

    test('pool pequeno: 3, 4 e 5 sem repetir nem na virada', () {
      for (final tamanho in [3, 4, 5]) {
        final pool = [for (var i = 0; i < tamanho; i++) _falsa('L$i')];
        var anterior = palavraNoIndiceDia(-50, pool: pool).chave;
        for (var dia = -49; dia < 200; dia++) {
          final atual = palavraNoIndiceDia(dia, pool: pool).chave;
          expect(atual, isNot(anterior), reason: 'pool $tamanho, dia $dia');
          anterior = atual;
        }
        for (var ciclo = -3; ciclo < 10; ciclo++) {
          final ordem = ordemDoCicloPalavraDia(ciclo, pool: pool);
          expect(ordem.map((p) => p.chave).toSet().length, tamanho);
          expect(
            ordemDoCicloPalavraDia(ciclo + 1, pool: pool).first.chave,
            isNot(ordem.last.chave),
          );
        }
      }
    });

    test('pool de 1 e de 2, vazio e repetido', () {
      final um = [_falsa('A')];
      expect(palavraNoIndiceDia(10, pool: um).chave, 'A|1|1');
      final dois = [_falsa('A'), _falsa('B')];
      var anterior = palavraNoIndiceDia(-10, pool: dois).chave;
      for (var dia = -9; dia < 50; dia++) {
        final atual = palavraNoIndiceDia(dia, pool: dois).chave;
        expect(atual, isNot(anterior), reason: 'dia $dia');
        anterior = atual;
      }
      expect(() => palavraNoIndiceDia(0, pool: const []), throwsArgumentError);
      expect(
        () => ordemDoCicloPalavraDia(0, pool: [_falsa('A'), _falsa('A')]),
        throwsArgumentError,
      );
    });
  });

  group('PRNG de 32 bits', () {
    test('determinístico, dentro de 32 bits, semente muda a sequência', () {
      List<int> sequencia(int semente) {
        final gerador = Gerador32PalavraDia(semente);
        return [for (var i = 0; i < 100; i++) gerador.proximo()];
      }

      final a = sequencia(42);
      expect(a, sequencia(42));
      expect(a, isNot(sequencia(43)));
      for (final valor in a) {
        expect(valor, inInclusiveRange(0, 0xFFFFFFFF));
      }
      expect(a.toSet().length, greaterThan(90));
    });

    test('abaixoDe respeita o limite e rejeita limite inválido', () {
      final gerador = Gerador32PalavraDia(7);
      for (var i = 0; i < 1000; i++) {
        expect(gerador.abaixoDe(128), inInclusiveRange(0, 127));
      }
      expect(Gerador32PalavraDia(7).abaixoDe(1), 0);
      expect(() => Gerador32PalavraDia(7).abaixoDe(0), throwsArgumentError);
      expect(() => Gerador32PalavraDia(7).abaixoDe(-3), throwsArgumentError);
    });
  });
}
