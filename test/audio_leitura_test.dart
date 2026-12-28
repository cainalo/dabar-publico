import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:dabar/audio_leitura.dart';

/// Voz falsa com o contrato do módulo: falar só completa no fim
/// natural (ou quando o teste manda), pausar congela, parar não
/// completa sozinho — quem completa depois é ignorado.
class VozFalsa implements VozAudioLeitura {
  final falas = <String>[];
  final idiomas = <IdiomaLeitura>[];
  var pausas = 0;
  var retomadas = 0;
  var paradas = 0;

  /// true: cada trecho termina sozinho. false: o teste completa
  /// com [terminarTrecho].
  var automatica = true;

  /// Índice da fala (0-based) que deve falhar, se houver.
  int? falharNaFala;

  Completer<void>? _pendente;

  @override
  Future<void> falar(String texto, {required IdiomaLeitura idioma}) {
    final indice = falas.length;
    falas.add(texto);
    idiomas.add(idioma);
    if (falharNaFala == indice) {
      return Future.error(StateError('voz falhou'));
    }
    if (automatica) return Future.value();
    _pendente = Completer<void>();
    return _pendente!.future;
  }

  void terminarTrecho() {
    final pendente = _pendente;
    _pendente = null;
    pendente?.complete();
  }

  @override
  Future<void> pausar() async => pausas++;

  @override
  Future<void> retomar() async {
    retomadas++;
    terminarTrecho();
  }

  @override
  Future<void> parar() async => paradas++;
}

Future<void> _respirar() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  group('normalização de referências bíblicas (PT)', () {
    test(
      'exemplos do Lecionário: Eclo com sufixo e Sl com numeração dupla',
      () {
        expect(
          normalizarParaFala('Leitura de Eclo 3,3-7.14-17a.'),
          'Leitura de Eclesiástico, capítulo 3, versículos 3 a 7 e 14 a 17a.',
        );
        expect(normalizarParaFala('Sl 127(128),3'), 'Salmo 127, versículo 3');
        expect(
          normalizarParaFala('Sl 127(128),1-2.3.4-5'),
          'Salmo 127, versículos 1 a 2, 3 e 4 a 5',
        );
      },
    );

    test('cf. vira confira, dentro e fora de parênteses', () {
      expect(
        normalizarParaFala('Maria partiu (cf. Lc 1,39-45).'),
        'Maria partiu (confira Lucas, capítulo 1, versículos 39 a 45).',
      );
      expect(
        normalizarParaFala('cf. Jo 1,1'),
        'confira João, capítulo 1, versículo 1',
      );
    });

    test('sufixos de parte de versículo ficam colados', () {
      expect(
        normalizarParaFala('Is 25,6-10a'),
        'Isaías, capítulo 25, versículos 6 a 10a',
      );
      expect(
        normalizarParaFala('Sl 22(23),1-3a.3b-4.5.6'),
        'Salmo 22, versículos 1 a 3a, 3b a 4, 5 e 6',
      );
      expect(
        normalizarParaFala('Lc 1,39ss'),
        'Lucas, capítulo 1, versículos 39 e seguintes',
      );
    });

    test('continuação com ponto e vírgula troca de capítulo', () {
      expect(
        normalizarParaFala('At 6,8-10;7,54-59'),
        'Atos dos Apóstolos, capítulo 6, versículos 8 a 10; '
        'capítulo 7, versículos 54 a 59',
      );
    });

    test('alternativa com ou, com e sem livro repetido', () {
      expect(
        normalizarParaFala('Cl 3,12-21 ou 3,12-17'),
        'Colossenses, capítulo 3, versículos 12 a 21 ou '
        'capítulo 3, versículos 12 a 17',
      );
      expect(
        normalizarParaFala('Mc 16,7 ou Lc 24,6'),
        'Marcos, capítulo 16, versículo 7 ou Lucas, capítulo 24, versículo 6',
      );
      expect(
        normalizarParaFala('Eclo 3,2-6.12-14 ou 1Sm 1,20-22.24-28'),
        'Eclesiástico, capítulo 3, versículos 2 a 6 e 12 a 14 ou '
        'Primeiro livro de Samuel, capítulo 1, versículos 20 a 22 e 24 a 28',
      );
      // "ou" de prosa não é engolido pela citação.
      expect(
        normalizarParaFala('Lc 1,39 ou então partiu.'),
        'Lucas, capítulo 1, versículo 39 ou então partiu.',
      );
    });

    test('intervalo atravessando capítulo', () {
      expect(
        normalizarParaFala('Mt 26,14-27,66'),
        'Mateus, capítulo 26, versículos 14 ao capítulo 27, versículo 66',
      );
    });

    test('livro numerado, capítulo único e acréscimo grego', () {
      expect(
        normalizarParaFala('1Cor 13,4-7'),
        'Primeira carta aos Coríntios, capítulo 13, versículos 4 a 7',
      );
      expect(
        normalizarParaFala('1 Cor 13,4'),
        'Primeira carta aos Coríntios, capítulo 13, versículo 4',
      );
      expect(
        normalizarParaFala('Fm 9-10.12-17'),
        'Filêmon, versículos 9 a 10 e 12 a 17',
      );
      expect(
        normalizarParaFala('Est C,12.14-16'),
        'Ester, capítulo C, versículos 12 e 14 a 16',
      );
    });

    test('capítulo sem versículo e nome por extenso', () {
      expect(normalizarParaFala('Jo 1'), 'João, capítulo 1');
      expect(
        normalizarParaFala('Lucas 1,39-45'),
        'Lucas, capítulo 1, versículos 39 a 45',
      );
    });

    test('referências em espanhol', () {
      expect(
        normalizarParaFala(
          'Sal 127(128),3 y Jn 1,1 (cf. Eclo 3,3-7)',
          idioma: IdiomaLeitura.espanol,
        ),
        'Salmo 127, versículo 3 y Juan, capítulo 1, versículo 1 '
        '(véase Eclesiástico, capítulo 3, versículos 3 a 7)',
      );
    });
  });

  group('numerais romanos PT/ES', () {
    test('papas: ordinal até X, cardinal de XI em diante', () {
      expect(
        normalizarParaFala('Leão XIV convidou.'),
        'Leão quatorze convidou.',
      );
      expect(
        normalizarParaFala('João Paulo II e Bento XVI.'),
        'João Paulo segundo e Bento dezesseis.',
      );
      expect(normalizarParaFala('Pio XII.'), 'Pio doze.');
      expect(normalizarParaFala('Isabel II.'), 'Isabel segunda.');
      expect(
        normalizarParaFala('Concílio Vaticano II.'),
        'Concílio Vaticano segundo.',
      );
    });

    test('espanhol', () {
      expect(
        normalizarParaFala('León XIV invitó.', idioma: IdiomaLeitura.espanol),
        'León catorce invitó.',
      );
      expect(
        normalizarParaFala(
          'Juan Pablo II y Benedicto XVI.',
          idioma: IdiomaLeitura.espanol,
        ),
        'Juan Pablo segundo y Benedicto dieciséis.',
      );
    });

    test('século/siglo sempre cardinal', () {
      expect(normalizarParaFala('no século XXI.'), 'no século vinte e um.');
      expect(
        normalizarParaFala('en el siglo XXI.', idioma: IdiomaLeitura.espanol),
        'en el siglo veintiuno.',
      );
    });

    test('romano solto ou sigla não vira palavra', () {
      expect(
        normalizarParaFala('Verbum Logos Dabar VLD.'),
        'Verbum Logos Dabar VLD.',
      );
    });
  });

  group('hashtags, URLs e marcas', () {
    test('legenda de Instagram fica só o texto falável', () {
      final falado = normalizarParaFala(
        '“Os nossos lares são um lugar privilegiado.”\n\n'
        'Foto: Praça de São Pedro, Vatican Media. '
        'Fonte: Angelus de Leão XIV, Santa Sé (vatican.va).\n\n'
        '#PapaLeãoXIV #Angelus #SagradaFamília @dabar.catolico '
        'https://www.instagram.com/p/exemplo/ www.exemplo.com.br',
      );
      expect(falado, contains('Os nossos lares são um lugar privilegiado.'));
      expect(falado, contains('Angelus de Leão quatorze'));
      expect(falado, isNot(contains('#')));
      expect(falado, isNot(contains('@')));
      expect(falado, isNot(contains('http')));
      expect(falado, isNot(contains('vatican')));
      expect(falado, isNot(contains('()')));
    });

    test('markdown vira texto visível', () {
      expect(
        normalizarParaFala('**Palavra** do [dia](https://exemplo.com)'),
        'Palavra do dia',
      );
    });

    test('abreviaturas de tratamento expandem', () {
      expect(
        normalizarParaFala('O Sr. Almeida e o Pe. João, com a Dra. Maria.'),
        'O senhor Almeida e o padre João, com a doutora Maria.',
      );
    });
  });

  group('frases sem quebrar abreviaturas', () {
    test('Sr., Pe., cf., inicial e decimal não fecham frase', () {
      final frases = frasesParaLeitura(
        'O Sr. Almeida e o Pe. João chegaram cedo, cf. a lista. '
        'J. R. R. Tolkien escreveu 3.14 versões do conto. '
        'Depois todos saíram.',
      );
      expect(frases, hasLength(3));
      expect(frases.first, contains('Sr. Almeida'));
      expect(frases[1], contains('J. R. R. Tolkien'));
      expect(frases[1], contains('3.14'));
    });

    test('referência crua e parágrafo', () {
      final frases = frasesParaLeitura(
        'A leitura é Eclo 3,3-7.14-17a.\n\nO salmo responde.',
      );
      expect(frases, ['A leitura é Eclo 3,3-7.14-17a.', 'O salmo responde.']);
    });

    test('etc. fecha frase só com maiúscula depois', () {
      expect(
        frasesParaLeitura('Comprou pão, leite, etc. Depois saiu.'),
        hasLength(2),
      );
      expect(
        frasesParaLeitura('Comprou pão, leite, etc. e voltou.'),
        hasLength(1),
      );
    });
  });

  group('trechos de 80 a 180 caracteres', () {
    test('junta frases inteiras na faixa, sem perder palavra', () {
      final frase =
          'A Palavra de Deus ilumina a casa e reúne a família em oração.';
      final texto = List.filled(12, frase).join(' ');
      final trechos = dividirEmTrechos(texto);
      expect(trechos.length, greaterThan(1));
      for (final trecho in trechos) {
        expect(trecho.length, lessThanOrEqualTo(180), reason: trecho);
      }
      for (final trecho in trechos.sublist(0, trechos.length - 1)) {
        expect(trecho.length, greaterThanOrEqualTo(80), reason: trecho);
      }
      expect(trechos.join(' '), texto);
    });

    test('frase longa parte em pedaços equilibrados', () {
      final longa =
          'Quando a família se reúne em volta da mesa para escutar a '
          'Palavra, cada um traz a sua história, as suas feridas e as '
          'suas esperanças, e o Senhor passa no meio deles curando, '
          'perdoando e ensinando o caminho da vida nova que ninguém '
          'consegue inventar sozinho nem comprar com as próprias forças.';
      expect(longa.length, greaterThan(180));
      final trechos = dividirEmTrechos(longa);
      expect(trechos.length, greaterThanOrEqualTo(2));
      for (final trecho in trechos) {
        expect(trecho.length, lessThanOrEqualTo(180), reason: trecho);
        expect(trecho.length, greaterThanOrEqualTo(80), reason: trecho);
      }
      expect(trechos.join(' '), longa);
    });

    test('texto curto é um trecho só; vazio, nenhum', () {
      expect(dividirEmTrechos('Amém.'), ['Amém.']);
      expect(dividirEmTrechos('   '), isEmpty);
      expect(trechosParaLeitura('#sóhashtag https://exemplo.com'), isEmpty);
    });

    test('trechosParaLeitura normaliza antes de dividir', () {
      final trechos = trechosParaLeitura(
        'Leão XIV citou Eclo 3,3-7.14-17a e o Sl 127(128),3. #Angelus',
      );
      expect(trechos, hasLength(1));
      expect(trechos.single, contains('Leão quatorze'));
      expect(trechos.single, contains('Eclesiástico, capítulo 3'));
      expect(trechos.single, contains('Salmo 127, versículo 3'));
      expect(trechos.single, isNot(contains('#')));
    });
  });

  group('controlador da fila', () {
    test('lê trecho a trecho e conclui, com dono', () async {
      final voz = VozFalsa();
      final controlador = ControladorAudioLeitura(voz: voz);
      final estados = <EstadoAudioLeitura>[];
      final assinatura = controlador.mudancas.listen(
        (s) => estados.add(s.estado),
      );
      final frase =
          'A Palavra de Deus ilumina a casa e reúne a família em oração.';
      await controlador.ler(
        List.filled(6, frase).join(' '),
        dono: 'conteudo-1',
      );
      expect(voz.falas.length, greaterThan(1));
      expect(controlador.situacao.estado, EstadoAudioLeitura.concluido);
      expect(controlador.situacao.dono, 'conteudo-1');
      expect(controlador.ehDono('conteudo-1'), isTrue);
      expect(
        controlador.situacao.indiceAtual,
        controlador.situacao.totalTrechos,
      );
      // Eventos do fluxo chegam depois do futuro de ler().
      await _respirar();
      expect(estados.first, EstadoAudioLeitura.falando);
      expect(estados.last, EstadoAudioLeitura.concluido);
      await assinatura.cancel();
      await controlador.dispose();
    });

    test('pausar e retomar só pelo dono', () async {
      final voz = VozFalsa()..automatica = false;
      final controlador = ControladorAudioLeitura(voz: voz);
      final leitura = controlador.ler(
        'Primeira frase da leitura de hoje. Segunda frase também.',
        dono: 'liturgia',
      );
      await _respirar();
      expect(controlador.situacao.estado, EstadoAudioLeitura.falando);

      // Outra tela não pausa a leitura alheia.
      expect(await controlador.pausar(dono: 'outra-tela'), isFalse);
      expect(controlador.situacao.estado, EstadoAudioLeitura.falando);
      expect(voz.pausas, 0);

      expect(await controlador.pausar(dono: 'liturgia'), isTrue);
      expect(controlador.situacao.estado, EstadoAudioLeitura.pausado);
      expect(voz.pausas, 1);

      expect(await controlador.retomar(dono: 'outra-tela'), isFalse);
      expect(await controlador.retomar(dono: 'liturgia'), isTrue);
      expect(voz.retomadas, 1);

      await leitura;
      expect(controlador.situacao.estado, EstadoAudioLeitura.concluido);
      await controlador.dispose();
    });

    test('parar pelo dono limpa a fila e ignora o fim tardio da voz', () async {
      final voz = VozFalsa()..automatica = false;
      final controlador = ControladorAudioLeitura(voz: voz);
      final leitura = controlador.ler(
        'Uma leitura longa o bastante para ter fila. E continua aqui.',
        dono: 'oracao',
      );
      await _respirar();
      expect(await controlador.parar(dono: 'outra-tela'), isFalse);
      expect(controlador.situacao.estado, EstadoAudioLeitura.falando);

      expect(await controlador.parar(dono: 'oracao'), isTrue);
      expect(controlador.situacao.estado, EstadoAudioLeitura.parado);
      expect(controlador.situacao.dono, isNull);
      expect(voz.paradas, 1);

      // A voz termina o trecho depois do parar: nada renasce.
      voz.terminarTrecho();
      await leitura;
      await _respirar();
      expect(controlador.situacao.estado, EstadoAudioLeitura.parado);
      await controlador.dispose();
    });

    test('leitura nova toma o lugar da anterior e troca o dono', () async {
      final voz = VozFalsa()..automatica = false;
      final controlador = ControladorAudioLeitura(voz: voz);
      final primeira = controlador.ler('Leitura antiga.', dono: 'a');
      await _respirar();
      voz.automatica = true;
      await controlador.ler('Leitura nova.', dono: 'b');
      expect(voz.paradas, 1);
      expect(controlador.situacao.dono, 'b');
      expect(controlador.situacao.estado, EstadoAudioLeitura.concluido);
      voz.terminarTrecho();
      await primeira;
      await controlador.dispose();
    });

    test('falha da voz vira estado erro, sem lançar', () async {
      final voz = VozFalsa()..falharNaFala = 0;
      final controlador = ControladorAudioLeitura(voz: voz);
      await controlador.ler('Texto que a voz não consegue ler.', dono: 'x');
      expect(controlador.situacao.estado, EstadoAudioLeitura.erro);
      expect(controlador.situacao.erro, isA<StateError>());
      expect(controlador.situacao.dono, 'x');
      // Parar depois do erro limpa tudo.
      expect(await controlador.parar(dono: 'x'), isTrue);
      expect(controlador.situacao.estado, EstadoAudioLeitura.parado);
      expect(controlador.situacao.erro, isNull);
      await controlador.dispose();
    });

    test('texto só de hashtag/URL não fala e fica parado', () async {
      final voz = VozFalsa();
      final controlador = ControladorAudioLeitura(voz: voz);
      await controlador.ler('#Angelus https://exemplo.com', dono: 'x');
      expect(voz.falas, isEmpty);
      expect(controlador.situacao.estado, EstadoAudioLeitura.parado);
      expect(controlador.situacao.dono, isNull);
      await controlador.dispose();
    });

    test('idioma chega à voz', () async {
      final voz = VozFalsa();
      final controlador = ControladorAudioLeitura(voz: voz);
      await controlador.ler(
        'León XIV invitó a rezar.',
        dono: 'contenido',
        idioma: IdiomaLeitura.espanol,
      );
      expect(voz.idiomas, [IdiomaLeitura.espanol]);
      expect(voz.falas.single, contains('León catorce'));
      await controlador.dispose();
    });
  });
}
