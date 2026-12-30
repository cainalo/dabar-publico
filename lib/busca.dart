/// Busca unificada do Verbum Logos Dabar: um índice só para
/// Conteúdo, Bíblia, Orações e Santos, sem interface — quem
/// mostra é a tela; aqui mora só a lógica pura, testável sem
/// widgets (test/busca_test.dart).
///
/// Como funciona:
/// - Todo item vira um [DocumentoBusca] (título, título
///   alternativo, subtítulo, corpo, tags e apelidos), com os
///   campos já normalizados por [normalizarBusca] (sem acento,
///   sem pontuação, minúsculas). Tags e apelidos são internos
///   de ranking: nunca aparecem em card nem em tela — a regra
///   do Conteúdo (tags só no filtro/pesquisa) vale aqui também.
/// - O índice é preguiçoso: [IndiceBusca] nasce vazio e só
///   monta os documentos no primeiro uso ([IndiceBusca.buscar],
///   [IndiceBusca.documentos] ou [IndiceBusca.aquecer]).
///   [IndiceBusca.aquecerAssincrono] monta em fatias, cedendo
///   a vez entre elas, para a tela adiantar a montagem sem
///   travar um quadro (a Bíblia inteira são ~35 mil versículos).
/// - Consulta com várias palavras é AND: cada palavra precisa
///   aparecer em algum campo do documento. Ranking por palavra:
///   título > apelido > tag > corpo (palavra exata vale mais
///   que começo de palavra, que vale mais que pedaço solto),
///   com bônus para a frase inteira e para o título exato.
/// - Conteúdo entra em português E espanhol (título, legenda,
///   aprofundamento, citação, referência e fontes dos dois
///   idiomas); Bíblia entra versículo a versículo em português,
///   com o nome espanhol do livro como apelido; Orações entram
///   em português e latim, com o nome espanhol como apelido;
///   Santos fundem a base e os completos pelo nome normalizado
///   (um documento por santo, corpo dos dois lados), com o
///   nome espanhol gerado como apelido.
/// - Consulta que é só uma referência bíblica ("Lucas 1,5",
///   "Lc 1,5-7", "Juan 3,16", "Salmo 23") é detectada e
///   resolvida por [Biblia.resolver] — apelido espanhol do
///   livro traduzido antes — e os versículos vêm pinados no
///   topo do grupo Bíblia, substituindo a busca textual nela.
library;

import 'dart:collection';

import 'biblia.dart';
import 'conteudo_carrosseis.dart';
import 'estudo_eucaristia.dart';
import 'oracoes.dart';
import 'santos_base.dart';
import 'santos_completos.dart';

/// Grupo de um documento/resultado, na ordem de exibição.
enum GrupoBusca { conteudo, biblia, estudo, oracoes, santos }

extension GrupoBuscaRotulo on GrupoBusca {
  String get rotulo => switch (this) {
    GrupoBusca.conteudo => 'Conteúdo',
    GrupoBusca.biblia => 'Bíblia',
    GrupoBusca.estudo => 'Estudo',
    GrupoBusca.oracoes => 'Orações',
    GrupoBusca.santos => 'Santos',
  };

  String get rotuloEs => switch (this) {
    GrupoBusca.conteudo => 'Contenido',
    GrupoBusca.biblia => 'Biblia',
    GrupoBusca.estudo => 'Estudio',
    GrupoBusca.oracoes => 'Oraciones',
    GrupoBusca.santos => 'Santos',
  };
}

/// Campo onde a consulta casou, do que mais pesa para o que
/// menos pesa no ranking.
enum CampoBusca { titulo, apelido, tag, corpo }

/// Grupos de letras pré-compostas que viram a mesma letra sem
/// acento (a chave é a forma normalizada; ç→c, ñ→n, æ→ae...).
const _gruposAcento = <String, String>{
  'a': 'àáâãäåāăąǎȁȃạảấầẩẫậắằẳẵặª',
  'ae': 'æ',
  'c': 'çćĉċč',
  'd': 'ďđð',
  'e': 'èéêëēĕėęěȅȇẹẻẽếềểễệ',
  'f': 'ƒ',
  'g': 'ĝğġģ',
  'h': 'ĥħ',
  'i': 'ìíîïĩīĭįıǐȉȋịỉ',
  'ij': 'ĳ',
  'j': 'ĵ',
  'k': 'ķĸ',
  'l': 'ĺļľŀł',
  'n': 'ñńņňŉŋ',
  'o': 'òóôõöøōŏőǒȍȏọỏốồổỗộớờởỡợơº',
  'oe': 'œ',
  'r': 'ŕŗřȑȓ',
  's': 'śŝşšșſ',
  'ss': 'ß',
  't': 'ţťŧț',
  'th': 'þ',
  'u': 'ùúûüũūŭůűųǔȕȗụủứừửữựư',
  'y': 'ýÿŷỳỵỷỹ',
  'z': 'źżž',
  'ff': 'ﬀ',
  'fi': 'ﬁ',
  'fl': 'ﬂ',
  'ffi': 'ﬃ',
  'ffl': 'ﬄ',
  'st': 'ﬅﬆ',
  '0': '⁰₀',
  '1': '¹₁',
  '2': '²₂',
  '3': '³₃',
  '4': '⁴₄',
  '5': '⁵₅',
  '6': '⁶₆',
  '7': '⁷₇',
  '8': '⁸₈',
  '9': '⁹₉',
};

final _mapaAcentos = <int, String>{
  for (final grupo in _gruposAcento.entries)
    for (final rune in grupo.value.runes) rune: grupo.key,
};

/// Marca combinante (forma decomposta/NFD): some na
/// normalização, para "É" decomposto (E + acento combinante)
/// casar com "e" igual ao pré-composto.
bool _ehCombinante(int rune) =>
    (rune >= 0x0300 && rune <= 0x036F) ||
    (rune >= 0x1AB0 && rune <= 0x1AFF) ||
    (rune >= 0x1DC0 && rune <= 0x1DFF) ||
    (rune >= 0x20D0 && rune <= 0x20FF) ||
    (rune >= 0xFE20 && rune <= 0xFE2F);

/// Normalização reforçada para busca: minúsculas, sem acentos
/// (pré-compostos e combinantes NFD), ç→c, ñ→n, ligaduras
/// abertas (æ→ae, ß→ss), pontuação e qualquer símbolo viram
/// espaço, espaços repetidos colapsam. Sobra só [a-z0-9 ].
///
/// "São João, evangelista!" → "sao joao evangelista";
/// "Lucas 1,5" → "lucas 1 5"; "d'Ávila" → "d avila".
String normalizarBusca(String texto) {
  final buffer = StringBuffer();
  var ultimoEspaco = true; // também corta o espaço inicial
  for (final rune in texto.toLowerCase().runes) {
    if (_ehCombinante(rune)) continue;
    final String? letra;
    if ((rune >= 0x61 && rune <= 0x7A) || (rune >= 0x30 && rune <= 0x39)) {
      letra = String.fromCharCode(rune);
    } else {
      letra = _mapaAcentos[rune];
    }
    if (letra == null) {
      if (!ultimoEspaco) {
        buffer.write(' ');
        ultimoEspaco = true;
      }
    } else {
      buffer.write(letra);
      ultimoEspaco = false;
    }
  }
  final resultado = buffer.toString();
  return resultado.endsWith(' ')
      ? resultado.substring(0, resultado.length - 1)
      : resultado;
}

/// Palavras da consulta já normalizadas, na ordem digitada.
List<String> tokensBusca(String consulta) {
  final normalizada = normalizarBusca(consulta);
  return normalizada.isEmpty ? const [] : normalizada.split(' ');
}

/// Campo normalizado com espaço nas pontas, para o casamento
/// distinguir palavra exata (" paz "), começo de palavra
/// (" paz") e pedaço solto ("paz") com um `contains` só.
String _comEspacos(String normalizado) =>
    normalizado.isEmpty ? '' : ' $normalizado ';

/// Item unificado do índice, venha de onde vier. Os campos de
/// exibição ([titulo], [subtitulo], [corpo]) são texto puro
/// para a tela; [tags] e [apelidos] são internos de ranking e
/// nunca devem ser exibidos. O objeto de origem fica no campo
/// do seu grupo ([publicacao], [versiculo], [oracao], [santo]
/// e/ou [santoCompleto]) para a tela abrir a página certa sem
/// procurar de novo.
class DocumentoBusca {
  DocumentoBusca({
    required this.id,
    required this.grupo,
    required this.titulo,
    this.tituloAlternativo = '',
    this.subtitulo = '',
    this.corpo = '',
    List<String> tags = const [],
    List<String> apelidos = const [],
    this.data = '',
    this.publicacao,
    this.versiculo,
    this.oracao,
    this.santo,
    this.santoCompleto,
    this.etapaEstudo,
  }) : tags = List.unmodifiable(tags),
       apelidos = List.unmodifiable(apelidos),
       _tituloNorm = _comEspacos(normalizarBusca('$titulo $tituloAlternativo')),
       _apelidoNorm = _comEspacos(normalizarBusca(apelidos.join(' '))),
       _tagNorm = _comEspacos(normalizarBusca(tags.join(' '))),
       _corpoNorm = _comEspacos(normalizarBusca(corpo));

  /// Construtor interno com os campos normalizados já prontos:
  /// o índice compartilha o apelido normalizado do livro entre
  /// os milhares de versículos dele e soma a seção do Conteúdo
  /// às tags de ranking sem expor a seção como tag. As listas
  /// recebidas são usadas como estão (devem ser imutáveis).
  DocumentoBusca._pronto({
    required this.id,
    required this.grupo,
    required this.titulo,
    this.tituloAlternativo = '',
    this.subtitulo = '',
    this.corpo = '',
    this.tags = const [],
    this.apelidos = const [],
    this.data = '',
    this.publicacao,
    this.versiculo,
    this.oracao,
    this.santo,
    this.santoCompleto,
    required this._tituloNorm,
    required this._apelidoNorm,
    required this._tagNorm,
    required this._corpoNorm,
  }) : etapaEstudo = null;

  /// Chave estável e única no índice: `conteudo:<id>`,
  /// `biblia:<código|capítulo|versículo>`, `oracao:<id>`,
  /// `santo:<nome normalizado com hífens>`.
  final String id;
  final GrupoBusca grupo;

  /// Título de exibição (português; na Bíblia, a referência
  /// "Lucas 1,5"; no santo, o nome tradicional português).
  final String titulo;

  /// Título no outro idioma, quando existe (espanhol no
  /// Conteúdo, latim nas Orações). Também casa como título.
  final String tituloAlternativo;

  /// Linha secundária de exibição (seção, livro, título em
  /// latim, grau/local do santo). Não entra no ranking.
  final String subtitulo;

  /// Texto inteiro pesquisável, como escrito (a tela usa para
  /// o trecho do resultado; não é para mostrar inteiro).
  final String corpo;

  /// Tags internas de ranking (só o Conteúdo tem). Nunca exibir.
  final List<String> tags;

  /// Nomes alternativos de ranking (nome espanhol do livro, da
  /// oração e do santo). Nunca exibir.
  final List<String> apelidos;

  /// Data quando faz sentido: publicação "AAAA-MM-DD", santo
  /// "mes-dia"/"movel"; vazio nos demais.
  final String data;

  final PublicacaoInstagram? publicacao;
  final Versiculo? versiculo;
  final Oracao? oracao;
  final SantoInfo? santo;
  final SantoCompleto? santoCompleto;
  final EtapaEstudo? etapaEstudo;

  final String _tituloNorm;
  final String _apelidoNorm;
  final String _tagNorm;
  final String _corpoNorm;

  /// Posição de entrada no índice (desempate estável do
  /// ranking: Conteúdo do mais novo para o mais antigo, Bíblia
  /// na ordem canônica, Orações e Santos na ordem das listas).
  int _ordem = 0;

  String get tituloNormalizado => _tituloNorm.trim();
  String get apelidoNormalizado => _apelidoNorm.trim();
  String get tagNormalizada => _tagNorm.trim();
  String get corpoNormalizado => _corpoNorm.trim();

  @override
  bool operator ==(Object other) =>
      other is DocumentoBusca && other.grupo == grupo && other.id == id;

  @override
  int get hashCode => Object.hash(grupo, id);

  @override
  String toString() => 'DocumentoBusca($id, "$titulo")';
}

/// Um acerto da busca, já pontuado e com o trecho para a tela.
class ResultadoBusca {
  const ResultadoBusca({
    required this.documento,
    required this.pontuacao,
    required this.campos,
    required this.trecho,
    this.ehReferencia = false,
  });

  final DocumentoBusca documento;

  /// Maior é melhor. Referência bíblica pinada pontua acima de
  /// qualquer acerto textual.
  final int pontuacao;

  /// Campos onde alguma palavra da consulta casou.
  final Set<CampoBusca> campos;

  /// Trecho do corpo em volta do primeiro acerto (ou o começo
  /// do corpo, quando o acerto foi só no título/tag/apelido).
  final String trecho;

  /// Verdadeiro quando veio da referência bíblica detectada,
  /// não da busca textual.
  final bool ehReferencia;

  GrupoBusca get grupo => documento.grupo;
  String get titulo => documento.titulo;

  @override
  String toString() =>
      'ResultadoBusca(${documento.id}, $pontuacao'
      '${ehReferencia ? ', referência' : ''})';
}

/// Resposta completa de uma consulta: resultados por grupo
/// (com teto), totais antes do teto, lista geral ordenada e,
/// quando a consulta é uma referência, os versículos dela.
class RespostaBusca {
  const RespostaBusca({
    required this.consulta,
    required this.tokens,
    required this.porGrupo,
    required this.totaisPorGrupo,
    required this.resultados,
    required this.versiculosReferencia,
  });

  /// Consulta como digitada.
  final String consulta;

  /// Palavras efetivamente procuradas (normalizadas, sem
  /// repetição; letra solta de uma letra só é descartada
  /// quando há outras palavras, para "o Senhor é meu pastor"
  /// não exigir o "o" e o "é" de cada documento).
  final List<String> tokens;

  /// Resultados exibíveis por grupo, já com o teto aplicado.
  /// Todos os grupos estão presentes, mesmo vazios.
  final Map<GrupoBusca, List<ResultadoBusca>> porGrupo;

  /// Total de acertos por grupo antes do teto.
  final Map<GrupoBusca, int> totaisPorGrupo;

  /// Os mesmos resultados de [porGrupo] numa lista só,
  /// ordenada por pontuação (referência pinada primeiro).
  final List<ResultadoBusca> resultados;

  /// Versículos da referência detectada, inteiros e na ordem
  /// (sem teto: um capítulo inteiro vem inteiro aqui, para a
  /// tela abrir a leitura; em [porGrupo] eles respeitam o
  /// teto). Vazio quando a consulta não é uma referência.
  final List<Versiculo> versiculosReferencia;

  bool get referenciaDetectada => versiculosReferencia.isNotEmpty;
  bool get vazia => resultados.isEmpty;
  int get totalEncontrado =>
      totaisPorGrupo.values.fold(0, (soma, total) => soma + total);
  int get totalExibido => resultados.length;

  List<ResultadoBusca> grupo(GrupoBusca grupo) => porGrupo[grupo] ?? const [];
}

/// Nome espanhol de cada livro (apelido dos versículos dele).
/// Nome que normaliza igual ao português (Génesis→genesis,
/// como Gênesis) fica mesmo assim: é o nome que a pessoa em
/// espanhol reconhece, e o casamento é o mesmo.
const _nomesEspanholLivro = <String, List<String>>{
  'GEN': ['Génesis'],
  'EXO': ['Éxodo'],
  'LEV': ['Levítico'],
  'NUM': ['Números'],
  'DEU': ['Deuteronomio'],
  'JOS': ['Josué'],
  'JDG': ['Jueces'],
  'RUT': ['Rut'],
  '1SA': ['1 Samuel'],
  '2SA': ['2 Samuel'],
  '1KI': ['1 Reyes'],
  '2KI': ['2 Reyes'],
  '1CH': ['1 Crónicas'],
  '2CH': ['2 Crónicas'],
  'EZR': ['Esdras'],
  'NEH': ['Nehemías'],
  'TOB': ['Tobías'],
  'JDT': ['Judit'],
  'ESG': ['Ester'],
  '1MA': ['1 Macabeos'],
  '2MA': ['2 Macabeos'],
  'JOB': ['Job'],
  'PSA': ['Salmos', 'Salmo'],
  'PRO': ['Proverbios'],
  'ECC': ['Eclesiastés'],
  'SNG': ['Cantar de los Cantares', 'Cántico de los Cánticos'],
  'WIS': ['Sabiduría'],
  'SIR': ['Eclesiástico', 'Sirácida'],
  'ISA': ['Isaías'],
  'JER': ['Jeremías'],
  'LAM': ['Lamentaciones'],
  'BAR': ['Baruc'],
  'EZK': ['Ezequiel'],
  'DAG': ['Daniel'],
  'HOS': ['Oseas'],
  'JOL': ['Joel'],
  'AMO': ['Amós'],
  'OBA': ['Abdías'],
  'JON': ['Jonás'],
  'MIC': ['Miqueas'],
  'NAM': ['Nahúm'],
  'HAB': ['Habacuc'],
  'ZEP': ['Sofonías'],
  'HAG': ['Ageo'],
  'ZEC': ['Zacarías'],
  'MAL': ['Malaquías'],
  'MAT': ['Mateo'],
  'MRK': ['Marcos'],
  'LUK': ['Lucas'],
  'JHN': ['Juan'],
  'ACT': ['Hechos de los Apóstolos', 'Hechos'],
  'ROM': ['Romanos'],
  '1CO': ['1 Corintios'],
  '2CO': ['2 Corintios'],
  'GAL': ['Gálatas'],
  'EPH': ['Efesios'],
  'PHP': ['Filipenses'],
  'COL': ['Colosenses'],
  '1TH': ['1 Tesalonicenses'],
  '2TH': ['2 Tesalonicenses'],
  '1TI': ['1 Timoteo'],
  '2TI': ['2 Timoteo'],
  'TIT': ['Tito'],
  'PHM': ['Filemón'],
  'HEB': ['Hebreos'],
  'JAS': ['Santiago'],
  '1PE': ['1 Pedro'],
  '2PE': ['2 Pedro'],
  '1JN': ['1 Juan'],
  '2JN': ['2 Juan'],
  '3JN': ['3 Juan'],
  'JUD': ['Judas'],
  'REV': ['Apocalipsis'],
};

/// Apelido de livro (espanhol, e variante portuguesa comum)
/// → nome português, para traduzir a referência antes de
/// [Biblia.resolver]. Chave já normalizada. Nome espanhol que
/// normaliza igual ao português (genesis, lucas, marcos...)
/// não precisa entrar: o resolver já casa pelo nome. Aqui
/// ficam os que diferem e as abreviaturas espanholas.
const _apelidosLivroParaPortugues = <String, String>{
  'jueces': 'Juízes',
  'jue': 'Juízes',
  'rut': 'Rute',
  '1 reyes': '1 Reis',
  '2 reyes': '2 Reis',
  '1 re': '1 Reis',
  '2 re': '2 Reis',
  '1 sam': '1 Samuel',
  '2 sam': '2 Samuel',
  '1 cron': '1 Crônicas',
  '2 cron': '2 Crônicas',
  'nehemias': 'Neemias',
  'neh': 'Neemias',
  'judit': 'Judite',
  'jdt': 'Judite',
  '1 macabeos': '1 Macabeus',
  '2 macabeos': '2 Macabeus',
  '1 mac': '1 Macabeus',
  '2 mac': '2 Macabeus',
  'job': 'Jó',
  'salmo': 'Salmos',
  'sal': 'Salmos',
  'cantar de los cantares': 'Cântico dos Cânticos',
  'cantico de los cantares': 'Cântico dos Cânticos',
  'cantares': 'Cântico dos Cânticos',
  'cant': 'Cântico dos Cânticos',
  'sabiduria': 'Sabedoria',
  'sab': 'Sabedoria',
  'siracida': 'Eclesiástico',
  'lev': 'Levítico',
  'num': 'Números',
  'jos': 'Josué',
  'esd': 'Esdras',
  'tob': 'Tobias',
  'prov': 'Provérbios',
  'jer': 'Jeremias',
  'lamentaciones': 'Lamentações',
  'lam': 'Lamentações',
  'bar': 'Baruc',
  'dan': 'Daniel',
  'oseas': 'Oseias',
  'abd': 'Abdias',
  'nahum': 'Naum',
  'nah': 'Naum',
  'sof': 'Sofonias',
  'ageo': 'Ageu',
  'zac': 'Zacarias',
  'mal': 'Malaquias',
  'mateo': 'Mateus',
  'juan': 'João',
  'jn': 'João',
  'hechos': 'Atos dos Apóstolos',
  'hechos de los apostoles': 'Atos dos Apóstolos',
  'hch': 'Atos dos Apóstolos',
  'atos': 'Atos dos Apóstolos',
  'rom': 'Romanos',
  '1 cor': '1 Coríntios',
  '2 cor': '2 Coríntios',
  'gal': 'Gálatas',
  'colosenses': 'Colossenses',
  'col': 'Colossenses',
  'tesalonicenses': 'Tessalonicenses',
  '1 tesalonicenses': '1 Tessalonicenses',
  '2 tesalonicenses': '2 Tessalonicenses',
  '1 tes': '1 Tessalonicenses',
  '2 tes': '2 Tessalonicenses',
  '1 tim': '1 Timóteo',
  '2 tim': '2 Timóteo',
  'tit': 'Tito',
  'flm': 'Filêmon',
  'flp': 'Filipenses',
  'hebreos': 'Hebreus',
  'heb': 'Hebreus',
  'santiago': 'Tiago',
  'sant': 'Tiago',
  'stgo': 'Tiago',
  '1 pe': '1 Pedro',
  '2 pe': '2 Pedro',
  '1 juan': '1 João',
  '2 juan': '2 João',
  '3 juan': '3 João',
  '1 jn': '1 João',
  '2 jn': '2 João',
  '3 jn': '3 João',
  'jud': 'Judas',
  'apocalipsis': 'Apocalipse',
  'apoc': 'Apocalipse',
};

/// Nome espanhol das orações conhecidas, por id (apelido).
/// Oração nova sem entrada aqui entra só em português/latim
/// até ganhar o apelido — nada quebra.
const _apelidosOracaoEspanhol = <String, List<String>>{
  'sinal-da-cruz': ['Señal de la cruz'],
  'pai-nosso': ['Padre Nuestro'],
  'ave-maria': ['Ave María', 'Dios te salve, María'],
  'gloria': ['Gloria al Padre'],
  'credo': ['Credo', 'Símbolo de los Apóstoles'],
  'salve-rainha': ['Salve, Reina', 'Dios te salve, Reina'],
  'anjo-de-deus': ['Ángel de Dios', 'Ángel de la guarda'],
  'vinde-espirito-santo': ['Ven, Espíritu Santo'],
  'alma-de-cristo': ['Alma de Cristo'],
  'lembrai-vos': ['Acordaos'],
  'ato-de-contricao': ['Acto de contrición'],
  'oh-meu-jesus': ['Oh, Jesús mío'],
  'imaculada': ['Inmaculada del Espíritu Santo'],
  'providencia-santissima': ['Providencia Santísima'],
  'angelus': ['Ángelus', 'El Ángel del Señor'],
  'regina-caeli': ['Reina del cielo'],
  'oferecimento-do-dia': ['Ofrecimiento del día'],
  'hora-da-misericordia': ['Hora de la Misericordia'],
  'exame-da-noite': ['Examen de la noche', 'Examen de conciencia'],
  'sao-miguel-arcanjo': ['Oración a San Miguel Arcángel'],
  'a-vossa-protecao': ['Bajo tu amparo'],
  'magnificat': ['Magníficat', 'Cántico de María'],
  'benedictus': ['Cántico de Zacarías'],
  'nunc-dimittis': ['Cántico de Simeón'],
  'veni-creator-spiritus': ['Ven, Espíritu Creador'],
  'te-deum': ['A ti, oh Dios, te alabamos'],
};

/// Troca palavra a palavra (português normalizado → espanhol
/// normalizado) para gerar o apelido espanhol do nome do
/// santo: "sao joao da cruz" → "san juan de la cruz". Nome
/// que já normaliza igual nos dois idiomas (Santa Rita,
/// São Jorge→san jorge) sai certo sem troca nenhuma além do
/// São→San. Valor vazio apaga a palavra (Bem-aventurado→Beato).
const _trocasNomeSanto = <String, String>{
  'sao': 'san',
  'santo': 'san',
  'sant': 'santa',
  'e': 'y',
  'os': 'los',
  'do': 'del',
  'da': 'de la',
  'dos': 'de los',
  'das': 'de las',
  'bem': 'beato',
  'aventurado': '',
  'joao': 'juan',
  'paulo': 'pablo',
  'estevao': 'esteban',
  'agostinho': 'agustin',
  'davi': 'david',
  'mae': 'madre',
  'deus': 'dios',
  'senhor': 'senor',
  'nossa': 'nuestra',
  'senhora': 'senora',
  'teresinha': 'teresita',
  'menino': 'nino',
  'primeiro': 'primer',
  'primeira': 'primera',
  'conversao': 'conversion',
  'apresentacao': 'presentacion',
  'anunciacao': 'anunciacion',
  'assuncao': 'asuncion',
  'conceicao': 'concepcion',
  'imaculada': 'inmaculada',
  'natividade': 'natividad',
  'visitacao': 'visitacion',
  'transfiguracao': 'transfiguracion',
  'exaltacao': 'exaltacion',
  'comemoracao': 'conmemoracion',
  'dedicacao': 'dedicacion',
  'santissimo': 'santisimo',
  'nome': 'nombre',
  'natal': 'navidad',
  'operario': 'obrero',
  'lourenco': 'lorenzo',
  'inacio': 'ignacio',
  'xavier': 'javier',
  'mateus': 'mateo',
  'bartolomeu': 'bartolome',
  'benedito': 'benito',
  'bento': 'benito',
  'luzia': 'lucia',
  'sebastiao': 'sebastian',
  'cassia': 'casia',
  'andre': 'andres',
  'filipe': 'felipe',
  'tome': 'tomas',
  'barnabe': 'bernabe',
  'nicolau': 'nicolas',
  'ambrosio': 'ambrosio',
  'atanasio': 'atanasio',
  'catarina': 'catalina',
  'ireneu': 'ireneo',
  'boaventura': 'buenaventura',
  'afonso': 'alfonso',
  'domingos': 'domingo',
  'gusmao': 'guzman',
  'martinho': 'martin',
  'jeronimo': 'jeronimo',
  'madalena': 'magdalena',
  'joaquim': 'joaquin',
  'raimundo': 'ramon',
  'batista': 'bautista',
  'arcanjo': 'arcangel',
  'anjo': 'angel',
  'anjos': 'angeles',
  'virgem': 'virgen',
  'viuva': 'viuda',
  'confessor': 'confesor',
  'doutor': 'doctor',
  'abade': 'abad',
  'bispo': 'obispo',
  'frei': 'fray',
  'irma': 'hermana',
  'irmao': 'hermano',
  'igreja': 'iglesia',
  'coracao': 'corazon',
  'rei': 'rey',
  'rainha': 'reina',
  'apostolo': 'apostol',
  'apostolos': 'apostoles',
  'carmo': 'carmen',
  'gracas': 'gracias',
  'dores': 'dolores',
  'fieis': 'fieles',
  'defuntos': 'difuntos',
  'latrao': 'letran',
  'padroeira': 'patrona',
  'companheiros': 'companeros',
  'presbiteros': 'presbiteros',
  'leigo': 'laico',
  'simao': 'simon',
  'galvao': 'galvao',
  'alcantara': 'alcantara',
  'metodio': 'metodio',
  'felicidade': 'felicidad',
  'agueda': 'agueda',
  'damiao': 'damian',
  'valburga': 'walburga',
  'alexandre': 'alejandro',
  'romao': 'roman',
  'eremita': 'ermitano',
  'sete': 'siete',
  'nissa': 'nisa',
  'bras': 'blas',
};

/// Apelidos espanhóis que a troca palavra a palavra não
/// alcança (nome muda de forma), pela chave do nome
/// português normalizado.
const _apelidosSantoEspanhol = <String, List<String>>{
  'sao francisco de assis': ['San Francisco de Asís'],
  'santa clara de assis': ['Santa Clara de Asís'],
  'santa teresinha do menino jesus': [
    'Santa Teresita del Niño Jesús',
    'Santa Teresa del Niño Jesús',
    'Santa Teresa de Lisieux',
  ],
  'sao basilio magno': ['San Basilio el Grande'],
  'santo antao abade': ['San Antonio Abad'],
  'sao tome apostolo': ['Santo Tomás, apóstol'],
  'sao tiago apostolo': ['Santiago, apóstol', 'Santiago el Mayor'],
  'sao filipe e sao tiago': ['San Felipe y Santiago'],
  'santo adriano de cantuaria': ['San Adriano de Canterbury'],
  'sao joao cancio': ['San Juan Cancio', 'San Juan de Kety'],
};

/// Apelidos espanhóis de um santo: os específicos, mais o
/// gerado pela troca palavra a palavra quando difere do nome
/// português normalizado. O arroba do perfil completo também
/// entra, para achar pelo @.
List<String> _apelidosDoSanto(String nome, SantoCompleto? completo) {
  final normalizado = normalizarBusca(nome);
  final apelidos = <String>[...?_apelidosSantoEspanhol[normalizado]];
  final gerado = normalizado
      .split(' ')
      .map((palavra) => _trocasNomeSanto[palavra] ?? palavra)
      .where((palavra) => palavra.isNotEmpty)
      .join(' ');
  if (gerado.isNotEmpty && gerado != normalizado) {
    // Apelido interno de ranking; maiúscula inicial só para
    // não parecer erro se alguém depurar a lista.
    apelidos.add('${gerado[0].toUpperCase()}${gerado.substring(1)}');
  }
  final arroba = completo?.arroba.replaceAll('@', '').trim() ?? '';
  if (arroba.isNotEmpty) apelidos.add(arroba);
  return apelidos;
}

/// Junta as partes do corpo sem vazio e sem repetir a mesma
/// parte (história da base e do completo podem coincidir).
String _juntarPartes(Iterable<String> partes) {
  final vistas = <String>{};
  final limpas = <String>[];
  for (final parte in partes) {
    final limpa = parte.trim();
    if (limpa.isNotEmpty && vistas.add(limpa)) limpas.add(limpa);
  }
  return limpas.join('\n');
}

/// Pesos do ranking por palavra e campo:
/// (palavra exata, começo de palavra, pedaço solto).
const _pesosCampo = <CampoBusca, (int, int, int)>{
  CampoBusca.titulo: (100, 70, 45),
  CampoBusca.apelido: (90, 65, 40),
  CampoBusca.tag: (60, 40, 25),
  CampoBusca.corpo: (30, 18, 10),
};

/// Bônus da frase inteira por campo, e do título/apelido
/// exatamente igual à consulta.
const _bonusFrase = <CampoBusca, int>{
  CampoBusca.titulo: 150,
  CampoBusca.apelido: 120,
  CampoBusca.tag: 80,
  CampoBusca.corpo: 40,
};

/// Índice de busca preguiçoso sobre Conteúdo, Bíblia,
/// Orações e Santos.
///
/// Nasce sem montar documento nenhum. A Bíblia entra quando
/// já estiver carregada ([Biblia.carregar] é assíncrono e a
/// tela decide a hora): passe no construtor ou depois, com
/// [definirBiblia]. Sem Bíblia, os outros três grupos
/// funcionam e referência bíblica não é detectada.
///
/// As listas de fonte são injetáveis para teste; sem elas,
/// valem as listas reais do app.
class IndiceBusca {
  IndiceBusca({
    this._biblia,
    List<PublicacaoInstagram>? listaPublicacoes,
    List<Oracao>? listaOracoes,
    List<SantoInfo>? listaSantos,
    Map<String, SantoCompleto>? mapaSantosCompletos,
  }) : _publicacoes = listaPublicacoes ?? publicacoesInstagram,
       _oracoes = listaOracoes ?? oracoesConhecidas,
       _santos = listaSantos ?? santosBase,
       _santosCompletos = mapaSantosCompletos ?? santosCompletos {
    _prepararEtapas();
  }

  /// Instância compartilhada para a tela: nasce sem Bíblia;
  /// quando ela carregar, [definirBiblia] e, se quiser
  /// adiantar, [aquecerAssincrono].
  static final IndiceBusca compartilhado = IndiceBusca();

  Biblia? _biblia;
  final List<PublicacaoInstagram> _publicacoes;
  final List<Oracao> _oracoes;
  final List<SantoInfo> _santos;
  final Map<String, SantoCompleto> _santosCompletos;

  final _documentos = <DocumentoBusca>[];
  final _porId = <String, DocumentoBusca>{};
  var _etapas = <void Function()>[];
  var _proximaEtapa = 0;

  /// Verdadeiro quando todos os documentos já foram montados.
  bool get construido => _proximaEtapa >= _etapas.length;

  /// Documentos já montados, sem forçar a montagem.
  int get documentosConstruidos => _documentos.length;

  /// Todos os documentos do índice. Força a montagem inteira
  /// na primeira leitura.
  List<DocumentoBusca> get documentos {
    _garantirConstruido();
    return UnmodifiableListView(_documentos);
  }

  /// Quantos documentos há por grupo. Força a montagem.
  Map<GrupoBusca, int> get contagemPorGrupo {
    _garantirConstruido();
    final contagem = {for (final grupo in GrupoBusca.values) grupo: 0};
    for (final documento in _documentos) {
      contagem[documento.grupo] = contagem[documento.grupo]! + 1;
    }
    return contagem;
  }

  /// Troca (ou entrega pela primeira vez) a Bíblia do índice
  /// e descarta o que já estava montado: a próxima busca
  /// remonta tudo, já com os versículos.
  void definirBiblia(Biblia? biblia) {
    _biblia = biblia;
    _prepararEtapas();
  }

  /// Descarta a montagem atual; a próxima busca remonta das
  /// fontes (útil se alguma lista mudar em tempo de execução).
  void invalidar() => _prepararEtapas();

  /// Monta o índice inteiro agora, de uma vez.
  void aquecer() => _garantirConstruido();

  /// Monta o índice em fatias (Conteúdo, um livro da Bíblia
  /// por vez, Orações, Santos), cedendo a vez entre elas para
  /// não travar a interface. Buscar no meio do caminho força
  /// o restante na hora e esta montagem simplesmente termina.
  Future<void> aquecerAssincrono() async {
    while (!construido) {
      _etapas[_proximaEtapa++]();
      await Future<void>.delayed(Duration.zero);
    }
  }

  void _prepararEtapas() {
    _documentos.clear();
    _porId.clear();
    _proximaEtapa = 0;
    _etapas = [
      _montarConteudo,
      if (_biblia != null)
        for (final livro in _biblia!.livros) () => _montarLivro(livro),
      _montarEstudo,
      _montarOracoes,
      _montarSantos,
    ];
  }

  void _garantirConstruido() {
    while (!construido) {
      _etapas[_proximaEtapa++]();
    }
  }

  void _adicionar(DocumentoBusca documento) {
    documento._ordem = _documentos.length;
    _documentos.add(documento);
    _porId.putIfAbsent(documento.id, () => documento);
  }

  void _montarConteudo() {
    for (final publicacao in _publicacoes) {
      final corpo = _juntarPartes([
        publicacao.legenda,
        publicacao.legendaEs,
        publicacao.citacao,
        publicacao.citacaoEs,
        publicacao.referencia,
        publicacao.referenciaEs,
        ...publicacao.aprofundamento,
        ...publicacao.aprofundamentoEs,
        publicacao.fontes,
        publicacao.fontesEs,
      ]);
      _adicionar(
        DocumentoBusca._pronto(
          id: 'conteudo:${publicacao.id}',
          grupo: GrupoBusca.conteudo,
          titulo: publicacao.titulo,
          tituloAlternativo: publicacao.tituloEs,
          subtitulo: publicacao.secao,
          corpo: corpo,
          // Tags expostas são as da publicação; a seção (PT/ES)
          // soma só no campo de ranking, sem virar tag visível.
          tags: publicacao.tags,
          data: publicacao.data,
          publicacao: publicacao,
          tituloNorm: _comEspacos(
            normalizarBusca('${publicacao.titulo} ${publicacao.tituloEs}'),
          ),
          apelidoNorm: '',
          tagNorm: _comEspacos(
            normalizarBusca(
              '${publicacao.tags.join(' ')} '
              '${publicacao.secao} ${publicacao.secaoEs}',
            ),
          ),
          corpoNorm: _comEspacos(normalizarBusca(corpo)),
        ),
      );
    }
  }

  void _montarLivro(LivroBiblia livro) {
    final apelidos = _nomesEspanholLivro[livro.codigo] ?? const <String>[];
    // Apelido normalizado compartilhado pelos versículos do
    // livro inteiro, em vez de normalizar milhares de vezes.
    final apelidoNorm = _comEspacos(normalizarBusca(apelidos.join(' ')));
    for (var capitulo = 1; capitulo <= livro.capitulos.length; capitulo++) {
      for (final versiculo in livro.versiculosDoCapitulo(capitulo)) {
        _adicionar(
          DocumentoBusca._pronto(
            id: 'biblia:${versiculo.chave}',
            grupo: GrupoBusca.biblia,
            titulo: versiculo.referencia,
            subtitulo: livro.nome,
            corpo: versiculo.texto,
            apelidos: apelidos,
            versiculo: versiculo,
            tituloNorm: _comEspacos(normalizarBusca(versiculo.referencia)),
            apelidoNorm: apelidoNorm,
            tagNorm: '',
            corpoNorm: _comEspacos(normalizarBusca(versiculo.texto)),
          ),
        );
      }
    }
  }

  void _montarEstudo() {
    for (final etapa in etapasEucaristia) {
      _adicionar(
        DocumentoBusca(
          id: 'estudo:${etapa.id}',
          grupo: GrupoBusca.estudo,
          titulo: etapa.tituloPt,
          tituloAlternativo: etapa.tituloEs,
          subtitulo: etapa.referencia,
          corpo: etapa.corpoBusca,
          apelidos: const ['Eucaristia', 'Eucaristía', 'Estudo', 'Estudio'],
          etapaEstudo: etapa,
        ),
      );
    }
  }

  void _montarOracoes() {
    for (final oracao in _oracoes) {
      final apelidos = _apelidosOracaoEspanhol[oracao.id] ?? const <String>[];
      final corpo = _juntarPartes([oracao.portugues, oracao.latim]);
      _adicionar(
        DocumentoBusca._pronto(
          id: 'oracao:${oracao.id}',
          grupo: GrupoBusca.oracoes,
          titulo: oracao.titulo,
          tituloAlternativo: oracao.tituloLatim,
          subtitulo: oracao.tituloLatim == oracao.titulo
              ? ''
              : oracao.tituloLatim,
          corpo: corpo,
          apelidos: apelidos,
          oracao: oracao,
          tituloNorm: _comEspacos(
            normalizarBusca('${oracao.titulo} ${oracao.tituloLatim}'),
          ),
          apelidoNorm: _comEspacos(normalizarBusca(apelidos.join(' '))),
          tagNorm: '',
          corpoNorm: _comEspacos(normalizarBusca(corpo)),
        ),
      );
    }
  }

  void _montarSantos() {
    // Completos pela chave normalizada: a fusão com a base é
    // pelo nome, sem depender de acento nem caixa na chave.
    final completosPorNome = <String, (String, SantoCompleto)>{
      for (final entrada in _santosCompletos.entries)
        normalizarBusca(entrada.key): (entrada.key, entrada.value),
    };
    final fundidos = <String>{};
    for (final santo in _santos) {
      final chave = normalizarBusca(santo.nome);
      fundidos.add(chave);
      _adicionar(
        _documentoSanto(
          nome: santo.nome,
          santo: santo,
          completo: completosPorNome[chave]?.$2,
        ),
      );
    }
    // Completo sem par na base entra sozinho, um documento só.
    for (final entrada in completosPorNome.entries) {
      if (fundidos.contains(entrada.key)) continue;
      _adicionar(
        _documentoSanto(nome: entrada.value.$1, completo: entrada.value.$2),
      );
    }
  }

  DocumentoBusca _documentoSanto({
    required String nome,
    SantoInfo? santo,
    SantoCompleto? completo,
  }) {
    final corpo = _juntarPartes([
      if (santo != null) ...[
        santo.grau,
        santo.tipo,
        santo.padroeiro,
        santo.frase,
        ...santo.fatos,
        ...santo.historia,
        santo.oracao,
        santo.atributos,
        santo.incerteza,
      ],
      if (completo != null) ...[
        completo.bio,
        completo.localAnos,
        ...completo.historia,
        completo.oracao,
        completo.atributos,
        for (final destaque in completo.destaques) ...[
          destaque.titulo,
          for (final tela in destaque.telas) ...[
            tela.titulo,
            tela.texto,
            tela.quando,
          ],
        ],
        for (final post in completo.posts) ...[
          post.titulo,
          post.texto,
          post.quando,
          post.legenda,
        ],
      ],
    ]);
    final apelidos = _apelidosDoSanto(nome, completo);
    final data = santo?.data ?? '';
    final subtitulo = (completo?.localAnos.isNotEmpty ?? false)
        ? completo!.localAnos
        : santo == null
        ? ''
        : data == 'movel' || data.isEmpty
        ? santo.grau
        : '${santo.grau} · ${data.split('-').reversed.join('/')}';
    return DocumentoBusca._pronto(
      id: 'santo:${normalizarBusca(nome).replaceAll(' ', '-')}',
      grupo: GrupoBusca.santos,
      titulo: nome,
      subtitulo: subtitulo,
      corpo: corpo,
      apelidos: apelidos,
      data: data,
      santo: santo,
      santoCompleto: completo,
      tituloNorm: _comEspacos(normalizarBusca(nome)),
      apelidoNorm: _comEspacos(normalizarBusca(apelidos.join(' '))),
      tagNorm: '',
      corpoNorm: _comEspacos(normalizarBusca(corpo)),
    );
  }

  /// Busca [consulta] no índice inteiro (montando-o na
  /// primeira vez), com no máximo [tetoPorGrupo] resultados
  /// exibíveis por grupo — o total de cada grupo vem em
  /// [RespostaBusca.totaisPorGrupo]. [grupos] restringe a
  /// busca (e a referência pinada) aos grupos dados.
  ///
  /// Várias palavras = AND entre elas, cada uma podendo casar
  /// num campo diferente. Consulta vazia, ou só uma letra
  /// solta, devolve resposta vazia sem varrer o índice.
  RespostaBusca buscar(
    String consulta, {
    int tetoPorGrupo = 8,
    Set<GrupoBusca>? grupos,
  }) {
    final tokens = _tokensConsulta(consulta);
    final referencia = (grupos == null || grupos.contains(GrupoBusca.biblia))
        ? _detectarReferencia(consulta)
        : null;
    RespostaBusca vazia() => RespostaBusca(
      consulta: consulta,
      tokens: tokens,
      porGrupo: {for (final grupo in GrupoBusca.values) grupo: const []},
      totaisPorGrupo: {for (final grupo in GrupoBusca.values) grupo: 0},
      resultados: const [],
      versiculosReferencia: const [],
    );
    if (tokens.isEmpty && referencia == null) return vazia();

    _garantirConstruido();
    final frase = tokens.join(' ');
    final acertos = <GrupoBusca, List<(DocumentoBusca, int, Set<CampoBusca>)>>{
      for (final grupo in GrupoBusca.values) grupo: [],
    };
    if (tokens.isNotEmpty) {
      for (final documento in _documentos) {
        if (grupos != null && !grupos.contains(documento.grupo)) continue;
        // Referência pura substitui a busca textual na Bíblia:
        // "Lucas 1,5" não deve arrastar todo versículo com
        // "lucas", "1" e "5" no título. Os outros grupos
        // seguem buscando normalmente.
        if (referencia != null && documento.grupo == GrupoBusca.biblia) {
          continue;
        }
        final pontuacao = _pontuar(documento, tokens, frase);
        if (pontuacao != null) {
          acertos[documento.grupo]!.add((
            documento,
            pontuacao.$1,
            pontuacao.$2,
          ));
        }
      }
    }

    final porGrupo = <GrupoBusca, List<ResultadoBusca>>{};
    final totais = <GrupoBusca, int>{};
    for (final grupo in GrupoBusca.values) {
      final lista = acertos[grupo]!
        ..sort((a, b) {
          final porPontos = b.$2.compareTo(a.$2);
          return porPontos != 0
              ? porPontos
              : a.$1._ordem.compareTo(b.$1._ordem);
        });
      totais[grupo] = lista.length;
      porGrupo[grupo] = [
        for (final acerto in lista.take(tetoPorGrupo))
          ResultadoBusca(
            documento: acerto.$1,
            pontuacao: acerto.$2,
            campos: Set.unmodifiable(acerto.$3),
            trecho: _trecho(acerto.$1, tokens),
          ),
      ];
    }

    if (referencia != null) {
      totais[GrupoBusca.biblia] = referencia.length;
      porGrupo[GrupoBusca.biblia] = [
        for (var i = 0; i < referencia.length && i < tetoPorGrupo; i++)
          ResultadoBusca(
            documento: _documentoDoVersiculo(referencia[i]),
            // Acima de qualquer acerto textual, na ordem dos
            // versículos da referência.
            pontuacao: 100000 - i,
            campos: const {CampoBusca.titulo},
            trecho: referencia[i].texto,
            ehReferencia: true,
          ),
      ];
    }

    final resultados =
        [for (final grupo in GrupoBusca.values) ...porGrupo[grupo]!]
          ..sort((a, b) {
            final porPontos = b.pontuacao.compareTo(a.pontuacao);
            if (porPontos != 0) return porPontos;
            final porGrupoOrdem = a.grupo.index.compareTo(b.grupo.index);
            return porGrupoOrdem != 0
                ? porGrupoOrdem
                : a.documento._ordem.compareTo(b.documento._ordem);
          });

    return RespostaBusca(
      consulta: consulta,
      tokens: tokens,
      porGrupo: porGrupo,
      totaisPorGrupo: totais,
      resultados: resultados,
      versiculosReferencia: referencia ?? const [],
    );
  }

  /// Palavras efetivas da consulta: normalizadas, sem
  /// repetição, no máximo 12; letra solta de uma letra só sai
  /// quando há outras palavras ("o", "é", "a"), número de um
  /// dígito fica ("1 Coríntios"). Só uma letra solta e nada
  /// mais = consulta vazia.
  List<String> _tokensConsulta(String consulta) {
    final vistos = <String>{};
    final tokens = [
      for (final token in tokensBusca(consulta))
        if (vistos.add(token)) token,
    ].take(12).toList();
    if (tokens.length > 1) {
      tokens.removeWhere(
        (token) => token.length == 1 && int.tryParse(token) == null,
      );
    }
    if (tokens.length == 1 &&
        tokens.single.length == 1 &&
        int.tryParse(tokens.single) == null) {
      return const [];
    }
    return tokens;
  }

  /// Pontuação do documento para a consulta, ou null se
  /// alguma palavra não casar em campo nenhum (AND).
  (int, Set<CampoBusca>)? _pontuar(
    DocumentoBusca documento,
    List<String> tokens,
    String frase,
  ) {
    final campos = <(CampoBusca, String)>[
      (CampoBusca.titulo, documento._tituloNorm),
      (CampoBusca.apelido, documento._apelidoNorm),
      (CampoBusca.tag, documento._tagNorm),
      (CampoBusca.corpo, documento._corpoNorm),
    ];
    var pontos = 0;
    final casados = <CampoBusca>{};
    for (final token in tokens) {
      var melhor = 0;
      CampoBusca? melhorCampo;
      for (final (campo, texto) in campos) {
        final valor = _pontosNoCampo(texto, token, _pesosCampo[campo]!);
        if (valor > melhor) {
          melhor = valor;
          melhorCampo = campo;
        }
      }
      if (melhorCampo == null) return null;
      pontos += melhor;
      casados.add(melhorCampo);
    }
    // Frase inteira junta vale mais que as palavras soltas;
    // só o melhor campo conta, para não premiar repetição.
    if (tokens.length > 1) {
      var bonus = 0;
      for (final (campo, texto) in campos) {
        if (texto.contains(' $frase ') && _bonusFrase[campo]! > bonus) {
          bonus = _bonusFrase[campo]!;
          casados.add(campo);
        }
      }
      pontos += bonus;
    }
    // Título ou apelido exatamente igual à consulta é o
    // acerto mais forte que existe ("Angelus", "Padre
    // Nuestro", "San Esteban").
    if (documento._tituloNorm == ' $frase ') {
      pontos += 200;
      casados.add(CampoBusca.titulo);
    } else if (documento._apelidoNorm == ' $frase ') {
      pontos += 160;
      casados.add(CampoBusca.apelido);
    } else if (documento._tituloNorm.startsWith(' $frase ')) {
      pontos += 50;
    }
    return (pontos, casados);
  }

  /// Pontos de uma palavra num campo normalizado com espaços
  /// nas pontas. Número só casa como palavra exata ("1" não
  /// casa dentro de "10" nem de "1,5"→"1 5" fora do lugar).
  int _pontosNoCampo(String campo, String token, (int, int, int) pesos) {
    if (campo.isEmpty) return 0;
    if (campo.contains(' $token ')) return pesos.$1;
    if (int.tryParse(token) != null) return 0;
    if (campo.contains(' $token')) return pesos.$2;
    if (campo.contains(token)) return pesos.$3;
    return 0;
  }

  /// Trecho do corpo em volta do primeiro acerto de alguma
  /// palavra; sem acerto no corpo, o começo dele. A posição
  /// no texto normalizado aproxima a do original (acento
  /// pré-composto tem o mesmo tamanho; combinante e ligadura
  /// deslocam um pouco, e a janela absorve).
  String _trecho(DocumentoBusca documento, List<String> tokens) {
    final corpo = documento.corpo.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (corpo.isEmpty) return documento.subtitulo;
    var posicao = -1;
    for (final token in tokens) {
      final achada = documento._corpoNorm.indexOf(' $token');
      if (achada >= 0 && (posicao < 0 || achada < posicao)) {
        posicao = achada;
      }
    }
    if (posicao < 0) {
      return corpo.length <= 150 ? corpo : '${corpo.substring(0, 150)}…';
    }
    final inicio = (posicao - 60).clamp(0, corpo.length);
    final fim = (posicao + 110).clamp(0, corpo.length);
    return '${inicio > 0 ? '…' : ''}${corpo.substring(inicio, fim)}'
        '${fim < corpo.length ? '…' : ''}';
  }

  /// Documento já indexado do versículo da referência (para o
  /// resultado pinado ser o mesmo objeto do índice); se por
  /// algum motivo ele não estiver lá, monta um equivalente.
  DocumentoBusca _documentoDoVersiculo(Versiculo versiculo) {
    final existente = _porId['biblia:${versiculo.chave}'];
    if (existente != null) return existente;
    return DocumentoBusca(
      id: 'biblia:${versiculo.chave}',
      grupo: GrupoBusca.biblia,
      titulo: versiculo.referencia,
      subtitulo: versiculo.livroNome,
      corpo: versiculo.texto,
      apelidos: _nomesEspanholLivro[versiculo.livroCodigo] ?? const [],
      versiculo: versiculo,
    );
  }

  /// Detecta consulta que é só referência bíblica e resolve
  /// por [Biblia.resolver], traduzindo antes o apelido
  /// espanhol do livro ("Juan 3,16" → "João 3,16"). Aceita
  /// nome ou abreviatura, capítulo só ("Salmo 23"), faixa
  /// ("Lc 1,5-7"), dois-pontos espanhol ("Lucas 1:5"),
  /// abreviatura colada ("Lc1,5") e vários trechos separados
  /// por ";" — o formato inteiro quem interpreta é o resolver.
  /// Qualquer palavra fora do formato, ou referência que não
  /// existe ("Lucas 99,1"), devolve null e a consulta segue
  /// como busca textual comum.
  List<Versiculo>? _detectarReferencia(String consulta) {
    final biblia = _biblia;
    if (biblia == null) return null;
    var limpa = consulta.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpa.isEmpty || !limpa.contains(RegExp(r'\d'))) return null;
    limpa = limpa.replaceAllMapped(
      RegExp(r'(\d)\s*:\s*(\d)'),
      (casamento) => '${casamento[1]},${casamento[2]}',
    );
    final segmentos = limpa
        .split(';')
        .map((segmento) => segmento.trim())
        .where((segmento) => segmento.isNotEmpty)
        .toList();
    if (segmentos.isEmpty) return null;
    final traduzidos = <String>[];
    for (var i = 0; i < segmentos.length; i++) {
      final segmento = segmentos[i];
      // Trecho depois do primeiro pode ser só capítulo/
      // versículos do mesmo livro ("Lc 1,5; 2,1-7").
      final soNumeros = RegExp(r'^\d[\d\s,.\-–]*[a-z]?$').hasMatch(segmento);
      if (soNumeros) {
        if (i == 0) return null;
        traduzidos.add(segmento);
        continue;
      }
      final comLivro = RegExp(
        r'^([1-3]\s*)?[A-Za-zÀ-ÿ][A-Za-zÀ-ÿ ]*?\s+\d[\d\s,.\-–]*[a-z]?$',
      ).hasMatch(segmento);
      final colado = RegExp(r'^[1-3]?[A-Za-zÀ-ÿ]{1,4}\d[\d,.\-–]*[a-z]?$')
          .hasMatch(segmento);
      if (!comLivro && !colado) return null;
      traduzidos.add(_traduzirLivro(segmento));
    }
    final versiculos = biblia.resolver(traduzidos.join('; '));
    return versiculos.isEmpty ? null : versiculos;
  }

  /// Traduz o nome/abreviatura do livro no começo do trecho
  /// quando ele é um apelido conhecido; senão devolve o livro
  /// como veio, para o resolver tentar o português. A
  /// abreviatura colada no número ("Lc1,5") ganha o espaço
  /// que o resolver exige ("Lc 1,5").
  String _traduzirLivro(String segmento) {
    final separado = RegExp(r'^(.+?)\s+(\d.*)$').firstMatch(segmento);
    final colado = separado == null
        ? RegExp(r'^([1-3]?[A-Za-zÀ-ÿ]{1,4})(\d.*)$').firstMatch(segmento)
        : null;
    final casamento = separado ?? colado;
    if (casamento == null) return segmento;
    final livro = normalizarBusca(casamento[1]!);
    final livroColado = livro.replaceAll(' ', '');
    for (final apelido in _apelidosLivroParaPortugues.entries) {
      if (apelido.key == livro ||
          apelido.key.replaceAll(' ', '') == livroColado) {
        return '${apelido.value} ${casamento[2]}';
      }
    }
    return '${casamento[1]} ${casamento[2]}';
  }
}
