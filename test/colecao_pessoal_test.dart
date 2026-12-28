import 'dart:async';
import 'dart:convert';

import 'package:dabar/colecao_pessoal.dart';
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
      jsonDecode(dados[ColecaoPessoal.chave]!) as List<dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var agora = DateTime.utc(2026, 12, 28, 12);
  ColecaoPessoal nova(Memoria memoria) => ColecaoPessoal(
    ler: memoria.ler,
    gravar: memoria.gravar,
    agora: () => agora,
  );

  setUp(() {
    agora = DateTime.utc(2026, 12, 28, 12);
    SharedPreferences.setMockInitialValues({});
  });

  group('favorito, lido e datas', () {
    test('os quatro tipos persistem e relêem', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      await colecao.carregar();

      for (final tipo in TipoColecao.values) {
        expect(await colecao.definirFavorito(tipo, 'item-1', true), isTrue);
        expect(await colecao.definirLido(tipo, 'item-1', true), isTrue);
      }
      expect(colecao.quantidade, 4);
      expect(colecao.favoritos.length, 4);
      expect(colecao.lidos.length, 4);
      for (final tipo in TipoColecao.values) {
        expect(colecao.doTipo(tipo).single.id, 'item-1');
        expect(colecao.ehFavorito(tipo, 'item-1'), isTrue);
        expect(colecao.foiLido(tipo, 'item-1'), isTrue);
      }

      final relida = nova(memoria);
      await relida.carregar();
      expect(relida.quantidade, 4);
      final codigos = {
        for (final item in memoria.listaGravada())
          (item as Map)['tipo'] as String,
      };
      expect(codigos, {'conteudo', 'versiculo', 'oracao', 'santo'});
    });

    test('datas de favorito, lido e atualização', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      await colecao.definirFavorito(TipoColecao.conteudo, 'post-a', true);
      var registro = colecao.registro(TipoColecao.conteudo, 'post-a')!;
      expect(registro.favoritoEm, agora);
      expect(registro.lidoEm, isNull);
      expect(registro.atualizadoEm, agora);

      agora = agora.add(const Duration(hours: 2));
      await colecao.definirLido(TipoColecao.conteudo, 'post-a', true);
      registro = colecao.registro(TipoColecao.conteudo, 'post-a')!;
      expect(registro.favoritoEm, DateTime.utc(2026, 12, 28, 12));
      expect(registro.lidoEm, agora);
      expect(registro.atualizadoEm, agora);

      // Desfavoritar limpa a data do favorito, mas o lido fica.
      agora = agora.add(const Duration(hours: 1));
      expect(
        await colecao.definirFavorito(TipoColecao.conteudo, 'post-a', false),
        isFalse,
      );
      registro = colecao.registro(TipoColecao.conteudo, 'post-a')!;
      expect(registro.favorito, isFalse);
      expect(registro.favoritoEm, isNull);
      expect(registro.lido, isTrue);
      expect(registro.atualizadoEm, agora);
    });

    test('registro vazio apaga', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      await colecao.alternarFavorito(TipoColecao.oracao, 'pai-nosso');
      expect(colecao.quantidade, 1);
      expect(
        await colecao.alternarFavorito(TipoColecao.oracao, 'pai-nosso'),
        isFalse,
      );
      expect(colecao.quantidade, 0);
      expect(memoria.listaGravada(), isEmpty);

      final relida = nova(memoria);
      await relida.carregar();
      expect(relida.quantidade, 0);
    });

    test('desmarcar o que não existe não cria registro', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      expect(
        await colecao.definirFavorito(TipoColecao.santo, 'ninguém', false),
        isFalse,
      );
      expect(
        await colecao.definirLido(TipoColecao.santo, 'ninguém', false),
        isFalse,
      );
      expect(colecao.quantidade, 0);
      expect(memoria.escritas, isEmpty);
    });

    test('sem mudança não notifica nem grava', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      await colecao.definirFavorito(TipoColecao.versiculo, 'LUK|1|5', true);
      var notificacoes = 0;
      colecao.addListener(() => notificacoes++);
      final escritasAntes = memoria.escritas.length;

      agora = agora.add(const Duration(days: 1));
      await colecao.definirFavorito(TipoColecao.versiculo, 'LUK|1|5', true);
      expect(notificacoes, 0);
      expect(memoria.escritas.length, escritasAntes);
      expect(
        colecao.registro(TipoColecao.versiculo, 'LUK|1|5')!.favoritoEm,
        DateTime.utc(2026, 12, 28, 12),
      );
    });

    test('alternar duas vezes seguidas volta ao início', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      final resultados = await Future.wait([
        colecao.alternarLido(TipoColecao.conteudo, 'post-a'),
        colecao.alternarLido(TipoColecao.conteudo, 'post-a'),
      ]);
      expect(resultados, [true, false]);
      expect(colecao.quantidade, 0);
      expect(memoria.listaGravada(), isEmpty);
    });

    test('id vazio é erro nas alterações, seguro nas consultas', () async {
      final colecao = nova(Memoria());
      await expectLater(
        colecao.definirFavorito(TipoColecao.conteudo, '  ', true),
        throwsArgumentError,
      );
      await expectLater(
        colecao.remover(TipoColecao.conteudo, ''),
        throwsArgumentError,
      );
      expect(colecao.ehFavorito(TipoColecao.conteudo, ''), isFalse);
      expect(colecao.registro(TipoColecao.conteudo, ' '), isNull);
    });

    test('remover e limpar', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      await colecao.definirFavorito(TipoColecao.santo, 'São José', true);
      await colecao.definirLido(TipoColecao.conteudo, 'post-a', true);
      expect(await colecao.remover(TipoColecao.santo, 'São José'), isTrue);
      expect(await colecao.remover(TipoColecao.santo, 'São José'), isFalse);
      expect(colecao.quantidade, 1);
      expect(await colecao.limpar(), isTrue);
      expect(await colecao.limpar(), isFalse);
      expect(memoria.listaGravada(), isEmpty);
    });
  });

  group('leitura do gravado', () {
    test('órfão e tipo desconhecido são guardados', () async {
      final memoria = Memoria({
        ColecaoPessoal.chave: jsonEncode([
          {
            'tipo': 'conteudo',
            'id': 'post-apagado-do-catalogo',
            'favorito': true,
            'lido': false,
            'favoritoEm': '2026-12-01T10:00:00.000Z',
            'lidoEm': null,
            'atualizadoEm': '2026-12-01T10:00:00.000Z',
            'campoFuturo': {'x': 1},
          },
          {'tipo': 'novena', 'id': 'novena-a', 'favorito': true},
          'entrada-estranha',
        ]),
      });
      final colecao = nova(memoria);
      await colecao.carregar();

      // O órfão entra na coleção; o desconhecido não vira registro,
      // mas também não é deitado fora.
      expect(colecao.quantidade, 1);
      expect(
        colecao.ehFavorito(TipoColecao.conteudo, 'post-apagado-do-catalogo'),
        isTrue,
      );

      await colecao.definirLido(TipoColecao.oracao, 'ave-maria', true);
      final gravado = memoria.listaGravada();
      expect(gravado.length, 4);
      expect(
        gravado.any((item) => item is Map && item['tipo'] == 'novena'),
        isTrue,
      );
      expect(gravado.contains('entrada-estranha'), isTrue);
      final orfao = gravado.firstWhere(
        (item) => item is Map && item['id'] == 'post-apagado-do-catalogo',
      ) as Map;
      expect(orfao['campoFuturo'], {'x': 1});

      final relida = nova(memoria);
      await relida.carregar();
      expect(relida.quantidade, 2);
    });

    test('duplicados fundem e vazio gravado é apagado', () async {
      final memoria = Memoria({
        ColecaoPessoal.chave: jsonEncode([
          {
            'tipo': 'conteudo',
            'id': 'post-a',
            'favorito': true,
            'favoritoEm': '2026-12-01T10:00:00.000Z',
            'atualizadoEm': '2026-12-01T10:00:00.000Z',
          },
          {
            'tipo': 'conteudo',
            'id': 'post-a',
            'lido': true,
            'lidoEm': '2026-12-02T10:00:00.000Z',
            'atualizadoEm': '2026-12-02T10:00:00.000Z',
          },
          {'tipo': 'oracao', 'id': 'vazia', 'favorito': false, 'lido': false},
        ]),
      });
      final colecao = nova(memoria);
      await colecao.carregar();

      expect(colecao.quantidade, 1);
      final registro = colecao.registro(TipoColecao.conteudo, 'post-a')!;
      expect(registro.favorito, isTrue);
      expect(registro.lido, isTrue);
      expect(registro.favoritoEm, DateTime.utc(2026, 12, 1, 10));
      expect(registro.lidoEm, DateTime.utc(2026, 12, 2, 10));
      // A leitura regravou limpo: um só registro, sem o vazio.
      expect(memoria.listaGravada().length, 1);
    });

    test('JSON corrompido é preservado em _corrompido', () async {
      const corrompido = '[{"tipo":"conteudo","id":"post-a",';
      final memoria = Memoria({ColecaoPessoal.chave: corrompido});
      final colecao = nova(memoria);
      await colecao.carregar();

      expect(colecao.quantidade, 0);
      expect(memoria.dados[ColecaoPessoal.chaveCorrompido], corrompido);
      expect(ColecaoPessoal.chave, 'vld_colecao_v1');
      expect(ColecaoPessoal.chaveCorrompido, 'vld_colecao_v1_corrompido');
      // A chave principal fica intacta até uma alteração real.
      expect(memoria.dados[ColecaoPessoal.chave], corrompido);

      await colecao.definirFavorito(TipoColecao.conteudo, 'post-b', true);
      expect(memoria.listaGravada().length, 1);
      expect(memoria.dados[ColecaoPessoal.chaveCorrompido], corrompido);
    });

    test('JSON válido mas com forma errada também é corrompido', () async {
      for (final bruto in ['{"tipo":"conteudo"}', '42', '"texto"']) {
        final memoria = Memoria({ColecaoPessoal.chave: bruto});
        final colecao = nova(memoria);
        await colecao.carregar();
        expect(colecao.quantidade, 0, reason: bruto);
        expect(
          memoria.dados[ColecaoPessoal.chaveCorrompido],
          bruto,
          reason: bruto,
        );
      }
    });

    test('se nem a cópia do corrompido grava, a leitura falha', () async {
      final memoria = Memoria({ColecaoPessoal.chave: 'não é json'});
      memoria.aoGravar = (numero, chave, valor) async {
        throw StateError('disco cheio');
      };
      final colecao = nova(memoria);
      await expectLater(colecao.carregar(), throwsStateError);
      expect(colecao.carregado, isFalse);
      // O original continua lá, sem ter sido sobrescrito.
      expect(memoria.dados[ColecaoPessoal.chave], 'não é json');

      memoria.aoGravar = null;
      await colecao.carregar();
      expect(colecao.carregado, isTrue);
      expect(memoria.dados[ColecaoPessoal.chaveCorrompido], 'não é json');
    });

    test('recarregar relê o que mudou por fora', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      await colecao.carregar();
      expect(colecao.quantidade, 0);

      memoria.dados[ColecaoPessoal.chave] = jsonEncode([
        {
          'tipo': 'oracao',
          'id': 'salve-rainha',
          'lido': true,
          'lidoEm': '2026-12-28T08:00:00.000Z',
          'atualizadoEm': '2026-12-28T08:00:00.000Z',
        },
      ]);
      await colecao.recarregar();
      expect(colecao.foiLido(TipoColecao.oracao, 'salve-rainha'), isTrue);
    });
  });

  group('fila de saves serializada', () {
    test('saves seguidos gravam por ordem, sem se atropelar', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      await colecao.carregar();

      final portao = Completer<void>();
      memoria.aoGravar = (numero, chave, valor) async {
        if (numero == 1) await portao.future;
      };

      final primeiro = colecao.definirFavorito(
        TipoColecao.conteudo,
        'post-a',
        true,
      );
      final segundo = colecao.definirLido(TipoColecao.conteudo, 'post-a', true);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      // Em memória já está tudo aplicado, mas a segunda gravação
      // ainda não começou: espera pela primeira.
      final registro = colecao.registro(TipoColecao.conteudo, 'post-a')!;
      expect(registro.favorito, isTrue);
      expect(registro.lido, isTrue);
      expect(memoria.escritas.length, 1);

      portao.complete();
      await Future.wait([primeiro, segundo]);
      expect(memoria.escritas.length, 2);
      final primeiraGravacao =
          jsonDecode(memoria.escritas[0].$2) as List<dynamic>;
      final segundaGravacao =
          jsonDecode(memoria.escritas[1].$2) as List<dynamic>;
      expect((primeiraGravacao.single as Map)['lido'], isFalse);
      expect((segundaGravacao.single as Map)['lido'], isTrue);
      expect(memoria.dados[ColecaoPessoal.chave], memoria.escritas[1].$2);
    });

    test('save que falha não envenena a fila', () async {
      final memoria = Memoria();
      final colecao = nova(memoria);
      await colecao.carregar();
      memoria.aoGravar = (numero, chave, valor) async {
        if (numero == 1) throw StateError('falha simulada');
      };

      final primeiro = colecao.definirFavorito(
        TipoColecao.conteudo,
        'post-a',
        true,
      );
      final segundo = colecao.definirLido(TipoColecao.conteudo, 'post-a', true);
      await expectLater(primeiro, throwsStateError);
      await segundo;
      // O segundo retrato inclui as duas marcas.
      final gravado = memoria.listaGravada().single as Map;
      expect(gravado['favorito'], isTrue);
      expect(gravado['lido'], isTrue);
    });
  });

  group('singleton injetável e SharedPreferences', () {
    test('instancia pode ser substituída', () async {
      final original = ColecaoPessoal.instancia;
      addTearDown(() => ColecaoPessoal.instancia = original);
      final injetada = nova(Memoria());
      ColecaoPessoal.instancia = injetada;
      expect(identical(ColecaoPessoal.instancia, injetada), isTrue);
      await ColecaoPessoal.instancia.definirFavorito(
        TipoColecao.santo,
        'São José',
        true,
      );
      expect(
        ColecaoPessoal.instancia.ehFavorito(TipoColecao.santo, 'São José'),
        isTrue,
      );
    });

    test('sem injeção grava na chave vld_colecao_v1', () async {
      final colecao = ColecaoPessoal();
      await colecao.definirFavorito(TipoColecao.conteudo, 'post-a', true);
      final prefs = await SharedPreferences.getInstance();
      final bruto = prefs.getString('vld_colecao_v1');
      expect(bruto, isNotNull);
      expect((jsonDecode(bruto!) as List).length, 1);

      await prefs.setString('vld_colecao_v1', 'lixo{');
      final relida = ColecaoPessoal();
      await relida.carregar();
      expect(relida.quantidade, 0);
      expect(prefs.getString('vld_colecao_v1_corrompido'), 'lixo{');
    });
  });

  group('RegistroColecao', () {
    test('toJson/fromJson com extras preservados', () {
      final registro = RegistroColecao.fromJson({
        'tipo': 'versiculo',
        'id': 'LUK|1|5',
        'favorito': true,
        'favoritoEm': '2026-12-28T12:00:00.000Z',
        'atualizadoEm': '2026-12-28T12:00:00.000Z',
        'notaFutura': 'x',
      });
      expect(registro.tipo, TipoColecao.versiculo);
      expect(registro.chave, 'versiculo:LUK|1|5');
      expect(registro.vazio, isFalse);
      expect(registro.toJson()['notaFutura'], 'x');
      expect(RegistroColecao.fromJson(registro.toJson()), registro);
    });

    test('fromJson inválido lança', () {
      expect(
        () => RegistroColecao.fromJson({'tipo': 'novena', 'id': 'a'}),
        throwsFormatException,
      );
      expect(
        () => RegistroColecao.fromJson({'tipo': 'santo', 'id': ' '}),
        throwsFormatException,
      );
      expect(
        () => RegistroColecao.fromJson({
          'tipo': 'santo',
          'id': 'a',
          'favorito': 'sim',
        }),
        throwsFormatException,
      );
    });
  });
}
