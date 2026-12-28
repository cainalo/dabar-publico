/// Coleção pessoal do Verbum Logos Dabar: favorito e lido para
/// conteúdo, versículo, oração e santo, salvos só no aparelho.
///
/// Módulo isolado de propósito: não conhece telas nem catálogos.
/// O [id] de cada registro é opaco para este módulo — um id que já
/// não existe no catálogo atual (órfão) é guardado na mesma, nunca
/// filtrado na leitura. Registros de um tipo ainda desconhecido
/// (ex.: gravados por uma versão mais nova) também são preservados
/// tal e qual e voltam a ser gravados no próximo save.
///
/// Persistência em SharedPreferences, chave [ColecaoPessoal.chave].
/// JSON corrompido nunca é apagado em silêncio: o texto original é
/// copiado verbatim para [ColecaoPessoal.chaveCorrompido] antes de
/// a coleção começar vazia, e a chave principal só é sobrescrita
/// numa alteração posterior.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lê o texto guardado numa chave de persistência (null = ausente).
typedef ColecaoPessoalLer = Future<String?> Function(String chave);

/// Grava [valor] numa chave de persistência. Deve lançar em caso de
/// falha, para quem chamou saber que não ficou salvo.
typedef ColecaoPessoalGravar = Future<void> Function(
  String chave,
  String valor,
);

/// Os quatro tipos de item que podem entrar na coleção pessoal.
enum TipoColecao {
  conteudo('conteudo', 'Conteúdo'),
  versiculo('versiculo', 'Versículo'),
  oracao('oracao', 'Oração'),
  santo('santo', 'Santo');

  const TipoColecao(this.codigo, this.nome);

  /// Código estável gravado no JSON. Não mudar: é a identidade do
  /// tipo nos aparelhos de quem já usa o app.
  final String codigo;

  /// Nome para mostrar na interface.
  final String nome;

  /// Tipo pelo [codigo] gravado, ou null se for desconhecido.
  static TipoColecao? deCodigo(String codigo) {
    for (final tipo in values) {
      if (tipo.codigo == codigo) return tipo;
    }
    return null;
  }
}

/// Um item da coleção: favorito e/ou lido, com as datas de cada um.
///
/// Imutável. [favoritoEm] só existe quando [favorito] é true e
/// [lidoEm] só quando [lido] é true. Um registro sem favorito nem
/// lido está [vazio] e não é guardado: tirar o último dos dois
/// apaga o registro.
class RegistroColecao {
  const RegistroColecao({
    required this.tipo,
    required this.id,
    this.favorito = false,
    this.lido = false,
    this.favoritoEm,
    this.lidoEm,
    required this.atualizadoEm,
    this.extras = const {},
  });

  /// Lê um registro do JSON gravado. Lança [FormatException] se o
  /// mapa não for um registro válido (tipo desconhecido, id vazio,
  /// favorito/lido que não são bool, data ilegível).
  factory RegistroColecao.fromJson(Map<String, dynamic> json) {
    final registro = _tentarLer(json);
    if (registro == null) {
      throw FormatException('Registro de coleção inválido', json);
    }
    return registro.$1;
  }

  final TipoColecao tipo;

  /// Identificador opaco do item dentro do [tipo] (id do conteúdo,
  /// chave do versículo, id da oração, nome/id do santo...). Este
  /// módulo nunca valida o id contra catálogo nenhum.
  final String id;

  final bool favorito;
  final bool lido;

  /// Quando foi marcado favorito; null se não é favorito.
  final DateTime? favoritoEm;

  /// Quando foi marcado lido; null se não foi lido.
  final DateTime? lidoEm;

  /// Última alteração do registro.
  final DateTime atualizadoEm;

  /// Campos desconhecidos que vinham no JSON (ex.: de uma versão
  /// mais nova do app). São guardados e regravados sem alteração,
  /// para um downgrade não apagar dados que ainda não conhece.
  final Map<String, dynamic> extras;

  /// Chave única do registro: tipo + id.
  String get chave => '${tipo.codigo}:$id';

  /// Sem favorito nem lido: não se guarda.
  bool get vazio => !favorito && !lido;

  Map<String, dynamic> toJson() => {
    ...extras,
    'tipo': tipo.codigo,
    'id': id,
    'favorito': favorito,
    'lido': lido,
    'favoritoEm': favoritoEm?.toIso8601String(),
    'lidoEm': lidoEm?.toIso8601String(),
    'atualizadoEm': atualizadoEm.toIso8601String(),
  };

  RegistroColecao _copiar({
    bool? favorito,
    bool? lido,
    DateTime? favoritoEm,
    DateTime? lidoEm,
    bool limparFavoritoEm = false,
    bool limparLidoEm = false,
    DateTime? atualizadoEm,
    Map<String, dynamic>? extras,
  }) => RegistroColecao(
    tipo: tipo,
    id: id,
    favorito: favorito ?? this.favorito,
    lido: lido ?? this.lido,
    favoritoEm: limparFavoritoEm ? null : (favoritoEm ?? this.favoritoEm),
    lidoEm: limparLidoEm ? null : (lidoEm ?? this.lidoEm),
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    extras: extras ?? this.extras,
  );

  @override
  bool operator ==(Object other) =>
      other is RegistroColecao &&
      other.tipo == tipo &&
      other.id == id &&
      other.favorito == favorito &&
      other.lido == lido &&
      other.favoritoEm == favoritoEm &&
      other.lidoEm == lidoEm &&
      other.atualizadoEm == atualizadoEm &&
      jsonEncode(other.extras) == jsonEncode(extras);

  @override
  int get hashCode => Object.hash(
    tipo,
    id,
    favorito,
    lido,
    favoritoEm,
    lidoEm,
    atualizadoEm,
    jsonEncode(extras),
  );

  @override
  String toString() =>
      'RegistroColecao($chave, favorito: $favorito, '
      'lido: $lido)';
}

const _camposConhecidos = {
  'tipo',
  'id',
  'favorito',
  'lido',
  'favoritoEm',
  'lidoEm',
  'atualizadoEm',
};

/// Tenta ler um registro; devolve o registro e se foi preciso
/// normalizar alguma coisa (id com espaços, data em falta para um
/// favorito/lido, data sobrando para um não-favorito/não-lido...).
/// Null = não é um registro reconhecível; quem chama preserva o
/// valor original em vez de o deitar fora.
(RegistroColecao, bool)? _tentarLer(Map<String, dynamic> json) {
  final tipoBruto = json['tipo'];
  final idBruto = json['id'];
  if (tipoBruto is! String || idBruto is! String) return null;
  final tipo = TipoColecao.deCodigo(tipoBruto);
  if (tipo == null) return null;
  final id = idBruto.trim();
  if (id.isEmpty) return null;

  final favoritoBruto = json['favorito'];
  final lidoBruto = json['lido'];
  if (favoritoBruto != null && favoritoBruto is! bool) return null;
  if (lidoBruto != null && lidoBruto is! bool) return null;
  final favorito = favoritoBruto == true;
  final lido = lidoBruto == true;

  var normalizou = id != idBruto;
  DateTime? data(String campo) {
    final bruto = json[campo];
    if (bruto == null) return null;
    if (bruto is! String) throw const FormatException('data não é texto');
    final lida = DateTime.tryParse(bruto);
    if (lida == null) throw const FormatException('data ilegível');
    return lida;
  }

  final DateTime? favoritoEmBruto;
  final DateTime? lidoEmBruto;
  final DateTime? atualizadoEmBruto;
  try {
    favoritoEmBruto = data('favoritoEm');
    lidoEmBruto = data('lidoEm');
    atualizadoEmBruto = data('atualizadoEm');
  } on FormatException {
    return null;
  }

  // Sem data de atualização, usa a mais recente das outras; sem
  // nenhuma, época zero (registro antigo/sem relógio, vai para o
  // fim das listas ordenadas por data).
  final atualizadoEm =
      atualizadoEmBruto ??
      _maisRecente(favoritoEmBruto, lidoEmBruto) ??
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  if (atualizadoEmBruto == null) normalizou = true;

  // Data só existe com a marca correspondente; marca sem data
  // herda a data de atualização.
  final favoritoEm = favorito ? (favoritoEmBruto ?? atualizadoEm) : null;
  final lidoEm = lido ? (lidoEmBruto ?? atualizadoEm) : null;
  if (favoritoEm != favoritoEmBruto || lidoEm != lidoEmBruto) {
    normalizou = true;
  }

  final extras = <String, dynamic>{
    for (final entrada in json.entries)
      if (!_camposConhecidos.contains(entrada.key)) entrada.key: entrada.value,
  };

  return (
    RegistroColecao(
      tipo: tipo,
      id: id,
      favorito: favorito,
      lido: lido,
      favoritoEm: favoritoEm,
      lidoEm: lidoEm,
      atualizadoEm: atualizadoEm,
      extras: Map.unmodifiable(extras),
    ),
    normalizou,
  );
}

DateTime? _maisRecente(DateTime? a, DateTime? b) {
  if (a == null) return b;
  if (b == null) return a;
  return a.isAfter(b) ? a : b;
}

DateTime? _maisAntiga(DateTime? a, DateTime? b) {
  if (a == null) return b;
  if (b == null) return a;
  return a.isBefore(b) ? a : b;
}

/// A coleção pessoal, persistida no aparelho.
///
/// A instância partilhada é [instancia], mas é injetável: testes e
/// telas podem criar/substituir instâncias com armazenamento e
/// relógio próprios ([ler], [gravar], [agora]). Sem injeção, usa
/// SharedPreferences e o relógio do aparelho.
///
/// Saves são serializados numa fila: alterações seguidas nunca
/// gravam fora de ordem nem se atropelam, e uma gravação que falha
/// lança para quem a pediu sem envenenar as seguintes.
class ColecaoPessoal extends ChangeNotifier {
  ColecaoPessoal({
    ColecaoPessoalLer? ler,
    ColecaoPessoalGravar? gravar,
    DateTime Function()? agora,
  }) : _ler = ler ?? _lerPrefs,
       _gravar = gravar ?? _gravarPrefs,
       _agora = agora ?? DateTime.now;

  /// Instância partilhada do app. Substituível (testes, injeção).
  static ColecaoPessoal instancia = ColecaoPessoal();

  /// Chave principal no SharedPreferences.
  static const chave = 'vld_colecao_v1';

  /// Onde o JSON corrompido é preservado verbatim antes de a
  /// coleção recomeçar vazia.
  static const chaveCorrompido = '${chave}_corrompido';

  final ColecaoPessoalLer _ler;
  final ColecaoPessoalGravar _gravar;
  final DateTime Function() _agora;

  final Map<String, RegistroColecao> _registros = {};

  /// Entradas gravadas que este módulo não reconhece (tipo futuro,
  /// formato inesperado). Guardadas tal e qual e regravadas em
  /// cada save, nunca apagadas em silêncio. Só [limpar] as remove.
  List<Object?> _desconhecidos = [];

  bool _carregado = false;
  bool _descartado = false;
  Future<void>? _carregando;

  /// Fila de gravações: cada save espera pelo anterior. Guardada
  /// já com o erro tratado, para uma falha não travar a fila; quem
  /// pediu o save recebe o erro na sua própria Future.
  Future<void> _filaSaves = Future.value();

  /// Trava das secções críticas (aplicar alteração / reler), para
  /// uma releitura nunca atropelar uma alteração a meio. Não cobre
  /// a gravação em si: a interface vê a alteração de imediato.
  Future<void> _trava = Future.value();

  bool get carregado => _carregado;

  static Future<String?> _lerPrefs(String chave) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(chave);
  }

  static Future<void> _gravarPrefs(String chave, String valor) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(chave, valor);
    if (!ok) {
      throw StateError('SharedPreferences recusou gravar $chave');
    }
  }

  // --- Leitura -----------------------------------------------------------

  /// Carrega do aparelho (uma vez; chamadas seguintes devolvem a
  /// mesma Future). Se falhar, pode tentar de novo.
  Future<void> carregar() => _carregando ??= _carregar();

  Future<void> _carregar() async {
    try {
      await _comTrava(_lerEAplicar);
    } catch (_) {
      _carregando = null;
      rethrow;
    }
  }

  /// Relê do aparelho, descartando o que está em memória. Espera
  /// pelos saves pendentes antes de ler, para não reler um estado
  /// anterior a uma alteração já feita.
  Future<void> recarregar() {
    final futuro = _comTrava(() async {
      await _filaSaves;
      _carregado = false;
      await _lerEAplicar();
    });
    _carregando = futuro.catchError((Object erro) {
      _carregando = null;
      throw erro;
    });
    return futuro;
  }

  Future<void> _lerEAplicar() async {
    final bruto = await _ler(chave);
    _registros.clear();
    _desconhecidos = [];
    var limparGravado = false;

    if (bruto != null && bruto.trim().isNotEmpty) {
      Object? decodificado;
      var corrompido = false;
      try {
        decodificado = jsonDecode(bruto);
      } catch (_) {
        corrompido = true;
      }
      if (!corrompido && decodificado is! List) corrompido = true;

      if (corrompido) {
        // Preserva o original verbatim antes de começar vazia. Se
        // nem isso der para gravar, a leitura falha: começar vazia
        // e gravar por cima destruiria os dados sem cópia.
        await _enfileirarEscrita(chaveCorrompido, bruto);
      } else {
        for (final item in decodificado as List) {
          if (item is! Map) {
            _desconhecidos.add(item);
            continue;
          }
          final leitura = _tentarLer(item.cast<String, dynamic>());
          if (leitura == null) {
            // Órfão de tipo/formato desconhecido: guarda tal e qual.
            _desconhecidos.add(item);
            continue;
          }
          final (registro, normalizou) = leitura;
          if (normalizou) limparGravado = true;
          final existente = _registros[registro.chave];
          if (existente == null) {
            _registros[registro.chave] = registro;
          } else {
            // Duplicado gravado: funde sem perder marca nenhuma.
            _registros[registro.chave] = _fundir(existente, registro);
            limparGravado = true;
          }
        }
        // Registro vazio não se guarda.
        final antes = _registros.length;
        _registros.removeWhere((_, registro) => registro.vazio);
        if (_registros.length != antes) limparGravado = true;
      }
    }

    _carregado = true;
    if (limparGravado) {
      // A leitura normalizou/fundiu/apagou vazios: regrava limpo
      // (pela fila, como qualquer save) para o aparelho não ficar
      // com o formato sujo. JSON corrompido não entra aqui: a
      // chave principal fica intacta até uma alteração real.
      await _enfileirarSave();
    }
    _notificar();
  }

  RegistroColecao _fundir(RegistroColecao a, RegistroColecao b) {
    final favorito = a.favorito || b.favorito;
    final lido = a.lido || b.lido;
    return a._copiar(
      favorito: favorito,
      lido: lido,
      favoritoEm: favorito
          ? _maisAntiga(
              a.favorito ? a.favoritoEm : null,
              b.favorito ? b.favoritoEm : null,
            )
          : null,
      limparFavoritoEm: !favorito,
      lidoEm: lido
          ? _maisAntiga(a.lido ? a.lidoEm : null, b.lido ? b.lidoEm : null)
          : null,
      limparLidoEm: !lido,
      atualizadoEm: _maisRecente(a.atualizadoEm, b.atualizadoEm),
      extras: Map.unmodifiable({...a.extras, ...b.extras}),
    );
  }

  // --- Consulta ----------------------------------------------------------

  /// Todos os registros, do alterado mais recentemente para o mais
  /// antigo. Órfãos (id sem catálogo) entram na mesma.
  List<RegistroColecao> get registros {
    final lista = _registros.values.toList()
      ..sort((a, b) {
        final porData = b.atualizadoEm.compareTo(a.atualizadoEm);
        return porData != 0 ? porData : a.chave.compareTo(b.chave);
      });
    return List.unmodifiable(lista);
  }

  List<RegistroColecao> get favoritos =>
      List.unmodifiable(registros.where((r) => r.favorito));

  List<RegistroColecao> get lidos =>
      List.unmodifiable(registros.where((r) => r.lido));

  List<RegistroColecao> doTipo(TipoColecao tipo) =>
      List.unmodifiable(registros.where((r) => r.tipo == tipo));

  int get quantidade => _registros.length;

  RegistroColecao? registro(TipoColecao tipo, String id) =>
      _registros['${tipo.codigo}:${id.trim()}'];

  bool ehFavorito(TipoColecao tipo, String id) =>
      registro(tipo, id)?.favorito ?? false;

  bool foiLido(TipoColecao tipo, String id) =>
      registro(tipo, id)?.lido ?? false;

  // --- Alterações --------------------------------------------------------
  //
  // Cada alteração aplica em memória e notifica de imediato, e a
  // Future devolvida completa quando o save correspondente (na
  // fila serializada) termina — ou lança se a gravação falhar.
  // Alteração que não muda nada não notifica nem grava.

  /// Marca/desmarca favorito. Devolve o estado resultante.
  /// Desmarcar o favorito de um registro não lido apaga o registro.
  Future<bool> definirFavorito(TipoColecao tipo, String id, bool favorito) =>
      _alterar(tipo, id, (atual, agora) {
        if ((atual?.favorito ?? false) == favorito) return atual;
        if (atual == null) {
          return RegistroColecao(
            tipo: tipo,
            id: id.trim(),
            favorito: true,
            favoritoEm: agora,
            atualizadoEm: agora,
          );
        }
        return atual._copiar(
          favorito: favorito,
          favoritoEm: favorito ? agora : null,
          limparFavoritoEm: !favorito,
          atualizadoEm: agora,
        );
      }).then((registro) => registro?.favorito ?? false);

  /// Alterna o favorito. Devolve o estado resultante.
  Future<bool> alternarFavorito(TipoColecao tipo, String id) =>
      _alterar(tipo, id, (atual, agora) {
        final favorito = !(atual?.favorito ?? false);
        if (atual == null) {
          return RegistroColecao(
            tipo: tipo,
            id: id.trim(),
            favorito: true,
            favoritoEm: agora,
            atualizadoEm: agora,
          );
        }
        return atual._copiar(
          favorito: favorito,
          favoritoEm: favorito ? agora : null,
          limparFavoritoEm: !favorito,
          atualizadoEm: agora,
        );
      }).then((registro) => registro?.favorito ?? false);

  /// Marca/desmarca lido. Devolve o estado resultante.
  /// Desmarcar o lido de um registro não favorito apaga o registro.
  Future<bool> definirLido(TipoColecao tipo, String id, bool lido) =>
      _alterar(tipo, id, (atual, agora) {
        if ((atual?.lido ?? false) == lido) return atual;
        if (atual == null) {
          return RegistroColecao(
            tipo: tipo,
            id: id.trim(),
            lido: true,
            lidoEm: agora,
            atualizadoEm: agora,
          );
        }
        return atual._copiar(
          lido: lido,
          lidoEm: lido ? agora : null,
          limparLidoEm: !lido,
          atualizadoEm: agora,
        );
      }).then((registro) => registro?.lido ?? false);

  /// Alterna o lido. Devolve o estado resultante.
  Future<bool> alternarLido(TipoColecao tipo, String id) =>
      _alterar(tipo, id, (atual, agora) {
        final lido = !(atual?.lido ?? false);
        if (atual == null) {
          return RegistroColecao(
            tipo: tipo,
            id: id.trim(),
            lido: true,
            lidoEm: agora,
            atualizadoEm: agora,
          );
        }
        return atual._copiar(
          lido: lido,
          lidoEm: lido ? agora : null,
          limparLidoEm: !lido,
          atualizadoEm: agora,
        );
      }).then((registro) => registro?.lido ?? false);

  /// Apaga o registro (favorito e lido). True se existia.
  Future<bool> remover(TipoColecao tipo, String id) async {
    _exigirId(id);
    await carregar();
    var existia = false;
    final save = await _comTrava<Future<void>?>(() {
      existia = _registros.remove('${tipo.codigo}:${id.trim()}') != null;
      if (!existia) return null;
      _notificar();
      return _enfileirarSave();
    });
    await save;
    return existia;
  }

  /// Apaga a coleção inteira, incluindo entradas desconhecidas
  /// preservadas. A cópia de JSON corrompido, se existir, fica.
  /// True se havia alguma coisa para apagar.
  Future<bool> limpar() async {
    await carregar();
    var havia = false;
    final save = await _comTrava<Future<void>?>(() {
      havia = _registros.isNotEmpty || _desconhecidos.isNotEmpty;
      if (!havia) return null;
      _registros.clear();
      _desconhecidos = [];
      _notificar();
      return _enfileirarSave();
    });
    await save;
    return havia;
  }

  /// Aplica [acao] ao registro (null = ainda não existe). Registro
  /// que fica vazio é apagado. Sem mudança, não notifica nem grava.
  Future<RegistroColecao?> _alterar(
    TipoColecao tipo,
    String id,
    RegistroColecao? Function(RegistroColecao? atual, DateTime agora) acao,
  ) async {
    _exigirId(id);
    await carregar();
    RegistroColecao? resultado;
    final save = await _comTrava<Future<void>?>(() {
      final chaveRegistro = '${tipo.codigo}:${id.trim()}';
      final atual = _registros[chaveRegistro];
      var novo = acao(atual, _agora());
      if (novo != null && novo.vazio) novo = null;
      resultado = novo;
      if (novo == atual) return null;
      if (novo == null) {
        _registros.remove(chaveRegistro);
      } else {
        _registros[chaveRegistro] = novo;
      }
      _notificar();
      return _enfileirarSave();
    });
    await save;
    return resultado;
  }

  void _exigirId(String id) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'id da coleção não pode ser vazio');
    }
  }

  // --- Fila de saves e trava ---------------------------------------------

  String _codificar() => jsonEncode([
    for (final registro in registros) registro.toJson(),
    ..._desconhecidos,
  ]);

  /// Enfileira um save com o retrato atual da coleção. O retrato é
  /// tirado já, para cada gravação corresponder à sua alteração,
  /// mesmo que outra alteração aconteça enquanto espera na fila.
  Future<void> _enfileirarSave() => _enfileirarEscrita(chave, _codificar());

  Future<void> _enfileirarEscrita(String chaveEscrita, String valor) {
    final tarefa = _filaSaves.then((_) => _gravar(chaveEscrita, valor));
    // A fila continua mesmo se esta gravação falhar; o erro vai
    // para quem pediu, na [tarefa] devolvida.
    _filaSaves = tarefa.catchError((_) {});
    return tarefa;
  }

  Future<T> _comTrava<T>(FutureOr<T> Function() acao) {
    final resultado = _trava.then((_) => acao());
    _trava = resultado.then((_) {}, onError: (_, _) {});
    return resultado;
  }

  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
