/// Busca unificada (lib/busca.dart): normalização, ranking,
/// teto por grupo, fusão dos santos, apelidos em espanhol e
/// referência bíblica — lógica pura, sem widget nenhum.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/busca.dart';
import 'package:dabar/conteudo_carrosseis.dart';
import 'package:dabar/oracoes.dart';
import 'package:dabar/santos_base.dart';
import 'package:dabar/santos_completos.dart';

PublicacaoInstagram _publicacao({
  required String id,
  required String titulo,
  String tituloEs = '',
  String secao = 'Testes',
  String secaoEs = 'Pruebas',
  List<String> tags = const [],
  String legenda = '',
  String legendaEs = '',
  List<String> aprofundamento = const [],
  List<String> aprofundamentoEs = const [],
}) => PublicacaoInstagram(
  id: id,
  data: '2026-12-27',
  titulo: titulo,
  tituloEs: tituloEs,
  secao: secao,
  secaoEs: secaoEs,
  tags: tags,
  clara: true,
  cards: const ['assets/conteudo/teste/01.webp'],
  legenda: legenda,
  legendaEs: legendaEs,
  linkInstagram: 'https://www.instagram.com/p/teste/',
  citacao: '',
  citacaoEs: '',
  referencia: '',
  referenciaEs: '',
  aprofundamento: aprofundamento,
  aprofundamentoEs: aprofundamentoEs,
  fontes: '',
  fontesEs: '',
);

Oracao _oracao(
  String id,
  String titulo,
  String portugues, {
  String tituloLatim = '',
  String latim = '',
}) => Oracao(
  id: id,
  titulo: titulo,
  tituloLatim: tituloLatim.isEmpty ? titulo : tituloLatim,
  portugues: portugues,
  latim: latim,
  simbolo: 'teste',
);

/// Bíblia de mentira com os livros que os testes usam:
/// Gênesis, Salmos (até o 23), Lucas e João (até 3,16).
Biblia _bibliaFake() => Biblia([
  const LivroBiblia(
    codigo: 'GEN',
    nome: 'Gênesis',
    abrev: 'Gn',
    capitulos: [
      ['No princípio, Deus criou o céu e a terra.', 'A terra era sem forma.'],
    ],
  ),
  LivroBiblia(
    codigo: 'PSA',
    nome: 'Salmos',
    abrev: 'Sl',
    capitulos: [
      for (var capitulo = 1; capitulo <= 23; capitulo++)
        if (capitulo == 23)
          const [
            'O Senhor é meu pastor, nada me faltará.',
            'Ele me faz repousar em pastos verdejantes.',
          ]
        else
          ['Salmo de teste $capitulo.'],
    ],
  ),
  const LivroBiblia(
    codigo: 'LUK',
    nome: 'Lucas',
    abrev: 'Lc',
    capitulos: [
      [
        'Muitos tentaram compor uma narração.',
        'Conforme nos transmitiram os que viram.',
        'Também eu resolvi escrever em ordem.',
        'Para conheceres a solidez do ensino.',
        'Nos dias de Herodes, rei da Judeia, houve um sacerdote '
            'chamado Zacarias.',
        'Sua mulher chamava-se Isabel.',
      ],
      ['Naqueles dias saiu um decreto de César Augusto.'],
    ],
  ),
  LivroBiblia(
    codigo: 'JHN',
    nome: 'João',
    abrev: 'Jo',
    capitulos: [
      const ['No princípio era o Verbo, e o Verbo estava com Deus.'],
      const ['Ao terceiro dia houve um casamento em Caná.'],
      [
        for (var versiculo = 1; versiculo <= 16; versiculo++)
          if (versiculo == 16)
            'Porque Deus amou o mundo de tal maneira que deu o '
                'seu Filho unigênito.'
          else
            'Versículo de teste $versiculo.',
      ],
    ],
  ),
]);

IndiceBusca _indiceFake({
  Biblia? biblia,
  List<PublicacaoInstagram> publicacoes = const [],
  List<Oracao> oracoes = const [],
  List<SantoInfo> santos = const [],
  Map<String, SantoCompleto> completos = const {},
}) => IndiceBusca(
  biblia: biblia,
  listaPublicacoes: publicacoes,
  listaOracoes: oracoes,
  listaSantos: santos,
  mapaSantosCompletos: completos,
);

void main() {
  group('normalizarBusca', () {
    test('acentos pré-compostos, ç e ñ', () {
      expect(normalizarBusca('São João, evangelista!'), 'sao joao evangelista');
      expect(normalizarBusca('Coração'), 'coracao');
      expect(normalizarBusca('niño'), 'nino');
      expect(
        normalizarBusca('ÁÉÍÓÚ àèìòù âêîôû ãõ äëïöü'),
        'aeiou aeiou aeiou ao aeiou',
      );
    });

    test('forma decomposta (NFD, combinantes) casa igual', () {
      // E + acento agudo combinante, c + cedilha, n + til, a + til.
      expect(normalizarBusca('E\u0301'), 'e');
      expect(normalizarBusca('corac\u0327a\u0303o'), 'coracao');
      expect(normalizarBusca('nin\u0303o'), 'nino');
      expect(normalizarBusca('Sa\u0303o Joa\u0303o'), 'sao joao');
      expect(
        normalizarBusca('São João'),
        normalizarBusca('Sa\u0303o Joa\u0303o'),
      );
    });

    test('pontuação vira espaço e espaços colapsam', () {
      expect(normalizarBusca('  «Paz!» — guerra…  '), 'paz guerra');
      expect(normalizarBusca("d'Ávila"), 'd avila');
      expect(normalizarBusca('Lucas 1,5-7'), 'lucas 1 5 7');
      expect(normalizarBusca('bem-aventurados'), 'bem aventurados');
      expect(normalizarBusca(''), '');
      expect(normalizarBusca('?!…'), '');
    });

    test('ligaduras e letras especiais abrem', () {
      expect(normalizarBusca('æther'), 'aether');
      expect(normalizarBusca('œuvre'), 'oeuvre');
      expect(normalizarBusca('straße'), 'strasse');
      expect(normalizarBusca('øya'), 'oya');
      expect(normalizarBusca('1ª 2º'), '1a 2o');
    });

    test('tokensBusca quebra a consulta normalizada', () {
      expect(tokensBusca('Pão nosso, de cada dia'), [
        'pao',
        'nosso',
        'de',
        'cada',
        'dia',
      ]);
      expect(tokensBusca('   '), isEmpty);
    });
  });

  group('índice preguiçoso', () {
    test('nasce vazio e só monta no primeiro uso', () async {
      final indice = _indiceFake(
        oracoes: [_oracao('a', 'Ave Maria', 'Ave Maria, cheia de graça.')],
      );
      expect(indice.construido, isFalse);
      expect(indice.documentosConstruidos, 0);
      await indice.aquecerAssincrono();
      expect(indice.construido, isTrue);
      // 1 oração fake + 12 etapas do estudo da Eucaristia.
      expect(indice.documentosConstruidos, 13);

      final outro = _indiceFake(
        oracoes: [_oracao('a', 'Ave Maria', 'Ave Maria, cheia de graça.')],
      );
      expect(outro.construido, isFalse);
      outro.buscar('ave maria');
      expect(outro.construido, isTrue);
    });

    test('definirBiblia descarta a montagem e remonta com ela', () {
      final indice = _indiceFake(
        oracoes: [_oracao('a', 'Ave Maria', 'Ave Maria, cheia de graça.')],
      );
      expect(indice.buscar('zacarias').grupo(GrupoBusca.biblia), isEmpty);
      indice.definirBiblia(_bibliaFake());
      expect(indice.construido, isFalse);
      final resposta = indice.buscar('zacarias');
      expect(resposta.grupo(GrupoBusca.biblia), isNotEmpty);
      expect(resposta.grupo(GrupoBusca.biblia).first.titulo, 'Lucas 1,5');
    });
  });

  group('ranking e AND', () {
    test('título > tag > corpo, e tag não aparece no documento', () {
      final indice = _indiceFake(
        publicacoes: [
          _publicacao(
            id: 'corpo',
            titulo: 'Um tema qualquer',
            legenda: 'Falamos da misericórdia de Deus.',
          ),
          _publicacao(
            id: 'tag',
            titulo: 'Outro tema',
            tags: const ['Misericórdia'],
            legenda: 'Texto sem a palavra procurada.',
          ),
          _publicacao(
            id: 'titulo',
            titulo: 'Misericórdia que abraça',
            legenda: 'Texto qualquer.',
          ),
        ],
      );
      final resultados = indice
          .buscar('misericordia')
          .grupo(GrupoBusca.conteudo);
      expect(resultados.map((r) => r.documento.id), [
        'conteudo:titulo',
        'conteudo:tag',
        'conteudo:corpo',
      ]);
      expect(resultados[0].campos, contains(CampoBusca.titulo));
      expect(resultados[1].campos, contains(CampoBusca.tag));
      expect(resultados[2].campos, contains(CampoBusca.corpo));
      expect(resultados[0].pontuacao, greaterThan(resultados[1].pontuacao));
      expect(resultados[1].pontuacao, greaterThan(resultados[2].pontuacao));
      // A tag é interna: não está no título, subtítulo, corpo
      // nem no trecho que a tela mostraria.
      final daTag = resultados[1].documento;
      expect(daTag.tags, ['Misericórdia']);
      expect(normalizarBusca(daTag.titulo), isNot(contains('misericordia')));
      expect(normalizarBusca(daTag.subtitulo), isNot(contains('misericordia')));
      expect(normalizarBusca(daTag.corpo), isNot(contains('misericordia')));
      expect(
        normalizarBusca(resultados[1].trecho),
        isNot(contains('misericordia')),
      );
    });

    test('várias palavras são AND, cada uma num campo', () {
      final indice = _indiceFake(
        publicacoes: [
          _publicacao(
            id: 'ambas',
            titulo: 'Paz verdadeira',
            legenda: 'Não se quer a guerra.',
          ),
          _publicacao(
            id: 'so-paz',
            titulo: 'Paz verdadeira',
            legenda: 'Texto sem a outra palavra.',
          ),
          _publicacao(
            id: 'so-guerra',
            titulo: 'Guerra e ruína',
            legenda: 'Texto qualquer.',
          ),
        ],
      );
      final resposta = indice.buscar('paz guerra');
      expect(resposta.tokens, ['paz', 'guerra']);
      expect(resposta.grupo(GrupoBusca.conteudo).map((r) => r.documento.id), [
        'conteudo:ambas',
      ]);
    });

    test('frase junta e título exato pesam mais', () {
      final indice = _indiceFake(
        oracoes: [
          _oracao('solta', 'Maria cheia', 'Ave, ó Maria, cheia de graça.'),
          _oracao('frase', 'Ave Maria', 'Ave Maria, cheia de graça.'),
        ],
      );
      final resultados = indice.buscar('ave maria').grupo(GrupoBusca.oracoes);
      expect(resultados.first.documento.id, 'oracao:frase');
      expect(
        resultados.first.pontuacao,
        greaterThan(resultados.last.pontuacao),
      );
    });

    test('letra solta sai da consulta; consulta vazia não busca', () {
      final indice = _indiceFake(biblia: _bibliaFake());
      final resposta = indice.buscar('o Senhor é meu pastor');
      expect(resposta.tokens, ['senhor', 'meu', 'pastor']);
      expect(resposta.grupo(GrupoBusca.biblia).first.titulo, 'Salmos 23,1');
      expect(indice.buscar('').vazia, isTrue);
      expect(indice.buscar('   ').vazia, isTrue);
      expect(indice.buscar('é').vazia, isTrue);
      expect(indice.buscar('?!').vazia, isTrue);
    });

    test('trecho vem em volta do acerto no corpo', () {
      final indice = _indiceFake(
        publicacoes: [
          _publicacao(
            id: 'longa',
            titulo: 'Tema',
            legenda: '${'palavra ' * 40}tesouro escondido ${'palavra ' * 40}',
          ),
        ],
      );
      final resultado = indice
          .buscar('tesouro')
          .grupo(GrupoBusca.conteudo)
          .single;
      expect(resultado.trecho, contains('tesouro escondido'));
      expect(resultado.trecho, startsWith('…'));
      expect(resultado.trecho.length, lessThan(220));
    });
  });

  group('teto por grupo', () {
    test('corta a exibição, guarda o total, não afeta os outros', () {
      final indice = _indiceFake(
        oracoes: [
          for (var i = 0; i < 5; i++)
            _oracao('o$i', 'Oração $i ao Senhor', 'Senhor, ouve-nos.'),
        ],
        publicacoes: [_publicacao(id: 'p', titulo: 'Senhor da história')],
      );
      final resposta = indice.buscar('senhor', tetoPorGrupo: 2);
      expect(resposta.grupo(GrupoBusca.oracoes), hasLength(2));
      expect(resposta.totaisPorGrupo[GrupoBusca.oracoes], 5);
      expect(resposta.grupo(GrupoBusca.conteudo), hasLength(1));
      expect(resposta.totaisPorGrupo[GrupoBusca.conteudo], 1);
      // "senhor" também casa em 6 etapas do estudo (teto 2).
      expect(resposta.totalEncontrado, 12);
      expect(resposta.totalExibido, 5);
      // Todos os grupos presentes, mesmo os vazios.
      expect(resposta.porGrupo.keys, containsAll(GrupoBusca.values));
      expect(resposta.grupo(GrupoBusca.santos), isEmpty);
    });

    test('grupos restringe a busca', () {
      final indice = IndiceBusca();
      final resposta = indice.buscar('angelus', grupos: {GrupoBusca.oracoes});
      expect(resposta.grupo(GrupoBusca.conteudo), isEmpty);
      expect(
        resposta.grupo(GrupoBusca.oracoes).map((r) => r.documento.id),
        contains('oracao:angelus'),
      );
    });
  });

  group('Conteúdo PT/ES', () {
    test('acha pelo espanhol do título e do aprofundamento', () {
      final indice = _indiceFake(
        publicacoes: [
          _publicacao(
            id: 'paz',
            titulo: 'A paz verdadeira',
            tituloEs: 'La paz verdadera',
            legenda: 'Legenda em português.',
            legendaEs: 'Texto en español.',
            aprofundamento: const ['Aprofundamento português.'],
            aprofundamentoEs: const ['La reconciliación empieza en casa.'],
          ),
        ],
      );
      final peloTitulo = indice.buscar('la paz verdadera');
      expect(
        peloTitulo.grupo(GrupoBusca.conteudo).single.documento.id,
        'conteudo:paz',
      );
      expect(
        peloTitulo.grupo(GrupoBusca.conteudo).single.campos,
        contains(CampoBusca.titulo),
      );
      final peloCorpo = indice.buscar('reconciliacion');
      expect(
        peloCorpo.grupo(GrupoBusca.conteudo).single.documento.id,
        'conteudo:paz',
      );
    });

    test('publicações reais: espanhol e tag encontram o Angelus', () {
      final indice = IndiceBusca();
      final espanhol = indice.buscar('cuantas veces se pide la paz');
      expect(
        espanhol.grupo(GrupoBusca.conteudo).map((r) => r.documento.id),
        contains('conteudo:2026-12-27-noticia-angelus'),
      );
      final pelaTag = indice.buscar('angelus');
      expect(pelaTag.grupo(GrupoBusca.conteudo), isNotEmpty);
      expect(
        pelaTag.grupo(GrupoBusca.oracoes).map((r) => r.documento.id),
        contains('oracao:angelus'),
      );
    });
  });

  group('Orações PT/latim e apelido espanhol', () {
    test('Padre Nuestro acha o Pai Nosso pelo apelido', () {
      final indice = IndiceBusca();
      final resposta = indice.buscar('padre nuestro');
      final primeira = resposta.grupo(GrupoBusca.oracoes).first;
      expect(primeira.documento.id, 'oracao:pai-nosso');
      expect(primeira.campos, contains(CampoBusca.apelido));
      expect(primeira.documento.titulo, 'Pai Nosso');
    });

    test('latim do título e do corpo também busca', () {
      final indice = IndiceBusca();
      expect(
        indice
            .buscar('pater noster')
            .grupo(GrupoBusca.oracoes)
            .first
            .documento
            .id,
        'oracao:pai-nosso',
      );
      expect(
        indice
            .buscar('sancta maria mater dei')
            .grupo(GrupoBusca.oracoes)
            .map((r) => r.documento.id),
        contains('oracao:ave-maria'),
      );
      expect(
        indice
            .buscar('dios te salve reina')
            .grupo(GrupoBusca.oracoes)
            .first
            .documento
            .id,
        'oracao:salve-rainha',
      );
      expect(
        indice
            .buscar('oracion a san miguel arcangel')
            .grupo(GrupoBusca.oracoes)
            .first
            .documento
            .id,
        'oracao:sao-miguel-arcanjo',
      );
    });
  });

  group('Santos: fusão base+completos e apelido espanhol', () {
    test('base e completo do mesmo nome viram um documento só', () {
      final indice = _indiceFake(
        santos: const [
          SantoInfo('São Francisco de Assis', '10-4', 'Memória', [
            'Fato da base sobre o pobrezinho.',
          ]),
          SantoInfo('Santa Clara de Assis', '8-11', 'Memória', [
            'Fato da base sobre Clara.',
          ]),
        ],
        completos: const {
          // Chave sem acento de propósito: a fusão é pelo nome
          // normalizado, não pela grafia exata da chave.
          'Sao Francisco de Assis': SantoCompleto(
            bio: 'Bio do completo.',
            historia: ['História do completo.'],
            posts: [
              SantoPost(titulo: 'Diante do sultão', texto: 'Post completo.'),
            ],
          ),
          'São Santo Só Completo': SantoCompleto(bio: 'Só no completo.'),
        },
      );
      final santos = indice.documentos
          .where((d) => d.grupo == GrupoBusca.santos)
          .toList();
      expect(santos, hasLength(3));
      final francisco = santos.singleWhere(
        (d) => d.titulo == 'São Francisco de Assis',
      );
      expect(francisco.santo, isNotNull);
      expect(francisco.santoCompleto, isNotNull);
      expect(francisco.corpo, contains('Fato da base'));
      expect(francisco.corpo, contains('Bio do completo'));
      expect(francisco.corpo, contains('Post completo'));
      final soCompleto = santos.singleWhere(
        (d) => d.titulo == 'São Santo Só Completo',
      );
      expect(soCompleto.santo, isNull);
      expect(soCompleto.santoCompleto, isNotNull);
    });

    test('nome espanhol acha o santo, um documento por santo', () {
      final indice = IndiceBusca();
      final francisco = indice.buscar('san francisco de asis');
      expect(
        francisco.grupo(GrupoBusca.santos).first.documento.titulo,
        'São Francisco de Assis',
      );
      expect(
        indice
            .buscar('san esteban')
            .grupo(GrupoBusca.santos)
            .first
            .documento
            .titulo,
        startsWith('Santo Estêvão'),
      );
      expect(
        indice
            .buscar('santa teresita del nino jesus')
            .grupo(GrupoBusca.santos)
            .first
            .documento
            .titulo,
        'Santa Teresinha do Menino Jesus',
      );
      expect(
        indice
            .buscar('san juan de la cruz')
            .grupo(GrupoBusca.santos)
            .first
            .documento
            .titulo,
        'São João da Cruz',
      );
      expect(
        indice
            .buscar('nuestra senora de las dores')
            .grupo(GrupoBusca.santos)
            .map((r) => r.documento.titulo),
        contains('Nossa Senhora das Dores'),
      );
      // Nenhum santo duplicado no índice real.
      final ids = indice.documentos
          .where((d) => d.grupo == GrupoBusca.santos)
          .map((d) => d.id)
          .toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids.length, greaterThanOrEqualTo(santosBase.length));
    });
  });

  group('Bíblia textual', () {
    test('acha versículo pelo corpo, sem acento', () {
      final indice = _indiceFake(biblia: _bibliaFake());
      final resposta = indice.buscar('sacerdote chamado zacarias');
      final primeiro = resposta.grupo(GrupoBusca.biblia).first;
      expect(primeiro.documento.titulo, 'Lucas 1,5');
      expect(primeiro.documento.versiculo?.livroCodigo, 'LUK');
      expect(primeiro.ehReferencia, isFalse);
    });

    test('nome espanhol do livro é apelido dos versículos', () {
      final indice = _indiceFake(biblia: _bibliaFake());
      final resposta = indice.buscar('juan verbo');
      final primeiro = resposta.grupo(GrupoBusca.biblia).first;
      expect(primeiro.documento.titulo, 'João 1,1');
      expect(primeiro.campos, contains(CampoBusca.apelido));
      expect(
        indice
            .buscar('genesis principio')
            .grupo(GrupoBusca.biblia)
            .first
            .documento
            .titulo,
        'Gênesis 1,1',
      );
    });
  });

  group('referência bíblica detectada', () {
    test('nome, abreviatura, faixa e dois-pontos resolvem', () {
      final indice = _indiceFake(biblia: _bibliaFake());
      for (final consulta in ['Lucas 1,5', 'Lc 1,5', 'lucas 1:5', 'Lc1,5']) {
        final resposta = indice.buscar(consulta);
        expect(resposta.referenciaDetectada, isTrue, reason: consulta);
        expect(resposta.versiculosReferencia.map((v) => v.referencia), [
          'Lucas 1,5',
        ], reason: consulta);
        final primeiro = resposta.resultados.first;
        expect(primeiro.ehReferencia, isTrue, reason: consulta);
        expect(primeiro.documento.titulo, 'Lucas 1,5', reason: consulta);
        expect(
          resposta.grupo(GrupoBusca.biblia).first.documento.titulo,
          'Lucas 1,5',
          reason: consulta,
        );
      }
      final faixa = indice.buscar('Lc 1,5-6');
      expect(faixa.versiculosReferencia.map((v) => v.referencia), [
        'Lucas 1,5',
        'Lucas 1,6',
      ]);
      final trechos = indice.buscar('Lc 1,5; 2,1');
      expect(trechos.versiculosReferencia.map((v) => v.referencia), [
        'Lucas 1,5',
        'Lucas 2,1',
      ]);
    });

    test('apelido espanhol do livro traduz antes de resolver', () {
      final indice = _indiceFake(biblia: _bibliaFake());
      final juan = indice.buscar('Juan 3,16');
      expect(juan.referenciaDetectada, isTrue);
      expect(juan.versiculosReferencia.single.referencia, 'João 3,16');
      expect(
        indice.buscar('Génesis 1,1').versiculosReferencia.single.referencia,
        'Gênesis 1,1',
      );
      final salmo = indice.buscar('Salmo 23');
      expect(salmo.referenciaDetectada, isTrue);
      expect(salmo.versiculosReferencia.map((v) => v.referencia), [
        'Salmos 23,1',
        'Salmos 23,2',
      ]);
      // Capítulo inteiro vem inteiro em versiculosReferencia,
      // mas respeita o teto na exibição do grupo.
      final comTeto = indice.buscar('Salmo 23', tetoPorGrupo: 1);
      expect(comTeto.versiculosReferencia, hasLength(2));
      expect(comTeto.grupo(GrupoBusca.biblia), hasLength(1));
      expect(comTeto.totaisPorGrupo[GrupoBusca.biblia], 2);
    });

    test('referência substitui a busca textual na Bíblia', () {
      final indice = _indiceFake(biblia: _bibliaFake());
      final resposta = indice.buscar('Lucas 1,5');
      expect(resposta.totaisPorGrupo[GrupoBusca.biblia], 1);
      expect(resposta.grupo(GrupoBusca.biblia), hasLength(1));
    });

    test('o que não é referência segue como busca textual', () {
      final indice = _indiceFake(biblia: _bibliaFake());
      for (final consulta in [
        'Lucas 99,1', // capítulo que não existe
        'paz 2026',
        'Lucas nascimento',
        '1,5',
        'zacarias 1,5', // "livro" que não existe
      ]) {
        final resposta = indice.buscar(consulta);
        expect(resposta.referenciaDetectada, isFalse, reason: consulta);
        expect(resposta.versiculosReferencia, isEmpty, reason: consulta);
      }
      // Sem Bíblia no índice, referência não é detectada.
      final semBiblia = _indiceFake();
      expect(semBiblia.buscar('Lucas 1,5').referenciaDetectada, isFalse);
      // Grupo Bíblia fora do filtro também desliga a referência.
      expect(
        indice
            .buscar('Lucas 1,5', grupos: {GrupoBusca.conteudo})
            .referenciaDetectada,
        isFalse,
      );
    });
  });

  group('índice real inteiro', () {
    test('contagens por grupo e ids únicos', () {
      final indice = IndiceBusca();
      final contagem = indice.contagemPorGrupo;
      expect(contagem[GrupoBusca.conteudo], publicacoesInstagram.length);
      expect(contagem[GrupoBusca.oracoes], oracoesConhecidas.length);
      expect(
        contagem[GrupoBusca.santos],
        greaterThanOrEqualTo(santosBase.length),
      );
      expect(contagem[GrupoBusca.biblia], 0);
      final ids = indice.documentos.map((d) => d.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('Bíblia real: corpo, referência PT e ES', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final biblia = await Biblia.carregar();
      final indice = IndiceBusca(biblia: biblia);
      expect(indice.contagemPorGrupo[GrupoBusca.biblia], greaterThan(30000));
      final ids = indice.documentos.map((d) => d.id).toList();
      expect(ids.toSet(), hasLength(ids.length));

      final lampada = indice.buscar('lampada para os meus pes');
      expect(
        lampada.grupo(GrupoBusca.biblia).map((r) => r.documento.titulo),
        contains(startsWith('Salmos 119')),
      );

      final referencia = indice.buscar('João 3,16');
      expect(referencia.referenciaDetectada, isTrue);
      expect(
        referencia.versiculosReferencia.single.texto,
        contains('amou o mundo'),
      );
      expect(
        indice.buscar('Juan 3,16').versiculosReferencia.single.referencia,
        'João 3,16',
      );
      expect(indice.buscar('1 Reyes 2,3').referenciaDetectada, isTrue);
      expect(
        indice.buscar('Hechos 2,38').versiculosReferencia.single.referencia,
        'Atos dos Apóstolos 2,38',
      );
    });
  });
}
