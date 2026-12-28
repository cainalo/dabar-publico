import 'dart:async';
import 'dart:convert';

import 'package:dabar/santos_seguidos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Armazenamento falso em memória, com registo das gravações.
class Memoria {
  Memoria([Map<String, String>? inicial]) : dados = {...?inicial};

  final Map<String, String> dados;
  final List<(String, String)> escritas = [];

  /// Gancho opcional executado antes de cada gravação (atrasar,
  /// falhar...). Recebe o número da gravação, a começar em 1.
  Future<void> Function(int numero, String chave, String valor)? aoGravar;

  Future<String?> ler(String chave) async => dados[chave];

  Future<void> gravar(String chave, String valor) async {
    escritas.add((chave, valor));
    await aoGravar?.call(escritas.length, chave, valor);
    dados[chave] = valor;
  }

  List<dynamic> listaGravada() =>
      jsonDecode(dados[SantosSeguidos.chave]!) as List<dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var agora = DateTime.utc(2026, 12, 28, 12);
  SantosSeguidos nova(Memoria memoria) => SantosSeguidos(
    ler: memoria.ler,
    gravar: memoria.gravar,
    agora: () => agora,
  );

  setUp(() {
    agora = DateTime.utc(2026, 12, 28, 12);
    SharedPreferences.setMockInitialValues({});
  });

  group('seguir e deixar de seguir', () {
    test('segue, persiste e relê, mais recentes primeiro', () async {
      final memoria = Memoria();
      final santos = nova(memoria);
      await santos.carregar();

      expect(await santos.seguir('São Francisco de Assis'), isTrue);
      agora = agora.add(const Duration(days: 1));
      expect(await santos.seguir('Santa Clara de Assis'), isTrue);
      expect(santos.quantidade, 2);
      expect(santos.ids, ['Santa Clara de Assis', 'São Francisco de Assis']);
      expect(santos.segue('São Francisco de Assis'), isTrue);
      expect(
        santos.de('São Francisco de Assis')!.seguidoEm,
        DateTime.utc(2026, 12, 28, 12),
      );

      final relidos = nova(memoria);
      await relidos.carregar();
      expect(relidos.ids, santos.ids);
    });

    test('duplicado não duplica, não muda a data, não grava', () async {
      final memoria = Memoria();
      final santos = nova(memoria);
      await santos.seguir('São José');
      var notificacoes = 0;
      santos.addListener(() => notificacoes++);
      final escritasAntes = memoria.escritas.length;

      agora = agora.add(const Duration(days: 7));
      expect(await santos.seguir('São José'), isFalse);
      // Espaços à volta são o mesmo id.
      expect(await santos.seguir('  São José  '), isFalse);
      expect(santos.quantidade, 1);
      expect(santos.de('São José')!.seguidoEm, DateTime.utc(2026, 12, 28, 12));
      expect(notificacoes, 0);
      expect(memoria.escritas.length, escritasAntes);
    });

    test('deixar de seguir e alternar', () async {
      final memoria = Memoria();
      final santos = nova(memoria);
      await santos.seguir('São José');
      expect(await santos.deixarDeSeguir('São José'), isTrue);
      expect(await santos.deixarDeSeguir('São José'), isFalse);
      expect(santos.segue('São José'), isFalse);
      expect(memoria.listaGravada(), isEmpty);

      expect(await santos.alternar('São José'), isTrue);
      expect(santos.segue('São José'), isTrue);
      expect(await santos.alternar('São José'), isFalse);
      expect(santos.quantidade, 0);
    });

    test('id desconhecido é guardado tal e qual', () async {
      final memoria = Memoria();
      final santos = nova(memoria);
      // Sem catálogo nenhum neste módulo: qualquer id serve e fica.
      expect(await santos.seguir('santo-que-saiu-do-catalogo'), isTrue);
      final relidos = nova(memoria);
      await relidos.carregar();
      expect(relidos.ids, ['santo-que-saiu-do-catalogo']);
    });

    test('id vazio é erro nas alterações, seguro nas consultas', () async {
      final santos = nova(Memoria());
      await expectLater(santos.seguir('  '), throwsArgumentError);
      await expectLater(santos.deixarDeSeguir(''), throwsArgumentError);
      await expectLater(santos.alternar(''), throwsArgumentError);
      expect(santos.segue(''), isFalse);
      expect(santos.de(' '), isNull);
    });

    test('limpar', () async {
      final memoria = Memoria();
      final santos = nova(memoria);
      await santos.seguir('São José');
      await santos.seguir('Santa Maria');
      expect(await santos.limpar(), isTrue);
      expect(await santos.limpar(), isFalse);
      expect(santos.quantidade, 0);
      expect(memoria.listaGravada(), isEmpty);
    });
  });

  group('leitura do gravado', () {
    test('id desconhecido gravado não é filtrado', () async {
      final memoria = Memoria({
        SantosSeguidos.chave: jsonEncode([
          {
            'id': 'santo-removido-numa-atualizacao',
            'seguidoEm': '2026-12-01T10:00:00.000Z',
            'campoFuturo': true,
          },
          {'formato': 'de-uma-versao-nova'},
          42,
        ]),
      });
      final santos = nova(memoria);
      await santos.carregar();
      expect(santos.ids, ['santo-removido-numa-atualizacao']);

      // Entradas desconhecidas sobrevivem ao próximo save.
      await santos.seguir('São José');
      final gravado = memoria.listaGravada();
      expect(gravado.length, 4);
      expect(
        gravado.any((item) => item is Map && item['formato'] != null),
        isTrue,
      );
      expect(gravado.contains(42), isTrue);
      final orfao = gravado.firstWhere(
        (item) =>
            item is Map && item['id'] == 'santo-removido-numa-atualizacao',
      ) as Map;
      expect(orfao['campoFuturo'], isTrue);

      final relidos = nova(memoria);
      await relidos.carregar();
      expect(relidos.quantidade, 2);
    });

    test('duplicados gravados ficam um só, com a data mais antiga', () async {
      final memoria = Memoria({
        SantosSeguidos.chave: jsonEncode([
          {'id': 'São José', 'seguidoEm': '2026-12-10T10:00:00.000Z'},
          {'id': 'São José', 'seguidoEm': '2026-12-01T10:00:00.000Z'},
          // Formato simples antigo: só o id em texto.
          'Santa Maria',
        ]),
      });
      final santos = nova(memoria);
      await santos.carregar();
      expect(santos.quantidade, 2);
      expect(santos.de('São José')!.seguidoEm, DateTime.utc(2026, 12, 1, 10));
      expect(santos.segue('Santa Maria'), isTrue);
      // A leitura regravou limpo, sem duplicado.
      expect(memoria.listaGravada().length, 2);
    });

    test('JSON corrompido é preservado em _corrompido', () async {
      const corrompido = '[{"id":"São José",';
      final memoria = Memoria({SantosSeguidos.chave: corrompido});
      final santos = nova(memoria);
      await santos.carregar();

      expect(santos.quantidade, 0);
      expect(SantosSeguidos.chave, 'vld_santos_seguidos_v1');
      expect(
        SantosSeguidos.chaveCorrompido,
        'vld_santos_seguidos_v1_corrompido',
      );
      expect(memoria.dados[SantosSeguidos.chaveCorrompido], corrompido);
      // A chave principal fica intacta até uma alteração real.
      expect(memoria.dados[SantosSeguidos.chave], corrompido);

      await santos.seguir('Santa Clara de Assis');
      expect(memoria.listaGravada().length, 1);
      expect(memoria.dados[SantosSeguidos.chaveCorrompido], corrompido);
    });

    test('JSON válido mas com forma errada também é corrompido', () async {
      for (final bruto in ['{"id":"São José"}', '42', '"São José"']) {
        final memoria = Memoria({SantosSeguidos.chave: bruto});
        final santos = nova(memoria);
        await santos.carregar();
        expect(santos.quantidade, 0, reason: bruto);
        expect(
          memoria.dados[SantosSeguidos.chaveCorrompido],
          bruto,
          reason: bruto,
        );
      }
    });

    test('se nem a cópia do corrompido grava, a leitura falha', () async {
      final memoria = Memoria({SantosSeguidos.chave: 'não é json'});
      memoria.aoGravar = (numero, chave, valor) async {
        throw StateError('disco cheio');
      };
      final santos = nova(memoria);
      await expectLater(santos.carregar(), throwsStateError);
      expect(santos.carregado, isFalse);
      expect(memoria.dados[SantosSeguidos.chave], 'não é json');

      memoria.aoGravar = null;
      await santos.carregar();
      expect(santos.carregado, isTrue);
      expect(memoria.dados[SantosSeguidos.chaveCorrompido], 'não é json');
    });

    test('recarregar relê o que mudou por fora', () async {
      final memoria = Memoria();
      final santos = nova(memoria);
      await santos.carregar();
      expect(santos.quantidade, 0);

      memoria.dados[SantosSeguidos.chave] = jsonEncode([
        {'id': 'São Bento', 'seguidoEm': '2026-12-28T08:00:00.000Z'},
      ]);
      await santos.recarregar();
      expect(santos.ids, ['São Bento']);
    });
  });

  group('fila de saves serializada', () {
    test('saves seguidos gravam por ordem, sem se atropelar', () async {
      final memoria = Memoria();
      final santos = nova(memoria);
      await santos.carregar();

      final portao = Completer<void>();
      memoria.aoGravar = (numero, chave, valor) async {
        if (numero == 1) await portao.future;
      };

      final primeiro = santos.seguir('São José');
      final segundo = santos.seguir('Santa Maria');
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      // Em memória já estão os dois, mas a segunda gravação ainda
      // não começou: espera pela primeira.
      expect(santos.quantidade, 2);
      expect(memoria.escritas.length, 1);

      portao.complete();
      await Future.wait([primeiro, segundo]);
      expect(memoria.escritas.length, 2);
      final primeira = jsonDecode(memoria.escritas[0].$2) as List<dynamic>;
      final segunda = jsonDecode(memoria.escritas[1].$2) as List<dynamic>;
      expect(primeira.length, 1);
      expect(segunda.length, 2);
      expect(memoria.dados[SantosSeguidos.chave], memoria.escritas[1].$2);
    });

    test('save que falha não envenena a fila', () async {
      final memoria = Memoria();
      final santos = nova(memoria);
      await santos.carregar();
      memoria.aoGravar = (numero, chave, valor) async {
        if (numero == 1) throw StateError('falha simulada');
      };

      final primeiro = santos.seguir('São José');
      final segundo = santos.seguir('Santa Maria');
      await expectLater(primeiro, throwsStateError);
      await segundo;
      expect(memoria.listaGravada().length, 2);
    });
  });

  group('singleton injetável e SharedPreferences', () {
    test('instancia pode ser substituída', () async {
      final original = SantosSeguidos.instancia;
      addTearDown(() => SantosSeguidos.instancia = original);
      final injetada = nova(Memoria());
      SantosSeguidos.instancia = injetada;
      expect(identical(SantosSeguidos.instancia, injetada), isTrue);
      await SantosSeguidos.instancia.seguir('São José');
      expect(SantosSeguidos.instancia.segue('São José'), isTrue);
    });

    test('sem injeção grava na chave vld_santos_seguidos_v1', () async {
      final santos = SantosSeguidos();
      await santos.seguir('São José');
      final prefs = await SharedPreferences.getInstance();
      final bruto = prefs.getString('vld_santos_seguidos_v1');
      expect(bruto, isNotNull);
      expect((jsonDecode(bruto!) as List).length, 1);

      await prefs.setString('vld_santos_seguidos_v1', 'lixo{');
      final relidos = SantosSeguidos();
      await relidos.carregar();
      expect(relidos.quantidade, 0);
      expect(prefs.getString('vld_santos_seguidos_v1_corrompido'), 'lixo{');
    });
  });

  group('SantoSeguido', () {
    test('toJson/fromJson com extras preservados', () {
      final santo = SantoSeguido.fromJson({
        'id': 'São José',
        'seguidoEm': '2026-12-28T12:00:00.000Z',
        'notaFutura': 'x',
      });
      expect(santo.id, 'São José');
      expect(santo.toJson()['notaFutura'], 'x');
      expect(SantoSeguido.fromJson(santo.toJson()), santo);
    });

    test('fromJson inválido lança', () {
      expect(() => SantoSeguido.fromJson({'id': ' '}), throwsFormatException);
      expect(
        () => SantoSeguido.fromJson({'id': 'a', 'seguidoEm': 'ontem'}),
        throwsFormatException,
      );
    });
  });
}
