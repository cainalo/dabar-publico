/// Sugestões, erros e pedidos de conteúdo do Verbum Logos Dabar.
///
/// Módulo isolado, sem interface: modelo, validação, rascunho e
/// fila guardados no aparelho (SharedPreferences) e transporte
/// trocável. A interface futura só chama este módulo; nada aqui
/// depende de telas compartilhadas.
///
/// Privacidade: o payload é mínimo — tipo, onde (opcional),
/// mensagem, idioma, versão do app e um UUID de idempotência.
/// Nunca entram nome, avatar, identificador do aparelho ou
/// qualquer outro dado pessoal.
///
/// Transporte interino: enquanto não existe backend neutro, o
/// texto é formatado, copiado e o perfil @dabar.catolico é
/// aberto para a pessoa colar e enviar ela mesma. Isso NÃO é
/// um envio: o resultado é [SugestaoPreparadaParaCopia], a
/// fila mantém o item e só a confirmação manual da pessoa
/// (depois de colar e enviar no Instagram) tira o item da fila.
library;

import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Limites da mensagem, contados em caracteres (runes) depois
/// de aparar espaços das pontas.
const int tamanhoMinimoMensagemSugestao = 10;
const int tamanhoMaximoMensagemSugestao = 2000;

/// Limite do campo opcional "onde" (tela, livro, página...).
const int tamanhoMaximoOndeSugestao = 120;

/// Tipo do recado: sugestão, erro ou pedido de conteúdo.
enum TipoSugestao {
  sugestao('sugestao', 'Sugestão', 'Sugerencia'),
  erro('erro', 'Erro', 'Error'),
  conteudo('conteudo', 'Conteúdo', 'Contenido');

  const TipoSugestao(this.codigo, this.rotuloPt, this.rotuloEs);

  /// Código estável usado no payload e no armazenamento local.
  final String codigo;
  final String rotuloPt;
  final String rotuloEs;

  String rotulo(IdiomaSugestao idioma) =>
      idioma == IdiomaSugestao.espanol ? rotuloEs : rotuloPt;

  static TipoSugestao? deCodigo(Object? valor) {
    for (final tipo in values) {
      if (tipo.codigo == valor) return tipo;
    }
    return null;
  }
}

/// Idioma em que o recado foi escrito.
enum IdiomaSugestao {
  portugues('pt'),
  espanol('es');

  const IdiomaSugestao(this.codigo);

  /// Código estável usado no payload ('pt' ou 'es').
  final String codigo;

  static IdiomaSugestao? deCodigo(Object? valor) {
    for (final idioma in values) {
      if (idioma.codigo == valor) return idioma;
    }
    return null;
  }
}

final RegExp _regexUuid = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
  r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Se [valor] tem formato de UUID.
bool uuidSugestaoValido(String valor) => _regexUuid.hasMatch(valor.trim());

/// Gera um UUID versão 4 aleatório para idempotência: o mesmo
/// recado reenviado carrega o mesmo UUID, e quem recebe pode
/// descartar a duplicata. Não identifica pessoa nem aparelho.
String gerarUuidIdempotencia() {
  final aleatorio = Random.secure();
  final bytes = List<int>.generate(16, (_) => aleatorio.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // versão 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // variante RFC 4122
  String hex(int inicio, int fim) => bytes
      .sublist(inicio, fim)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-'
      '${hex(8, 10)}-${hex(10, 16)}';
}

/// Um recado pronto para entregar, já validado e normalizado.
class Sugestao {
  const Sugestao._({
    required this.idempotenciaId,
    required this.tipo,
    required this.onde,
    required this.mensagem,
    required this.idioma,
    required this.versaoApp,
  });

  /// Cria validando tudo. Lança [ArgumentError] com a explicação
  /// em português quando algo está fora das regras. Sem
  /// [idempotenciaId], gera um UUID novo.
  factory Sugestao.criar({
    required TipoSugestao tipo,
    String? onde,
    required String mensagem,
    required IdiomaSugestao idioma,
    required String versaoApp,
    String? idempotenciaId,
  }) {
    final problema =
        problemaMensagem(mensagem) ??
        problemaOnde(onde) ??
        problemaVersaoApp(versaoApp);
    if (problema != null) {
      throw ArgumentError(problema);
    }
    final id = idempotenciaId?.trim() ?? gerarUuidIdempotencia();
    if (!uuidSugestaoValido(id)) {
      throw ArgumentError.value(
        idempotenciaId,
        'idempotenciaId',
        'precisa ser um UUID válido',
      );
    }
    final ondeLimpo = onde?.trim();
    return Sugestao._(
      idempotenciaId: id.toLowerCase(),
      tipo: tipo,
      onde: (ondeLimpo == null || ondeLimpo.isEmpty) ? null : ondeLimpo,
      mensagem: mensagem.trim(),
      idioma: idioma,
      versaoApp: versaoApp.trim(),
    );
  }

  /// Reconstrói a partir do payload (fila local ou futuro HTTP),
  /// validando de novo. Chaves desconhecidas são ignoradas: só
  /// os campos mínimos entram, mesmo que o JSON traga outros.
  factory Sugestao.dePayload(Map<String, dynamic> payload) {
    final tipo = TipoSugestao.deCodigo(payload['tipo']);
    final idioma = IdiomaSugestao.deCodigo(payload['idioma']);
    final onde = payload['onde'];
    final mensagem = payload['mensagem'];
    final versaoApp = payload['versao_app'];
    final id = payload['idempotencia_id'];
    if (tipo == null ||
        idioma == null ||
        (onde != null && onde is! String) ||
        mensagem is! String ||
        versaoApp is! String ||
        id is! String) {
      throw const FormatException('Payload de sugestão inválido.');
    }
    return Sugestao.criar(
      tipo: tipo,
      onde: onde as String?,
      mensagem: mensagem,
      idioma: idioma,
      versaoApp: versaoApp,
      idempotenciaId: id,
    );
  }

  /// UUID de idempotência deste recado.
  final String idempotenciaId;
  final TipoSugestao tipo;

  /// Onde aconteceu / onde entra (tela, livro, página...).
  /// Opcional: nulo quando a pessoa não informa.
  final String? onde;
  final String mensagem;
  final IdiomaSugestao idioma;

  /// Versão do app que gerou o recado (ex.: '1.10.0+27').
  final String versaoApp;

  /// Problema da mensagem, ou nulo se está válida. A contagem é
  /// em caracteres (runes), não em unidades UTF-16: um emoji
  /// conta um caractere.
  static String? problemaMensagem(String mensagem) {
    final tamanho = mensagem.trim().runes.length;
    if (tamanho < tamanhoMinimoMensagemSugestao) {
      return 'A mensagem precisa ter pelo menos '
          '$tamanhoMinimoMensagemSugestao caracteres.';
    }
    if (tamanho > tamanhoMaximoMensagemSugestao) {
      return 'A mensagem pode ter no máximo '
          '$tamanhoMaximoMensagemSugestao caracteres.';
    }
    return null;
  }

  /// Problema do campo opcional "onde", ou nulo se está válido
  /// (vazio também é válido: vira ausência do campo).
  static String? problemaOnde(String? onde) {
    if (onde == null) return null;
    if (onde.trim().runes.length > tamanhoMaximoOndeSugestao) {
      return 'O campo "onde" pode ter no máximo '
          '$tamanhoMaximoOndeSugestao caracteres.';
    }
    return null;
  }

  /// Problema da versão do app, ou nulo se está válida.
  static String? problemaVersaoApp(String versaoApp) {
    final versao = versaoApp.trim();
    if (versao.isEmpty) return 'A versão do app é obrigatória.';
    if (versao.length > 32 ||
        !RegExp(r'^[A-Za-z0-9][A-Za-z0-9._+\-]*$').hasMatch(versao)) {
      return 'A versão do app está em formato inválido.';
    }
    return null;
  }

  /// Payload mínimo, pronto para JSON. Só estas chaves — nada de
  /// nome, avatar ou identificador do aparelho. "onde" só entra
  /// quando informado.
  Map<String, Object?> paraPayload() => <String, Object?>{
    'tipo': tipo.codigo,
    if (onde != null) 'onde': onde,
    'mensagem': mensagem,
    'idioma': idioma.codigo,
    'versao_app': versaoApp,
    'idempotencia_id': idempotenciaId,
  };

  @override
  bool operator ==(Object other) =>
      other is Sugestao &&
      other.idempotenciaId == idempotenciaId &&
      other.tipo == tipo &&
      other.onde == onde &&
      other.mensagem == mensagem &&
      other.idioma == idioma &&
      other.versaoApp == versaoApp;

  @override
  int get hashCode =>
      Object.hash(idempotenciaId, tipo, onde, mensagem, idioma, versaoApp);

  /// Sem a mensagem: registro em log não expõe o texto da pessoa.
  @override
  String toString() => 'Sugestao(${tipo.codigo}, $idempotenciaId)';
}

/// Rascunho em edição. Pode estar incompleto ou inválido — é
/// guardado como está para a pessoa continuar depois. Só vira
/// [Sugestao] (e entra na fila) quando passa na validação.
class RascunhoSugestao {
  const RascunhoSugestao({
    this.tipo = TipoSugestao.sugestao,
    this.onde = '',
    this.mensagem = '',
    this.idioma = IdiomaSugestao.portugues,
    this.versaoApp = '',
    this.idempotenciaId,
  });

  factory RascunhoSugestao.deJson(Map<String, dynamic> json) {
    final tipo = TipoSugestao.deCodigo(json['tipo']);
    final idioma = IdiomaSugestao.deCodigo(json['idioma']);
    final onde = json['onde'];
    final mensagem = json['mensagem'];
    final versaoApp = json['versao_app'];
    final id = json['idempotencia_id'];
    if (tipo == null ||
        idioma == null ||
        (onde != null && onde is! String) ||
        (mensagem != null && mensagem is! String) ||
        (versaoApp != null && versaoApp is! String)) {
      throw const FormatException('Rascunho de sugestão inválido.');
    }
    return RascunhoSugestao(
      tipo: tipo,
      onde: (onde as String?) ?? '',
      mensagem: (mensagem as String?) ?? '',
      idioma: idioma,
      versaoApp: (versaoApp as String?) ?? '',
      // UUID guardado inválido não derruba o rascunho: gera outro.
      idempotenciaId: (id is String && uuidSugestaoValido(id))
          ? id.toLowerCase()
          : null,
    );
  }

  final TipoSugestao tipo;
  final String onde;
  final String mensagem;
  final IdiomaSugestao idioma;
  final String versaoApp;

  /// UUID reservado para este rascunho. Mudar o conteúdo limpa
  /// o UUID (ver [copyWith]): idempotência vale para um payload
  /// só, nunca para dois textos diferentes.
  final String? idempotenciaId;

  RascunhoSugestao copyWith({
    TipoSugestao? tipo,
    String? onde,
    String? mensagem,
    IdiomaSugestao? idioma,
    String? versaoApp,
    String? idempotenciaId,
  }) {
    final mudouConteudo =
        (tipo != null && tipo != this.tipo) ||
        (onde != null && onde != this.onde) ||
        (mensagem != null && mensagem != this.mensagem) ||
        (idioma != null && idioma != this.idioma) ||
        (versaoApp != null && versaoApp != this.versaoApp);
    return RascunhoSugestao(
      tipo: tipo ?? this.tipo,
      onde: onde ?? this.onde,
      mensagem: mensagem ?? this.mensagem,
      idioma: idioma ?? this.idioma,
      versaoApp: versaoApp ?? this.versaoApp,
      idempotenciaId:
          idempotenciaId ?? (mudouConteudo ? null : this.idempotenciaId),
    );
  }

  /// Garante um UUID reservado, gerando se ainda não houver.
  RascunhoSugestao comIdempotencia() => idempotenciaId != null
      ? this
      : copyWith(idempotenciaId: gerarUuidIdempotencia());

  /// Primeiro problema que impede o envio, ou nulo se já pode
  /// virar [Sugestao]. Para a interface mostrar enquanto edita.
  String? get problemaParaEnvio =>
      Sugestao.problemaMensagem(mensagem) ??
      Sugestao.problemaOnde(onde) ??
      Sugestao.problemaVersaoApp(versaoApp);

  bool get prontoParaEnvio => problemaParaEnvio == null;

  /// Valida e converte. [versaoAppAtual], quando informada,
  /// substitui a versão guardada no rascunho (a pessoa pode ter
  /// atualizado o app com o rascunho aberto).
  Sugestao preparar({String? versaoAppAtual}) => Sugestao.criar(
    tipo: tipo,
    onde: onde,
    mensagem: mensagem,
    idioma: idioma,
    versaoApp: versaoAppAtual ?? versaoApp,
    idempotenciaId: idempotenciaId,
  );

  /// JSON local do rascunho (não é payload de envio: pode estar
  /// incompleto). Mesmos campos mínimos, nada pessoal.
  Map<String, Object?> paraJson() => <String, Object?>{
    'tipo': tipo.codigo,
    'onde': onde,
    'mensagem': mensagem,
    'idioma': idioma.codigo,
    'versao_app': versaoApp,
    if (idempotenciaId != null) 'idempotencia_id': idempotenciaId,
  };

  @override
  bool operator ==(Object other) =>
      other is RascunhoSugestao &&
      other.tipo == tipo &&
      other.onde == onde &&
      other.mensagem == mensagem &&
      other.idioma == idioma &&
      other.versaoApp == versaoApp &&
      other.idempotenciaId == idempotenciaId;

  @override
  int get hashCode =>
      Object.hash(tipo, onde, mensagem, idioma, versaoApp, idempotenciaId);
}

/// Rascunho e fila persistidos em SharedPreferences.
///
/// A fila guarda recados validados ainda não entregues (no
/// transporte interino: ainda não colados/enviados pela pessoa
/// no Instagram). Enfileirar o mesmo UUID com o mesmo payload
/// não duplica; o mesmo UUID com payload diferente é conflito.
class RepositorioSugestoes {
  RepositorioSugestoes({
    Future<SharedPreferences> Function()? obterPreferencias,
  }) : _obterPreferencias = obterPreferencias ?? SharedPreferences.getInstance;

  static const String chaveRascunho = 'vld_sugestoes_rascunho_v1';
  static const String chaveFila = 'vld_sugestoes_fila_v1';

  final Future<SharedPreferences> Function() _obterPreferencias;

  /// Serializa as operações desta instância para leitura-
  /// alteração-escrita não se atropelar.
  Future<void> _cadeia = Future<void>.value();

  Future<T> _serializar<T>(Future<T> Function() operacao) {
    final resultado = _cadeia.then((_) => operacao());
    _cadeia = resultado.then<void>(
      (_) {},
      onError: (Object erro, StackTrace pilha) {},
    );
    return resultado;
  }

  /// Guarda o rascunho como está (mesmo incompleto) e devolve a
  /// versão guardada, já com UUID reservado.
  Future<RascunhoSugestao> salvarRascunho(RascunhoSugestao rascunho) {
    return _serializar(() async {
      final guardado = rascunho.comIdempotencia();
      final prefs = await _obterPreferencias();
      final ok = await prefs.setString(
        chaveRascunho,
        jsonEncode(guardado.paraJson()),
      );
      if (!ok) {
        throw StateError('Não foi possível guardar o rascunho.');
      }
      return guardado;
    });
  }

  /// Rascunho guardado, ou nulo se não há ou está corrompido.
  Future<RascunhoSugestao?> carregarRascunho() {
    return _serializar(() async {
      final prefs = await _obterPreferencias();
      return _lerRascunho(prefs);
    });
  }

  Future<void> limparRascunho() {
    return _serializar(() async {
      final prefs = await _obterPreferencias();
      await prefs.remove(chaveRascunho);
    });
  }

  /// Coloca o recado na fila. Devolve `true` se entrou agora e
  /// `false` se o mesmo recado (mesmo UUID e payload) já estava
  /// lá. Mesmo UUID com payload diferente lança [StateError].
  Future<bool> enfileirar(Sugestao sugestao) {
    return _serializar(() async {
      final prefs = await _obterPreferencias();
      final fila = _lerFila(prefs);
      final entrou = _acrescentar(fila, sugestao);
      if (entrou) await _gravarFila(prefs, fila);
      return entrou;
    });
  }

  /// Valida o rascunho, enfileira e limpa o rascunho guardado
  /// quando ele é este mesmo recado. Devolve o recado na fila.
  Future<Sugestao> enfileirarRascunho(
    RascunhoSugestao rascunho, {
    String? versaoAppAtual,
  }) {
    return _serializar(() async {
      final sugestao = rascunho.comIdempotencia().preparar(
        versaoAppAtual: versaoAppAtual,
      );
      final prefs = await _obterPreferencias();
      final fila = _lerFila(prefs);
      if (_acrescentar(fila, sugestao)) {
        await _gravarFila(prefs, fila);
      }
      final guardado = _lerRascunho(prefs);
      if (guardado != null && _mesmoRecado(guardado, sugestao)) {
        await prefs.remove(chaveRascunho);
      }
      return sugestao;
    });
  }

  /// Fila atual, na ordem em que os recados entraram.
  Future<List<Sugestao>> listarFila() {
    return _serializar(() async {
      final prefs = await _obterPreferencias();
      return List<Sugestao>.unmodifiable(_lerFila(prefs));
    });
  }

  Future<Sugestao?> buscarNaFila(String idempotenciaId) {
    return _serializar(() async {
      final prefs = await _obterPreferencias();
      for (final sugestao in _lerFila(prefs)) {
        if (sugestao.idempotenciaId == idempotenciaId) return sugestao;
      }
      return null;
    });
  }

  /// Tira um recado da fila pelo UUID. Devolve se ele estava lá.
  Future<bool> removerDaFila(String idempotenciaId) {
    return _serializar(() async {
      final prefs = await _obterPreferencias();
      final fila = _lerFila(prefs);
      final antes = fila.length;
      fila.removeWhere((s) => s.idempotenciaId == idempotenciaId);
      if (fila.length == antes) return false;
      await _gravarFila(prefs, fila);
      return true;
    });
  }

  bool _acrescentar(List<Sugestao> fila, Sugestao sugestao) {
    for (final existente in fila) {
      if (existente.idempotenciaId == sugestao.idempotenciaId) {
        if (existente == sugestao) return false;
        throw StateError(
          'Já existe outro recado na fila com o mesmo UUID de '
          'idempotência.',
        );
      }
    }
    fila.add(sugestao);
    return true;
  }

  bool _mesmoRecado(RascunhoSugestao rascunho, Sugestao sugestao) {
    if (rascunho.idempotenciaId == sugestao.idempotenciaId) return true;
    return rascunho.tipo == sugestao.tipo &&
        rascunho.onde.trim() == (sugestao.onde ?? '') &&
        rascunho.mensagem.trim() == sugestao.mensagem &&
        rascunho.idioma == sugestao.idioma;
  }

  RascunhoSugestao? _lerRascunho(SharedPreferences prefs) {
    final texto = prefs.getString(chaveRascunho);
    if (texto == null) return null;
    try {
      final json = jsonDecode(texto);
      if (json is! Map<String, dynamic>) return null;
      return RascunhoSugestao.deJson(json);
    } on FormatException {
      return null;
    }
  }

  List<Sugestao> _lerFila(SharedPreferences prefs) {
    final texto = prefs.getString(chaveFila);
    if (texto == null) return <Sugestao>[];
    final Object? json;
    try {
      json = jsonDecode(texto);
    } on FormatException {
      return <Sugestao>[];
    }
    if (json is! List) return <Sugestao>[];
    final fila = <Sugestao>[];
    for (final item in json) {
      if (item is! Map<String, dynamic>) continue;
      try {
        fila.add(Sugestao.dePayload(item));
      } on FormatException {
        continue; // item corrompido não derruba a fila inteira
      } on ArgumentError {
        continue;
      }
    }
    return fila;
  }

  Future<void> _gravarFila(SharedPreferences prefs, List<Sugestao> fila) async {
    final ok = await prefs.setString(
      chaveFila,
      jsonEncode(fila.map((s) => s.paraPayload()).toList()),
    );
    if (!ok) {
      throw StateError('Não foi possível guardar a fila de sugestões.');
    }
  }
}

/// Resultado de uma tentativa de entrega. Só [SugestaoEnviada]
/// significa enviado de verdade.
sealed class ResultadoEntregaSugestao {
  const ResultadoEntregaSugestao();

  bool get foiEnviada;
}

/// Entregue de verdade (transporte futuro com backend). O
/// transporte interino nunca devolve isto.
final class SugestaoEnviada extends ResultadoEntregaSugestao {
  const SugestaoEnviada();

  @override
  bool get foiEnviada => true;
}

/// Texto formatado para a pessoa colar e enviar ela mesma.
/// NÃO foi enviado: a interface não deve afirmar envio a partir
/// deste resultado, e o item continua na fila até a pessoa
/// confirmar que colou e enviou.
final class SugestaoPreparadaParaCopia extends ResultadoEntregaSugestao {
  const SugestaoPreparadaParaCopia({
    required this.texto,
    required this.destino,
    required this.copiado,
    required this.destinoAberto,
  });

  /// Texto pronto para colar (também serve para a interface
  /// mostrar e a pessoa copiar na mão se a cópia falhar).
  final String texto;

  /// Para onde a pessoa vai colar (@dabar.catolico).
  final Uri destino;

  /// Se o texto entrou na área de transferência.
  final bool copiado;

  /// Se o destino abriu. Só tenta abrir depois de copiar.
  final bool destinoAberto;

  @override
  bool get foiEnviada => false;
}

/// Entrega indisponível (ex.: transporte HTTP ainda desativado).
final class EntregaSugestaoIndisponivel extends ResultadoEntregaSugestao {
  const EntregaSugestaoIndisponivel(this.motivo);

  final String motivo;

  @override
  bool get foiEnviada => false;
}

/// Transporte trocável de sugestões. Hoje: interino (copiar e
/// abrir o Instagram). Futuro: HTTP com backend neutro, sem
/// mudar modelo, rascunho nem fila.
abstract interface class TransporteSugestoes {
  Future<ResultadoEntregaSugestao> entregar(Sugestao sugestao);
}

/// Formata o recado como texto para colar, no idioma dele, com
/// os mesmos campos mínimos do payload — nada pessoal a mais.
String formatarSugestaoParaCopia(Sugestao sugestao) {
  final es = sugestao.idioma == IdiomaSugestao.espanol;
  final linhas = <String>[
    es
        ? 'Mensaje para Verbum Logos Dabar'
        : 'Mensagem para o Verbum Logos Dabar',
    '${es ? 'Tipo' : 'Tipo'}: ${sugestao.tipo.rotulo(sugestao.idioma)}',
    if (sugestao.onde != null) '${es ? 'Dónde' : 'Onde'}: ${sugestao.onde}',
    '${es ? 'Mensaje' : 'Mensagem'}: ${sugestao.mensagem}',
    '${es ? 'Idioma' : 'Idioma'}: ${sugestao.idioma.codigo}',
    '${es ? 'Versión de la app' : 'Versão do app'}: '
        '${sugestao.versaoApp}',
    '${es ? 'Referencia' : 'Referência'}: ${sugestao.idempotenciaId}',
  ];
  return linhas.join('\n');
}

typedef CopiadorTextoSugestao = Future<void> Function(String texto);
typedef AbridorDestinoSugestao = Future<bool> Function(Uri destino);

/// Transporte interino: copia o texto formatado e abre o perfil
/// @dabar.catolico para a pessoa colar e enviar ela mesma.
///
/// Nunca afirma envio: devolve [SugestaoPreparadaParaCopia] com
/// `foiEnviada == false`, mesmo quando copiar e abrir dão certo.
class TransporteInterinoInstagram implements TransporteSugestoes {
  TransporteInterinoInstagram({
    CopiadorTextoSugestao? copiarTexto,
    AbridorDestinoSugestao? abrirDestino,
  }) : _copiarTexto = copiarTexto ?? _copiarPadrao,
       _abrirDestino = abrirDestino ?? _abrirPadrao;

  /// Perfil que recebe os recados nesta etapa.
  static final Uri destino = Uri.parse(
    'https://www.instagram.com/dabar.catolico/',
  );

  final CopiadorTextoSugestao _copiarTexto;
  final AbridorDestinoSugestao _abrirDestino;

  static Future<void> _copiarPadrao(String texto) =>
      Clipboard.setData(ClipboardData(text: texto));

  static Future<bool> _abrirPadrao(Uri destino) =>
      launchUrl(destino, mode: LaunchMode.externalApplication);

  @override
  Future<ResultadoEntregaSugestao> entregar(Sugestao sugestao) async {
    final texto = formatarSugestaoParaCopia(sugestao);
    var copiado = false;
    try {
      await _copiarTexto(texto);
      copiado = true;
    } catch (_) {
      copiado = false;
    }
    var destinoAberto = false;
    if (copiado) {
      try {
        destinoAberto = await _abrirDestino(destino);
      } catch (_) {
        destinoAberto = false;
      }
    }
    return SugestaoPreparadaParaCopia(
      texto: texto,
      destino: destino,
      copiado: copiado,
      destinoAberto: destinoAberto,
    );
  }
}

/// Transporte HTTP futuro, ainda desativado e sem endpoint:
/// não faz rede nenhuma. Só ganha endpoint quando existir um
/// backend neutro aprovado; até lá, toda entrega volta
/// indisponível e o recado permanece na fila.
class TransporteHttpSugestoes implements TransporteSugestoes {
  const TransporteHttpSugestoes.desativado();

  /// Sem endpoint nesta etapa, de propósito.
  Uri? get endpoint => null;

  bool get ativo => false;

  @override
  Future<ResultadoEntregaSugestao> entregar(Sugestao sugestao) async {
    return EntregaSugestaoIndisponivel(
      sugestao.idioma == IdiomaSugestao.espanol
          ? 'El envío directo aún no está disponible.'
          : 'O envio direto ainda não está disponível.',
    );
  }
}

/// Junta fila e transporte: enfileira, tenta entregar e só tira
/// da fila quando houve envio de verdade ou confirmação manual.
class ServicoSugestoes {
  const ServicoSugestoes({required this.repositorio, required this.transporte});

  final RepositorioSugestoes repositorio;
  final TransporteSugestoes transporte;

  Future<Sugestao> enfileirarRascunho(
    RascunhoSugestao rascunho, {
    String? versaoAppAtual,
  }) =>
      repositorio.enfileirarRascunho(rascunho, versaoAppAtual: versaoAppAtual);

  /// Tenta entregar um item da fila. Remove da fila somente se
  /// o transporte confirmar envio real ([SugestaoEnviada]); no
  /// transporte interino o item fica, esperando a pessoa colar,
  /// enviar e confirmar com [confirmarEnvioManual].
  Future<ResultadoEntregaSugestao> tentarEntregar(String idempotenciaId) async {
    final sugestao = await repositorio.buscarNaFila(idempotenciaId);
    if (sugestao == null) {
      throw StateError('Este recado não está na fila.');
    }
    final resultado = await transporte.entregar(sugestao);
    if (resultado.foiEnviada) {
      await repositorio.removerDaFila(idempotenciaId);
    }
    return resultado;
  }

  /// A pessoa confirmou que colou e enviou ela mesma (transporte
  /// interino): agora sim o item sai da fila.
  Future<bool> confirmarEnvioManual(String idempotenciaId) =>
      repositorio.removerDaFila(idempotenciaId);
}
