import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:dabar/audio_leitura.dart';
import 'package:dabar/oracoes.dart';
import 'package:dabar/voz_gravada_leitura.dart';
import 'package:dabar/voz_leitura.dart';

class _TocadorFalso implements TocadorGravacao {
  final tocados = <Uint8List>[];
  int pausas = 0;
  int retomadas = 0;
  int paradas = 0;
  Completer<void>? _fim;

  @override
  Future<void> tocar(Uint8List bytes) {
    tocados.add(bytes);
    _fim = Completer<void>();
    return _fim!.future;
  }

  void terminar() => _fim?.complete();

  @override
  Future<void> pausar() async => pausas++;

  @override
  Future<void> retomar() async => retomadas++;

  @override
  Future<void> parar() async {
    paradas++;
    _fim?.complete();
  }
}

void main() {
  group('leitura corrida só com gravação do perfil', () {
    test('catálogo vazio: sem gravação, limite declarado, sem TTS', () async {
      final tocador = _TocadorFalso();
      final voz = VozGravadaLeitura(
        perfil: () => perfilVozPorId('forte'),
        tocador: tocador,
      );
      voz.preparar('liturgia:todas:2026-12-29');
      expect(voz.temGravacao(IdiomaLeitura.portugues), isFalse);
      await expectLater(
        voz.falar('Leitura do dia.', idioma: IdiomaLeitura.portugues),
        throwsA(
          isA<SemGravacaoLeituraException>().having(
            (e) => e.perfilNome,
            'perfilNome',
            'Forte',
          ),
        ),
      );
      expect(tocador.tocados, isEmpty);
    });

    test('com gravação registrada toca uma vez por sessão, '
        'pausa e retoma de verdade', () async {
      final tocador = _TocadorFalso();
      final carregados = <String>[];
      final voz = VozGravadaLeitura(
        perfil: () => perfilVozPorId('serena'),
        catalogo: const {'serena:pt:conteudo:abc'},
        tocador: tocador,
        carregar: (caminho) async {
          carregados.add(caminho);
          return Uint8List.fromList([1, 2, 3]);
        },
      );
      voz.preparar('conteudo:abc');
      expect(voz.temGravacao(IdiomaLeitura.portugues), isTrue);
      // Espanhol sem registro não cai na gravação em português.
      expect(voz.temGravacao(IdiomaLeitura.espanol), isFalse);

      final fala = voz.falar('trecho 1', idioma: IdiomaLeitura.portugues);
      await Future<void>.delayed(Duration.zero);
      expect(carregados, ['audio/leituras_b64/serena-pt-conteudo-abc.b64']);
      expect(tocador.tocados, hasLength(1));

      await voz.pausar();
      await voz.retomar();
      expect(tocador.pausas, 1);
      expect(tocador.retomadas, 1);

      tocador.terminar();
      await fala;
      // Trechos seguintes da mesma sessão não tocam de novo.
      await voz.falar('trecho 2', idioma: IdiomaLeitura.portugues);
      expect(tocador.tocados, hasLength(1));

      // Nova sessão (tocar de novo) toca outra vez.
      voz.preparar('conteudo:abc');
      final outra = voz.falar('trecho 1', idioma: IdiomaLeitura.portugues);
      await Future<void>.delayed(Duration.zero);
      expect(tocador.tocados, hasLength(2));
      await voz.parar();
      await outra;
      expect(tocador.paradas, 1);
    });

    test('fila inteira sem gravação vira erro declarado, '
        'não leitura com voz do aparelho', () async {
      final voz = VozGravadaLeitura(
        perfil: () => perfilVozPorId('serena'),
        tocador: _TocadorFalso(),
      );
      final controlador = ControladorAudioLeitura(voz: voz);
      voz.preparar('conteudo:xyz');
      await controlador.ler(
        'Texto aprofundado da publicação, sem gravação ainda.',
        dono: 'conteudo:xyz',
      );
      expect(controlador.situacao.estado, EstadoAudioLeitura.erro);
      expect(controlador.situacao.erro, isA<SemGravacaoLeituraException>());
      await controlador.dispose();
    });

    test('chave de arquivo saneada e caminho por perfil/idioma', () {
      expect(
        chaveArquivoLeitura('liturgia:leitura:2026-12-29:0:Sl 95'),
        'liturgia-leitura-2026-12-29-0-sl-95',
      );
      expect(
        caminhoLeituraGravada(
          perfil: perfilVozPorId('forte'),
          idioma: IdiomaLeitura.espanol,
          chave: 'conteudo:abc',
          catalogo: const {'forte:es:conteudo:abc'},
        ),
        'audio/leituras_b64/forte-es-conteudo-abc.b64',
      );
      // Registro de outra voz não serve para a voz do perfil.
      expect(
        caminhoLeituraGravada(
          perfil: perfilVozPorId('forte'),
          idioma: IdiomaLeitura.portugues,
          chave: 'conteudo:abc',
          catalogo: const {'serena:pt:conteudo:abc'},
        ),
        isNull,
      );
    });

    test('sequência toca na ordem e confere tudo antes', () async {
      final tocador = _TocadorFalso();
      final voz = VozGravadaLeitura(
        perfil: () => perfilVozPorId('forte'),
        catalogo: const {'forte:pt:intro', 'forte:pt:leitura-1'},
        tocador: tocador,
        carregar: (caminho) async => Uint8List.fromList(caminho.codeUnits),
      );
      voz.prepararSequencia(['intro', 'leitura-1']);
      expect(voz.temGravacao(IdiomaLeitura.portugues), isTrue);
      final fala = voz.falar('todas', idioma: IdiomaLeitura.portugues);
      await Future<void>.delayed(Duration.zero);
      expect(tocador.tocados, hasLength(1));
      tocador.terminar();
      await Future<void>.delayed(Duration.zero);
      expect(tocador.tocados, hasLength(2));
      tocador.terminar();
      await fala;

      // Falta uma da sequência: não começa, não cala no meio.
      voz.prepararSequencia(['intro', 'sem-gravacao']);
      expect(voz.temGravacao(IdiomaLeitura.portugues), isFalse);
      await expectLater(
        voz.falar('todas', idioma: IdiomaLeitura.portugues),
        throwsA(isA<SemGravacaoLeituraException>()),
      );
      expect(tocador.tocados, hasLength(2));
    });

    test('chave da Liturgia é por referência, sem data', () {
      expect(
        chaveGravacaoLiturgia(
          rotulo: 'Evangelho',
          titulo: '',
          referencia: 'Lc 2,22-35',
        ),
        'liturgia:Evangelho:Lc 2,22-35',
      );
      expect(
        chaveArquivoLeitura('liturgia:Salmo responsorial:Sl 95(96),1-2a'),
        'liturgia-salmo-responsorial-sl-95-96-1-2a',
      );
      expect(
        chaveGravacaoDiaLiturgia(DateTime(2027, 1, 3)),
        'liturgia-dia:2027-01-03',
      );
    });

    test('catálogo gerado aponta para arquivos reais', () {
      expect(leiturasComVozGravada, isNotEmpty);
      for (final registro in leiturasComVozGravada) {
        final partes = registro.split(':');
        final perfil = partes[0];
        final idioma = partes[1] == 'es'
            ? IdiomaLeitura.espanol
            : IdiomaLeitura.portugues;
        final chave = partes.sublist(2).join(':');
        final caminho = caminhoLeituraGravada(
          perfil: perfilVozPorId(perfil),
          idioma: idioma,
          chave: chave,
        );
        expect(caminho, isNotNull, reason: registro);
        final arquivo = File('assets/$caminho');
        expect(arquivo.existsSync(), isTrue, reason: registro);
        expect(arquivo.lengthSync(), greaterThan(3000), reason: registro);
      }
      // As duas vozes, internas PT/ES e Liturgia presentes.
      for (final perfil in ['serena', 'forte']) {
        expect(
          leiturasComVozGravada.any(
            (r) => r.startsWith('$perfil:pt:conteudo:'),
          ),
          isTrue,
          reason: perfil,
        );
        expect(
          leiturasComVozGravada.any(
            (r) => r.startsWith('$perfil:es:conteudo:'),
          ),
          isTrue,
          reason: perfil,
        );
        expect(
          leiturasComVozGravada.any(
            (r) => r.startsWith('$perfil:pt:liturgia:'),
          ),
          isTrue,
          reason: perfil,
        );
      }
    });
  });

  group('orações e terço', () {
    test('espanhol não cai no arquivo em português', () {
      for (final perfil in perfisVoz) {
        expect(
          caminhoVozGravada(
            perfil: perfil,
            idioma: IdiomaOracao.espanol,
            oracaoId: 'ave-maria',
          ),
          isNull,
          reason: perfil.id,
        );
        expect(
          caminhoVozGravada(
            perfil: perfil,
            idioma: IdiomaOracao.portugues,
            oracaoId: 'ave-maria',
          ),
          'audio/oracoes_b64/${perfil.id}-ave-maria.b64',
        );
        expect(
          caminhoVozGravada(
            perfil: perfil,
            idioma: IdiomaOracao.latim,
            oracaoId: 'ave-maria',
          ),
          'audio/oracoes_b64/${perfil.id}-latim-ave-maria.b64',
        );
      }
    });
  });
}
