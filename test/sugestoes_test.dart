import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dabar/sugestoes.dart';

const _uuidFixo = '123e4567-e89b-42d3-a456-426614174000';
const _uuidOutro = '123e4567-e89b-42d3-a456-426614174001';

Sugestao sugestaoValida({
  TipoSugestao tipo = TipoSugestao.erro,
  String? onde = 'Bíblia, Gênesis 1',
  String mensagem = 'O título do capítulo aparece cortado na tela.',
  IdiomaSugestao idioma = IdiomaSugestao.portugues,
  String versaoApp = '1.10.0+27',
  String? idempotenciaId = _uuidFixo,
}) {
  return Sugestao.criar(
    tipo: tipo,
    onde: onde,
    mensagem: mensagem,
    idioma: idioma,
    versaoApp: versaoApp,
    idempotenciaId: idempotenciaId,
  );
}

class TransporteEnviadoFake implements TransporteSugestoes {
  @override
  Future<ResultadoEntregaSugestao> entregar(Sugestao sugestao) async {
    return const SugestaoEnviada();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('modelo e validação', () {
    test('três tipos com códigos estáveis', () {
      expect(TipoSugestao.sugestao.codigo, 'sugestao');
      expect(TipoSugestao.erro.codigo, 'erro');
      expect(TipoSugestao.conteudo.codigo, 'conteudo');
      for (final tipo in TipoSugestao.values) {
        expect(TipoSugestao.deCodigo(tipo.codigo), tipo);
      }
      expect(TipoSugestao.deCodigo('outro'), isNull);
      expect(IdiomaSugestao.deCodigo('pt'), IdiomaSugestao.portugues);
      expect(IdiomaSugestao.deCodigo('es'), IdiomaSugestao.espanol);
    });

    test('mensagem entre 10 e 2000 caracteres, aparando pontas', () {
      expect(Sugestao.problemaMensagem('123456789'), isNotNull);
      expect(Sugestao.problemaMensagem('  1234567890  '), isNull);
      expect(Sugestao.problemaMensagem('a' * 2000), isNull);
      expect(Sugestao.problemaMensagem('a' * 2001), isNotNull);
      expect(() => sugestaoValida(mensagem: 'curta'), throwsArgumentError);
      expect(() => sugestaoValida(mensagem: 'a' * 2001), throwsArgumentError);
      final aparada = sugestaoValida(mensagem: '  mensagem válida aqui  ');
      expect(aparada.mensagem, 'mensagem válida aqui');
    });

    test('contagem em caracteres: emoji conta um', () {
      final dezEmojis = '🙏' * 10;
      expect(dezEmojis.length, 20); // unidades UTF-16
      expect(Sugestao.problemaMensagem(dezEmojis), isNull);
      expect(Sugestao.problemaMensagem('🙏' * 9), isNotNull);
    });

    test('onde é opcional, vazio vira ausência e tem limite', () {
      expect(sugestaoValida(onde: null).onde, isNull);
      expect(sugestaoValida(onde: '   ').onde, isNull);
      expect(sugestaoValida(onde: '  Liturgia  ').onde, 'Liturgia');
      expect(
        () => sugestaoValida(onde: 'a' * (tamanhoMaximoOndeSugestao + 1)),
        throwsArgumentError,
      );
    });

    test('versão obrigatória e UUID válido', () {
      expect(() => sugestaoValida(versaoApp: ' '), throwsArgumentError);
      expect(
        () => sugestaoValida(versaoApp: 'versão com espaços'),
        throwsArgumentError,
      );
      expect(
        () => sugestaoValida(idempotenciaId: 'não-é-uuid'),
        throwsArgumentError,
      );
      final gerada = sugestaoValida(idempotenciaId: null);
      expect(uuidSugestaoValido(gerada.idempotenciaId), isTrue);
      // UUID versão 4 gerado no aparelho.
      expect(gerada.idempotenciaId[14], '4');
      final outra = sugestaoValida(idempotenciaId: null);
      expect(outra.idempotenciaId, isNot(gerada.idempotenciaId));
    });
  });

  group('payload mínimo', () {
    test('só os campos mínimos, sem dado pessoal', () {
      final payload = sugestaoValida().paraPayload();
      expect(payload.keys.toSet(), {
        'tipo',
        'onde',
        'mensagem',
        'idioma',
        'versao_app',
        'idempotencia_id',
      });
      expect(payload['tipo'], 'erro');
      expect(payload['onde'], 'Bíblia, Gênesis 1');
      expect(payload['idioma'], 'pt');
      expect(payload['versao_app'], '1.10.0+27');
      expect(payload['idempotencia_id'], _uuidFixo);
      for (final proibida in [
        'nome',
        'avatar',
        'device_id',
        'aparelho',
        'email',
        'usuario',
      ]) {
        expect(payload.containsKey(proibida), isFalse, reason: proibida);
      }
      // JSON serializável sem perda.
      final volta = Sugestao.dePayload(
        jsonDecode(jsonEncode(payload)) as Map<String, dynamic>,
      );
      expect(volta, sugestaoValida());
    });

    test('sem onde, a chave nem entra', () {
      final payload = sugestaoValida(onde: null).paraPayload();
      expect(payload.containsKey('onde'), isFalse);
      expect(payload.keys, hasLength(5));
    });

    test('dePayload ignora chaves extras e rejeita inválido', () {
      final comExtra = sugestaoValida().paraPayload()
        ..['nome'] = 'Alguém'
        ..['device_id'] = 'xyz';
      final lida = Sugestao.dePayload(
        comExtra.map((chave, valor) => MapEntry(chave, valor)),
      );
      expect(lida.paraPayload().containsKey('nome'), isFalse);
      expect(lida.paraPayload().containsKey('device_id'), isFalse);

      expect(() => Sugestao.dePayload({'tipo': 'erro'}), throwsFormatException);
      expect(
        () => Sugestao.dePayload({
          'tipo': 'desconhecido',
          'mensagem': 'mensagem válida aqui',
          'idioma': 'pt',
          'versao_app': '1.0.0',
          'idempotencia_id': _uuidFixo,
        }),
        throwsFormatException,
      );
    });
  });

  group('rascunho e fila em SharedPreferences', () {
    test('rascunho incompleto guarda, volta e limpa', () async {
      final repositorio = RepositorioSugestoes();
      const rascunho = RascunhoSugestao(
        tipo: TipoSugestao.conteudo,
        onde: 'Conteúdo',
        mensagem: 'curto',
        idioma: IdiomaSugestao.espanol,
        versaoApp: '1.10.0+27',
      );
      expect(rascunho.prontoParaEnvio, isFalse);
      final guardado = await repositorio.salvarRascunho(rascunho);
      expect(guardado.idempotenciaId, isNotNull);
      expect(uuidSugestaoValido(guardado.idempotenciaId!), isTrue);

      final lido = await RepositorioSugestoes().carregarRascunho();
      expect(lido, guardado);

      await repositorio.limparRascunho();
      expect(await repositorio.carregarRascunho(), isNull);
    });

    test('mudar o conteúdo limpa o UUID reservado', () {
      const rascunho = RascunhoSugestao(
        mensagem: 'mensagem válida aqui',
        versaoApp: '1.10.0+27',
        idempotenciaId: _uuidFixo,
      );
      expect(
        rascunho.copyWith(mensagem: 'outra mensagem válida').idempotenciaId,
        isNull,
      );
      expect(rascunho.copyWith().idempotenciaId, _uuidFixo);
    });

    test('fila persiste, não duplica e remove pelo UUID', () async {
      final repositorio = RepositorioSugestoes();
      final sugestao = sugestaoValida();
      expect(await repositorio.enfileirar(sugestao), isTrue);
      // Mesmo UUID e mesmo payload: idempotência, sem duplicar.
      expect(await repositorio.enfileirar(sugestao), isFalse);

      final fila = await RepositorioSugestoes().listarFila();
      expect(fila, [sugestao]);
      expect(await repositorio.buscarNaFila(_uuidFixo), sugestao);

      expect(await repositorio.removerDaFila(_uuidFixo), isTrue);
      expect(await repositorio.removerDaFila(_uuidFixo), isFalse);
      expect(await repositorio.listarFila(), isEmpty);
    });

    test('mesmo UUID com payload diferente é conflito', () async {
      final repositorio = RepositorioSugestoes();
      await repositorio.enfileirar(sugestaoValida());
      final conflito = sugestaoValida(
        mensagem: 'Outra mensagem válida, mesmo UUID.',
      );
      await expectLater(repositorio.enfileirar(conflito), throwsStateError);
      expect(await repositorio.listarFila(), hasLength(1));
    });

    test('enfileirar rascunho valida, enfileira e limpa rascunho', () async {
      final repositorio = RepositorioSugestoes();
      const rascunho = RascunhoSugestao(
        tipo: TipoSugestao.sugestao,
        mensagem: 'Seria bom ter o salmo do dia em áudio.',
        versaoApp: '1.9.0+26',
      );
      await repositorio.salvarRascunho(rascunho);
      final guardado = await repositorio.carregarRascunho();

      final sugestao = await repositorio.enfileirarRascunho(
        guardado!,
        versaoAppAtual: '1.10.0+27',
      );
      expect(sugestao.versaoApp, '1.10.0+27');
      expect(sugestao.idempotenciaId, guardado.idempotenciaId);
      expect(await repositorio.listarFila(), [sugestao]);
      expect(await repositorio.carregarRascunho(), isNull);

      // Rascunho inválido não entra na fila.
      await expectLater(
        repositorio.enfileirarRascunho(
          const RascunhoSugestao(mensagem: 'curta', versaoApp: '1.0.0'),
        ),
        throwsArgumentError,
      );
      expect(await repositorio.listarFila(), hasLength(1));
    });

    test('dados corrompidos não derrubam rascunho nem fila', () async {
      SharedPreferences.setMockInitialValues({
        RepositorioSugestoes.chaveRascunho: 'não é json',
        RepositorioSugestoes.chaveFila: jsonEncode([
          {'tipo': 'erro'},
          sugestaoValida().paraPayload(),
          'lixo',
        ]),
      });
      final repositorio = RepositorioSugestoes();
      expect(await repositorio.carregarRascunho(), isNull);
      expect(await repositorio.listarFila(), [sugestaoValida()]);

      SharedPreferences.setMockInitialValues({
        RepositorioSugestoes.chaveFila: '{quebrado',
      });
      expect(await RepositorioSugestoes().listarFila(), isEmpty);
    });
  });

  group('transporte interino (copiar e abrir @dabar.catolico)', () {
    test('formata, copia, abre o perfil e NÃO afirma envio', () async {
      String? copiado;
      Uri? aberto;
      final transporte = TransporteInterinoInstagram(
        copiarTexto: (texto) async => copiado = texto,
        abrirDestino: (destino) async {
          aberto = destino;
          return true;
        },
      );

      final resultado = await transporte.entregar(sugestaoValida());

      expect(resultado, isA<SugestaoPreparadaParaCopia>());
      expect(resultado.foiEnviada, isFalse);
      final preparada = resultado as SugestaoPreparadaParaCopia;
      expect(preparada.copiado, isTrue);
      expect(preparada.destinoAberto, isTrue);
      expect(
        preparada.destino,
        Uri.parse('https://www.instagram.com/dabar.catolico/'),
      );
      expect(aberto, preparada.destino);
      expect(copiado, preparada.texto);
      expect(preparada.texto, contains('Tipo: Erro'));
      expect(preparada.texto, contains('Onde: Bíblia, Gênesis 1'));
      expect(
        preparada.texto,
        contains('Mensagem: O título do capítulo aparece cortado na tela.'),
      );
      expect(preparada.texto, contains('Idioma: pt'));
      expect(preparada.texto, contains('Versão do app: 1.10.0+27'));
      expect(preparada.texto, contains('Referência: $_uuidFixo'));
      expect(preparada.texto.toLowerCase(), isNot(contains('enviado')));
    });

    test('texto em espanhol e sem onde', () {
      final texto = formatarSugestaoParaCopia(
        sugestaoValida(
          tipo: TipoSugestao.conteudo,
          onde: null,
          mensagem: 'Quisiera una catequesis sobre la Pascua.',
          idioma: IdiomaSugestao.espanol,
          idempotenciaId: _uuidOutro,
        ),
      );
      expect(texto, contains('Tipo: Contenido'));
      expect(texto, isNot(contains('Dónde:')));
      expect(texto, contains('Mensaje: Quisiera'));
      expect(texto, contains('Idioma: es'));
      expect(texto, contains('Versión de la app: 1.10.0+27'));
      expect(texto, contains('Referencia: $_uuidOutro'));
    });

    test('falha ao abrir mantém texto copiado, sem afirmar envio', () async {
      final transporte = TransporteInterinoInstagram(
        copiarTexto: (_) async {},
        abrirDestino: (_) async => throw StateError('sem app'),
      );
      final resultado = await transporte.entregar(
        sugestaoValida(),
      ) as SugestaoPreparadaParaCopia;
      expect(resultado.copiado, isTrue);
      expect(resultado.destinoAberto, isFalse);
      expect(resultado.foiEnviada, isFalse);
      expect(resultado.texto, isNotEmpty);
    });

    test('falha ao copiar não abre destino e entrega o texto', () async {
      var tentouAbrir = false;
      final transporte = TransporteInterinoInstagram(
        copiarTexto: (_) async => throw StateError('sem clipboard'),
        abrirDestino: (_) async {
          tentouAbrir = true;
          return true;
        },
      );
      final resultado = await transporte.entregar(
        sugestaoValida(),
      ) as SugestaoPreparadaParaCopia;
      expect(resultado.copiado, isFalse);
      expect(resultado.destinoAberto, isFalse);
      expect(tentouAbrir, isFalse);
      expect(resultado.foiEnviada, isFalse);
      expect(resultado.texto, contains('Tipo: Erro'));
    });
  });

  group('transporte HTTP futuro desativado', () {
    test('sem endpoint, inativo e entrega indisponível', () async {
      const transporte = TransporteHttpSugestoes.desativado();
      expect(transporte.endpoint, isNull);
      expect(transporte.ativo, isFalse);

      final resultado = await transporte.entregar(sugestaoValida());
      expect(resultado, isA<EntregaSugestaoIndisponivel>());
      expect(resultado.foiEnviada, isFalse);
    });
  });

  group('serviço: fila só sai com envio real ou confirmação', () {
    test('interino mantém na fila; confirmação manual remove', () async {
      final repositorio = RepositorioSugestoes();
      final servico = ServicoSugestoes(
        repositorio: repositorio,
        transporte: TransporteInterinoInstagram(
          copiarTexto: (_) async {},
          abrirDestino: (_) async => true,
        ),
      );
      final sugestao = await servico.enfileirarRascunho(
        const RascunhoSugestao(
          mensagem: 'Mensagem válida para a fila.',
          versaoApp: '1.10.0+27',
          idempotenciaId: _uuidFixo,
        ),
      );

      final resultado = await servico.tentarEntregar(sugestao.idempotenciaId);
      expect(resultado.foiEnviada, isFalse);
      // Ainda na fila: copiar e abrir não é enviar.
      expect(await repositorio.listarFila(), [sugestao]);

      expect(
        await servico.confirmarEnvioManual(sugestao.idempotenciaId),
        isTrue,
      );
      expect(await repositorio.listarFila(), isEmpty);
    });

    test('transporte que envia de verdade tira da fila', () async {
      final repositorio = RepositorioSugestoes();
      final servico = ServicoSugestoes(
        repositorio: repositorio,
        transporte: TransporteEnviadoFake(),
      );
      await repositorio.enfileirar(sugestaoValida());
      final resultado = await servico.tentarEntregar(_uuidFixo);
      expect(resultado.foiEnviada, isTrue);
      expect(await repositorio.listarFila(), isEmpty);
    });

    test('HTTP desativado mantém na fila', () async {
      final repositorio = RepositorioSugestoes();
      final servico = ServicoSugestoes(
        repositorio: repositorio,
        transporte: const TransporteHttpSugestoes.desativado(),
      );
      await repositorio.enfileirar(sugestaoValida());
      final resultado = await servico.tentarEntregar(_uuidFixo);
      expect(resultado, isA<EntregaSugestaoIndisponivel>());
      expect(await repositorio.listarFila(), hasLength(1));
    });

    test('tentar entregar fora da fila é erro', () async {
      final servico = ServicoSugestoes(
        repositorio: RepositorioSugestoes(),
        transporte: TransporteEnviadoFake(),
      );
      await expectLater(servico.tentarEntregar(_uuidOutro), throwsStateError);
    });
  });
}
