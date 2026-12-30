/// Áudio de leitura do Verbum Logos Dabar: módulo isolado, sem UI
/// e sem TTS — a voz é gravação do perfil (Serena/Forte), ver
/// `voz_gravada_leitura.dart`; sem gravação, limite declarado.
///
/// Três peças, todas testáveis sem aparelho:
///
/// 1. [normalizarParaFala] — prepara o texto para ser ouvido:
///    referências bíblicas viram fala ("Eclo 3,3-7.14-17a" vira
///    "Eclesiástico, capítulo 3, versículos 3 a 7 e 14 a 17a"),
///    numerais romanos de nomes viram palavra ("Leão XIV" vira
///    "Leão quatorze"; "León XIV" vira "León catorce") e somem
///    hashtags, URLs, menções e marcas de Markdown.
/// 2. [dividirEmTrechos] — quebra em trechos de 80 a 180
///    caracteres por frases, sem partir abreviaturas ("Sr.",
///    "Pe.", "cf.") nem iniciais. A última parte (ou uma frase
///    curta isolada) pode ficar abaixo de 80; passar de 180, só
///    uma palavra única maior que isso, cortada à força.
/// 3. [ControladorAudioLeitura] — fila de trechos com estados
///    parado/falando/pausado/erro/concluído e dono (quem pediu a
///    leitura), falando por uma [VozAudioLeitura] injetável —
///    no app, a gravação na voz do perfil; nada aqui conhece o
///    aparelho nem chama voz padrão dele.
library;

import 'dart:async';

/// Idioma do texto que vai ser lido. Próprio deste módulo para
/// não acoplar a leitura à tela de Configurações: quem chama
/// traduz o idioma do app para cá.
enum IdiomaLeitura { portugues, espanol }

/// Estado da fila de leitura.
enum EstadoAudioLeitura { parado, falando, pausado, erro, concluido }

/// Contrato da voz, injetável em teste; no app, gravação do perfil.
///
/// Contrato de [falar]: o futuro só completa no fim natural do
/// trecho. [pausar] congela a fala no meio (o futuro de [falar]
/// continua pendente) e [retomar] continua de onde parou.
/// [parar] interrompe; o futuro de [falar] pode completar ou
/// falhar depois disso — o controlador ignora os dois casos.
/// A gravação pausa e retoma de verdade no tocador, sem o
/// controlador precisar saber.
abstract interface class VozAudioLeitura {
  Future<void> falar(String texto, {required IdiomaLeitura idioma});
  Future<void> pausar();
  Future<void> retomar();
  Future<void> parar();
}

/// Fotografia imutável da fila num instante: estado, dono e onde
/// a leitura está. A interface observa [ControladorAudioLeitura]
/// por isto, sem tocar na fila.
class SituacaoAudioLeitura {
  const SituacaoAudioLeitura({
    this.estado = EstadoAudioLeitura.parado,
    this.dono,
    this.indiceAtual = 0,
    this.totalTrechos = 0,
    this.trechoAtual,
    this.erro,
  });

  final EstadoAudioLeitura estado;

  /// Quem pediu a leitura (id da tela/conteúdo). Só o dono pausa,
  /// retoma ou para a própria leitura; outra tela não cala esta.
  final String? dono;

  /// Trecho em fala, 0-based. Igual a [totalTrechos] ao concluir.
  final int indiceAtual;
  final int totalTrechos;
  final String? trechoAtual;

  /// Falha da voz quando [estado] é [EstadoAudioLeitura.erro].
  final Object? erro;

  bool get falando => estado == EstadoAudioLeitura.falando;
  bool get pausado => estado == EstadoAudioLeitura.pausado;
  bool get ativo => falando || pausado;

  SituacaoAudioLeitura _copia({
    EstadoAudioLeitura? estado,
    String? dono,
    bool limparDono = false,
    int? indiceAtual,
    int? totalTrechos,
    String? trechoAtual,
    bool limparTrecho = false,
    Object? erro,
    bool limparErro = false,
  }) => SituacaoAudioLeitura(
    estado: estado ?? this.estado,
    dono: limparDono ? null : (dono ?? this.dono),
    indiceAtual: indiceAtual ?? this.indiceAtual,
    totalTrechos: totalTrechos ?? this.totalTrechos,
    trechoAtual: limparTrecho ? null : (trechoAtual ?? this.trechoAtual),
    erro: limparErro ? null : (erro ?? this.erro),
  );

  @override
  bool operator ==(Object other) =>
      other is SituacaoAudioLeitura &&
      other.estado == estado &&
      other.dono == dono &&
      other.indiceAtual == indiceAtual &&
      other.totalTrechos == totalTrechos &&
      other.trechoAtual == trechoAtual &&
      other.erro == erro;

  @override
  int get hashCode =>
      Object.hash(estado, dono, indiceAtual, totalTrechos, trechoAtual, erro);

  @override
  String toString() =>
      'SituacaoAudioLeitura($estado, dono: $dono, '
      'trecho $indiceAtual/$totalTrechos)';
}

// ---------------------------------------------------------------------------
// Normalização para fala
// ---------------------------------------------------------------------------

/// Prepara [texto] para ser ouvido em [idioma]: expande
/// referências bíblicas, `cf.`, abreviaturas de tratamento e
/// numerais romanos de nomes; remove hashtags, URLs, domínios,
/// menções, e-mails, emojis e marcas de Markdown.
///
/// Referências são reconhecidas nas abreviaturas do Lecionário
/// (PT: Eclo, Sl, 1Cor…; ES: Eclo, Sal, Jn, Hch…), com numeração
/// dupla de salmo descartada na fala ("Sl 127(128),3" é ouvido
/// "Salmo 127, versículo 3"), sufixos de parte de versículo
/// mantidos ("17a", "3b"), continuações por ponto e ponto e
/// vírgula, alternativas com "ou"/"o" e intervalo atravessando
/// capítulo ("Mt 26,14-27,66").
String normalizarParaFala(
  String texto, {
  IdiomaLeitura idioma = IdiomaLeitura.portugues,
}) {
  var t = texto;

  // Markdown: imagem/link viram o texto visível, nunca a URL.
  t = t.replaceAllMapped(
    RegExp(r'!?\[([^\]]*)\]\([^)]*\)'),
    (m) => m.group(1) ?? '',
  );
  // URLs, e-mails, domínios soltos (vatican.va, cn.org.br…),
  // hashtags e menções não se leem em voz alta.
  t = t.replaceAll(
    RegExp(r'\b(?:https?://|www\.)\S+', caseSensitive: false),
    ' ',
  );
  t = t.replaceAll(RegExp(r'\b[\w.+-]+@[\w-]+(?:\.[\w-]+)+\b'), ' ');
  t = t.replaceAll(
    RegExp(
      r'\b(?:[a-zA-ZÀ-ÿ0-9-]+\.)+(?:com|org|net|br|va|io|info|edu|gov|me|co|es|pt)(?:/\S*)?',
      caseSensitive: false,
    ),
    ' ',
  );
  t = t.replaceAll(RegExp(r'[#@][\p{L}0-9_.]+', unicode: true), ' ');
  // Título e citação de Markdown; ênfase some, o texto fica.
  t = t.replaceAll(RegExp(r'^\s{0,3}#{1,6}\s+', multiLine: true), '');
  t = t.replaceAll(RegExp(r'^\s{0,3}>\s?', multiLine: true), '');
  t = t.replaceAll(RegExp(r'(\*\*|__|~~|`+|\*)'), '');
  // Marcas litúrgicas e emojis: a voz não soletra símbolo.
  t = t.replaceAll(RegExp(r'[℣℟†]'), ' ');
  t = t.replaceAll(
    RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]', unicode: true),
    ' ',
  );

  // Antes de Cristo / depois de Cristo e "por exemplo" antes das
  // abreviaturas curtas que os contêm.
  final es = idioma == IdiomaLeitura.espanol;
  t = t.replaceAll(RegExp(r'\ba\.\s?C\.'), 'antes de Cristo');
  t = t.replaceAll(
    RegExp(r'\bd\.\s?C\.'),
    es ? 'después de Cristo' : 'depois de Cristo',
  );
  if (!es) t = t.replaceAll(RegExp(r'\bp\.\s?ex\.'), 'por exemplo');

  // cf. se ouve "confira" (ES: "véase"), antes ou fora de citação.
  t = t.replaceAll(
    RegExp(r'\bcf\.\s*', caseSensitive: false),
    es ? 'véase ' : 'confira ',
  );

  t = _normalizarReferencias(t, idioma);
  t = _normalizarAbreviaturas(t, idioma);
  t = _normalizarRomanos(t, idioma);

  // Ordinais e símbolos correntes.
  t = t.replaceAllMapped(
    RegExp(r'\b(\d+)º'),
    (m) => _ordinal(int.parse(m.group(1)!), idioma, feminino: false),
  );
  t = t.replaceAllMapped(
    RegExp(r'\b(\d+)ª'),
    (m) => _ordinal(int.parse(m.group(1)!), idioma, feminino: true),
  );
  t = t.replaceAll(RegExp(r'\bn[ºo]\.?\s*(?=\d)'), es ? 'número ' : 'número ');
  t = t.replaceAll('&', es ? ' y ' : ' e ');
  t = t.replaceAllMapped(
    RegExp(r'(\d)\s*%'),
    (m) => '${m.group(1)} ${es ? 'por ciento' : 'por cento'}',
  );
  t = t.replaceAll('§', es ? 'párrafo ' : 'parágrafo ');

  return _limpar(t);
}

/// Limpeza final: espaços, pontuação órfã do que foi removido,
/// parênteses vazios e linhas que só tinham rótulo de fonte.
String _limpar(String t) {
  var r = t.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  r = r.replaceAll(RegExp(r'[ \t]+'), ' ');
  r = r.replaceAll(RegExp(r' *\n *'), '\n');
  r = r.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  r = r.replaceAll(RegExp(r'\(\s*\)|\[\s*\]'), ' ');
  r = r.replaceAll(RegExp(r'\s+([,.;:!?…])'), r'$1');
  r = r.replaceAll(RegExp(r'([,;:])\1+'), r'$1');
  r = r.replaceAll(RegExp(r'\.{4,}'), '…');
  r = r.replaceAll(RegExp(r'([.!?…])\s*([.!?…])'), r'$1');
  final linhas = [
    for (final linha in r.split('\n'))
      if (!RegExp(
        r'^(fonte|fuente|foto|crédito|credito)\s*[:.]?$',
        caseSensitive: false,
      ).hasMatch(linha.trim()))
        linha.trim(),
  ];
  return linhas.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

// --- Livros bíblicos -------------------------------------------------------

/// Abreviatura (ou nome) -> nome falado, português. Inclui as
/// variantes do Lecionário (Sir/Ecli, Cant, Habac, Sal).
const _livrosPt = <String, String>{
  'Gn': 'Gênesis',
  'Gênesis': 'Gênesis',
  'Ex': 'Êxodo',
  'Êxodo': 'Êxodo',
  'Lv': 'Levítico',
  'Levítico': 'Levítico',
  'Nm': 'Números',
  'Números': 'Números',
  'Dt': 'Deuteronômio',
  'Deuteronômio': 'Deuteronômio',
  'Js': 'Josué',
  'Josué': 'Josué',
  'Jz': 'Juízes',
  'Juízes': 'Juízes',
  'Rt': 'Rute',
  'Rute': 'Rute',
  '1Sm': 'Primeiro livro de Samuel',
  '2Sm': 'Segundo livro de Samuel',
  '1Rs': 'Primeiro livro dos Reis',
  '2Rs': 'Segundo livro dos Reis',
  '1Cr': 'Primeiro livro das Crônicas',
  '2Cr': 'Segundo livro das Crônicas',
  'Esd': 'Esdras',
  'Esdras': 'Esdras',
  'Ne': 'Neemias',
  'Neemias': 'Neemias',
  'Tb': 'Tobias',
  'Tobias': 'Tobias',
  'Jt': 'Judite',
  'Judite': 'Judite',
  'Est': 'Ester',
  'Ester': 'Ester',
  '1Mc': 'Primeiro livro dos Macabeus',
  '2Mc': 'Segundo livro dos Macabeus',
  'Jó': 'Jó',
  'Sl': 'Salmo',
  'Sal': 'Salmo',
  'Salmo': 'Salmo',
  'Salmos': 'Salmo',
  'Pr': 'Provérbios',
  'Provérbios': 'Provérbios',
  'Ecl': 'Eclesiastes',
  'Eclesiastes': 'Eclesiastes',
  'Ct': 'Cântico dos Cânticos',
  'Cant': 'Cântico dos Cânticos',
  'Sb': 'Sabedoria',
  'Sabedoria': 'Sabedoria',
  'Eclo': 'Eclesiástico',
  'Ecli': 'Eclesiástico',
  'Sir': 'Eclesiástico',
  'Eclesiástico': 'Eclesiástico',
  'Is': 'Isaías',
  'Isaías': 'Isaías',
  'Jr': 'Jeremias',
  'Jeremias': 'Jeremias',
  'Lm': 'Lamentações',
  'Lamentações': 'Lamentações',
  'Br': 'Baruc',
  'Baruc': 'Baruc',
  'Ez': 'Ezequiel',
  'Ezequiel': 'Ezequiel',
  'Dn': 'Daniel',
  'Daniel': 'Daniel',
  'Os': 'Oseias',
  'Oseias': 'Oseias',
  'Jl': 'Joel',
  'Joel': 'Joel',
  'Am': 'Amós',
  'Amós': 'Amós',
  'Abd': 'Abdias',
  'Abdias': 'Abdias',
  'Jn': 'Jonas',
  'Jonas': 'Jonas',
  'Mq': 'Miqueias',
  'Miqueias': 'Miqueias',
  'Na': 'Naum',
  'Naum': 'Naum',
  'Hab': 'Habacuc',
  'Habac': 'Habacuc',
  'Habacuc': 'Habacuc',
  'Sf': 'Sofonias',
  'Sofonias': 'Sofonias',
  'Ag': 'Ageu',
  'Ageu': 'Ageu',
  'Zc': 'Zacarias',
  'Zacarias': 'Zacarias',
  'Ml': 'Malaquias',
  'Malaquias': 'Malaquias',
  'Mt': 'Mateus',
  'Mateus': 'Mateus',
  'Mc': 'Marcos',
  'Marcos': 'Marcos',
  'Lc': 'Lucas',
  'Lucas': 'Lucas',
  'Jo': 'João',
  'João': 'João',
  'At': 'Atos dos Apóstolos',
  'Atos': 'Atos dos Apóstolos',
  'Rm': 'Romanos',
  'Romanos': 'Romanos',
  '1Cor': 'Primeira carta aos Coríntios',
  '2Cor': 'Segunda carta aos Coríntios',
  'Gl': 'Gálatas',
  'Gálatas': 'Gálatas',
  'Ef': 'Efésios',
  'Efésios': 'Efésios',
  'Fl': 'Filipenses',
  'Filipenses': 'Filipenses',
  'Cl': 'Colossenses',
  'Colossenses': 'Colossenses',
  '1Ts': 'Primeira carta aos Tessalonicenses',
  '2Ts': 'Segunda carta aos Tessalonicenses',
  '1Tm': 'Primeira carta a Timóteo',
  '2Tm': 'Segunda carta a Timóteo',
  'Tt': 'Tito',
  'Tito': 'Tito',
  'Fm': 'Filêmon',
  'Filêmon': 'Filêmon',
  'Hb': 'Hebreus',
  'Hebreus': 'Hebreus',
  'Tg': 'Tiago',
  'Tiago': 'Tiago',
  '1Pd': 'Primeira carta de Pedro',
  '2Pd': 'Segunda carta de Pedro',
  '1Jo': 'Primeira carta de João',
  '2Jo': 'Segunda carta de João',
  '3Jo': 'Terceira carta de João',
  'Jd': 'Judas',
  'Judas': 'Judas',
  'Ap': 'Apocalipse',
  'Apocalipse': 'Apocalipse',
};

/// Abreviatura (ou nome) -> nome falado, espanhol.
const _livrosEs = <String, String>{
  'Gn': 'Génesis',
  'Génesis': 'Génesis',
  'Éx': 'Éxodo',
  'Ex': 'Éxodo',
  'Éxodo': 'Éxodo',
  'Lv': 'Levítico',
  'Levítico': 'Levítico',
  'Nm': 'Números',
  'Núm': 'Números',
  'Números': 'Números',
  'Dt': 'Deuteronomio',
  'Deuteronomio': 'Deuteronomio',
  'Jos': 'Josué',
  'Josué': 'Josué',
  'Jue': 'Jueces',
  'Jueces': 'Jueces',
  'Rut': 'Rut',
  '1Sam': 'Primer libro de Samuel',
  '2Sam': 'Segundo libro de Samuel',
  '1Re': 'Primer libro de los Reyes',
  '2Re': 'Segundo libro de los Reyes',
  '1Cr': 'Primer libro de las Crónicas',
  '2Cr': 'Segundo libro de las Crónicas',
  'Esd': 'Esdras',
  'Esdras': 'Esdras',
  'Neh': 'Nehemías',
  'Nehemías': 'Nehemías',
  'Tob': 'Tobías',
  'Tobías': 'Tobías',
  'Jdt': 'Judit',
  'Judit': 'Judit',
  'Est': 'Ester',
  'Ester': 'Ester',
  '1Mac': 'Primer libro de los Macabeos',
  '2Mac': 'Segundo libro de los Macabeos',
  'Job': 'Job',
  'Sal': 'Salmo',
  'Salmo': 'Salmo',
  'Salmos': 'Salmo',
  'Prov': 'Proverbios',
  'Proverbios': 'Proverbios',
  'Ecl': 'Eclesiastés',
  'Eclesiastés': 'Eclesiastés',
  'Cant': 'Cantar de los Cantares',
  'Sab': 'Sabiduría',
  'Sabiduría': 'Sabiduría',
  'Eclo': 'Eclesiástico',
  'Sir': 'Eclesiástico',
  'Eclesiástico': 'Eclesiástico',
  'Is': 'Isaías',
  'Isaías': 'Isaías',
  'Jer': 'Jeremías',
  'Jeremías': 'Jeremías',
  'Lam': 'Lamentaciones',
  'Lamentaciones': 'Lamentaciones',
  'Bar': 'Baruc',
  'Baruc': 'Baruc',
  'Ez': 'Ezequiel',
  'Ezequiel': 'Ezequiel',
  'Dan': 'Daniel',
  'Daniel': 'Daniel',
  'Os': 'Oseas',
  'Oseas': 'Oseas',
  'Jl': 'Joel',
  'Joel': 'Joel',
  'Am': 'Amós',
  'Amós': 'Amós',
  'Abd': 'Abdías',
  'Abdías': 'Abdías',
  'Jon': 'Jonás',
  'Jonás': 'Jonás',
  'Miq': 'Miqueas',
  'Miqueas': 'Miqueas',
  'Nah': 'Nahún',
  'Nahún': 'Nahún',
  'Hab': 'Habacuc',
  'Habacuc': 'Habacuc',
  'Sof': 'Sofonías',
  'Sofonías': 'Sofonías',
  'Ag': 'Ageo',
  'Ageo': 'Ageo',
  'Zac': 'Zacarías',
  'Zacarías': 'Zacarías',
  'Mal': 'Malaquías',
  'Malaquías': 'Malaquías',
  'Mt': 'Mateo',
  'Mateo': 'Mateo',
  'Mc': 'Marcos',
  'Marcos': 'Marcos',
  'Lc': 'Lucas',
  'Lucas': 'Lucas',
  'Jn': 'Juan',
  'Juan': 'Juan',
  'Hch': 'Hechos de los Apóstoles',
  'Hechos': 'Hechos de los Apóstoles',
  'Rom': 'Romanos',
  'Romanos': 'Romanos',
  '1Cor': 'Primera carta a los Corintios',
  '2Cor': 'Segunda carta a los Corintios',
  'Gál': 'Gálatas',
  'Gal': 'Gálatas',
  'Gálatas': 'Gálatas',
  'Ef': 'Efesios',
  'Efesios': 'Efesios',
  'Flp': 'Filipenses',
  'Filipenses': 'Filipenses',
  'Col': 'Colosenses',
  'Colosenses': 'Colosenses',
  '1Tes': 'Primera carta a los Tesalonicenses',
  '2Tes': 'Segunda carta a los Tesalonicenses',
  '1Tim': 'Primera carta a Timoteo',
  '2Tim': 'Segunda carta a Timoteo',
  'Tit': 'Tito',
  'Tito': 'Tito',
  'Flm': 'Filemón',
  'Filemón': 'Filemón',
  'Heb': 'Hebreos',
  'Hebreos': 'Hebreos',
  'Sant': 'Santiago',
  'Santiago': 'Santiago',
  '1Pe': 'Primera carta de Pedro',
  '2Pe': 'Segunda carta de Pedro',
  '1Jn': 'Primera carta de Juan',
  '2Jn': 'Segunda carta de Juan',
  '3Jn': 'Tercera carta de Juan',
  'Jud': 'Judas',
  'Judas': 'Judas',
  'Ap': 'Apocalipsis',
  'Apocalipsis': 'Apocalipsis',
};

/// Livros de capítulo único: "Fm 9-10" é versículo, não capítulo.
const _capituloUnico = {
  'Abdias',
  'Abdías',
  'Filêmon',
  'Filemón',
  'Judas',
  'Segunda carta de João',
  'Terceira carta de João',
  'Segunda carta de Juan',
  'Tercera carta de Juan',
};

/// Com prefixo para varrer o texto (não casa livro colado em
/// palavra); [solto] para a alternativa depois de "ou", onde a
/// posição já é o começo do livro ("ou 1Sm 1,20").
RegExp _regexLivros(Map<String, String> livros, {bool solto = false}) {
  final chaves = livros.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  final alternativas = [
    for (final chave in chaves)
      // "1Cor" também se escreve "1 Cor"; abreviatura aceita ponto.
      RegExp.escape(
            chave,
          ).replaceFirstMapped(RegExp(r'^(\d)'), (m) => '${m.group(1)}\\s?') +
          (chave.length <= 5 ? r'\.?' : ''),
  ];
  // Só é referência se depois do livro vem número (capítulo) ou
  // letra de acréscimo grego com vírgula ("Est C,12").
  return RegExp(
    solto
        ? '(${alternativas.join('|')})(?=\\s+\\d|\\s+[A-F],)'
        : '(^|[^\\p{L}0-9])(${alternativas.join('|')})(?=\\s+\\d|\\s+[A-F],)',
    unicode: true,
  );
}

final _regexLivrosPt = _regexLivros(_livrosPt);
final _regexLivrosEs = _regexLivros(_livrosEs);
final _regexLivroSoltoPt = _regexLivros(_livrosPt, solto: true);
final _regexLivroSoltoEs = _regexLivros(_livrosEs, solto: true);

String _normalizarReferencias(String t, IdiomaLeitura idioma) {
  final livros = idioma == IdiomaLeitura.espanol ? _livrosEs : _livrosPt;
  final regex = idioma == IdiomaLeitura.espanol
      ? _regexLivrosEs
      : _regexLivrosPt;
  final saida = StringBuffer();
  var pos = 0;
  while (pos < t.length) {
    final achado = regex.allMatches(t, pos).firstOrNull;
    if (achado == null) break;
    final prefixo = achado.group(1)!;
    final escrito = achado.group(2)!;
    final chave = escrito.replaceAll(RegExp(r'[\s.]'), '');
    final nome = livros[chave];
    if (nome == null) {
      // Não devia acontecer (a regex nasce do mapa); segue sem travar.
      saida.write(t.substring(pos, achado.end));
      pos = achado.end;
      continue;
    }
    final parser = _ParserReferencia(
      t,
      achado.end,
      idioma,
      livros,
      idioma == IdiomaLeitura.espanol ? _regexLivroSoltoEs : _regexLivroSoltoPt,
    );
    final falada = parser.lerReferencia(nome);
    if (falada == null) {
      saida.write(t.substring(pos, achado.end));
      pos = achado.end;
      continue;
    }
    saida.write(t.substring(pos, achado.start));
    saida.write(prefixo);
    saida.write(falada);
    pos = parser.pos;
  }
  saida.write(t.substring(pos));
  return saida.toString();
}

/// Lê o que vem depois do nome do livro: capítulo, versículos,
/// continuações (";7,54-59", ".14-17a") e alternativas
/// ("ou 3,12-17", "ou Hb 11,8"). Devolve o texto falado e deixa
/// [pos] logo depois do que foi consumido.
class _ParserReferencia {
  _ParserReferencia(
    this.t,
    this.pos,
    this.idioma,
    this.livros,
    this.regexLivros,
  );

  final String t;
  int pos;
  final IdiomaLeitura idioma;
  final Map<String, String> livros;
  final RegExp regexLivros;

  bool get _es => idioma == IdiomaLeitura.espanol;
  String get _e => _es ? 'y' : 'e';
  String get _ou => _es ? 'o' : 'ou';
  String get _capitulo => _es ? 'capítulo' : 'capítulo';
  String get _capitulos => _es ? 'capítulos' : 'capítulos';
  String get _versiculo => _es ? 'versículo' : 'versículo';
  String get _versiculos => _es ? 'versículos' : 'versículos';

  static final _espacos = RegExp(r'\s+');
  static final _numero = RegExp(r'\d{1,3}');
  // Capítulo: número com sufixo opcional ("113B") e numeração
  // alternativa entre parênteses ("127(128)"), ou letra grega.
  static final _capituloRe = RegExp(
    r'(\d{1,3})([A-Da-d])?(?:\((\d{1,3})([A-Da-d])?\))?',
  );
  static final _capituloLetraRe = RegExp(r'([A-F])(?=,)');
  // Versículo: número, sufixo de parte ("17a", "4bcd", "39ss") e
  // intervalo opcional, que pode atravessar capítulo ("14-27,66").
  static final _versiculoRe = RegExp(
    r'(\d{1,3})(ss|[a-z]{1,8})?(?:\s*[-–—]\s*(\d{1,3})(ss|[a-z]{1,8})?(?:,(\d{1,3})(ss|[a-z]{1,8})?)?)?',
  );

  void _pularEspacos() {
    final m = _espacos.matchAsPrefix(t, pos);
    if (m != null) pos = m.end;
  }

  bool _consome(String literal) {
    if (t.startsWith(literal, pos)) {
      pos += literal.length;
      return true;
    }
    return false;
  }

  /// Referência completa a partir do livro já reconhecido.
  String? lerReferencia(String nome) {
    final inicio = pos;
    _pularEspacos();
    final segmento = _lerSegmento(nome, comLivro: true);
    if (segmento == null) {
      pos = inicio;
      return null;
    }
    final partes = [segmento];
    // Continuações e alternativas coladas na mesma citação.
    while (true) {
      final antes = pos;
      _pularEspacos();
      if (_consome(';')) {
        _pularEspacos();
        final outro = _lerSegmento(nome, comLivro: false);
        if (outro == null) {
          pos = antes;
          break;
        }
        partes.add('; $outro');
        continue;
      }
      if (_consomePalavra(_ou)) {
        _pularEspacos();
        final outro = _lerAlternativa(nome);
        if (outro == null) {
          pos = antes;
          break;
        }
        partes.add(' $_ou $outro');
        continue;
      }
      pos = antes;
      break;
    }
    return partes.join();
  }

  bool _consomePalavra(String palavra) {
    if (!t.startsWith(palavra, pos)) return false;
    final depois = pos + palavra.length;
    if (depois < t.length &&
        RegExp(r'[\p{L}]', unicode: true).hasMatch(t[depois])) {
      return false;
    }
    pos = depois;
    return true;
  }

  /// Alternativa depois de "ou": outro livro, outro capítulo do
  /// mesmo livro ou só outros versículos.
  String? _lerAlternativa(String nome) {
    final livro = regexLivros.matchAsPrefix(t, pos);
    if (livro != null) {
      final chave = livro.group(1)!.replaceAll(RegExp(r'[\s.]'), '');
      final outroNome = livros[chave];
      if (outroNome != null) {
        pos = livro.end;
        _pularEspacos();
        return _lerSegmento(outroNome, comLivro: true);
      }
    }
    return _lerSegmento(nome, comLivro: false);
  }

  /// Um segmento: capítulo (com versículos) ou, em livro de
  /// capítulo único sem vírgula, só versículos.
  String? _lerSegmento(String nome, {required bool comLivro}) {
    final inicio = pos;
    final salmo = nome == 'Salmo';

    // Livro de capítulo único: "Fm 9-10.12-17", "Jd 17".
    if (_capituloUnico.contains(nome)) {
      final numero = _numero.matchAsPrefix(t, pos);
      if (numero != null) {
        final depois = numero.end;
        final temVirgula = depois < t.length && t[depois] == ',';
        if (!temVirgula) {
          final versiculos = _lerVersiculos();
          if (versiculos != null) {
            return comLivro ? '$nome, $versiculos' : versiculos;
          }
          pos = inicio;
          return null;
        }
      }
    }

    final letra = _capituloLetraRe.matchAsPrefix(t, pos);
    String capitulo;
    if (letra != null) {
      capitulo = letra.group(1)!;
      pos = letra.end;
    } else {
      final m = _capituloRe.matchAsPrefix(t, pos);
      if (m == null) {
        pos = inicio;
        return null;
      }
      // Numeração alternativa do salmo não se fala.
      capitulo = '${m.group(1)}${(m.group(2) ?? '').toLowerCase()}';
      pos = m.end;
    }

    // Intervalo de capítulos sem versículo: "Gn 1-2", "Sl 1-2".
    final antesIntervalo = pos;
    _pularEspacos();
    if (_consome('-') || _consome('–')) {
      _pularEspacos();
      final fim = _numero.matchAsPrefix(t, pos);
      final depoisFim = fim?.end ?? pos;
      final temVersiculo = depoisFim < t.length && t[depoisFim] == ',';
      if (fim != null && !temVersiculo) {
        pos = fim.end;
        final rotulo = salmo
            ? '${_es ? 'Salmos' : 'Salmos'} $capitulo a ${fim.group(0)}'
            : '$_capitulos $capitulo a ${fim.group(0)}';
        return comLivro && !salmo ? '$nome, $rotulo' : rotulo;
      }
      pos = antesIntervalo;
    } else {
      pos = antesIntervalo;
    }

    String? versiculos;
    if (_consome(',')) {
      _pularEspacos();
      versiculos = _lerVersiculos();
      if (versiculos == null) {
        pos = inicio;
        return null;
      }
    }

    final base = salmo
        ? 'Salmo $capitulo'
        : comLivro
        ? '$nome, $_capitulo $capitulo'
        : '$_capitulo $capitulo';
    return versiculos == null ? base : '$base, $versiculos';
  }

  /// Lista de versículos: "3-7.14-17a", "1-2.3.4-5", "39ss".
  /// Ponto só continua a lista colado no número seguinte, para
  /// não engolir o ponto final da frase.
  String? _lerVersiculos() {
    final itens = <({String texto, bool plural})>[];
    while (true) {
      final item = _lerVersiculo();
      if (item == null) break;
      itens.add(item);
      if (pos < t.length &&
          t[pos] == '.' &&
          pos + 1 < t.length &&
          RegExp(r'\d').hasMatch(t[pos + 1])) {
        pos++;
        continue;
      }
      break;
    }
    if (itens.isEmpty) return null;
    final plural = itens.length > 1 || itens.single.plural;
    final textos = [for (final i in itens) i.texto];
    final lista = textos.length == 1
        ? textos.single
        : '${textos.sublist(0, textos.length - 1).join(', ')} $_e ${textos.last}';
    return '${plural ? _versiculos : _versiculo} $lista';
  }

  ({String texto, bool plural})? _lerVersiculo() {
    final m = _versiculoRe.matchAsPrefix(t, pos);
    if (m == null) return null;
    pos = m.end;
    String comSufixo(String numero, String? sufixo) {
      if (sufixo == null) return numero;
      if (sufixo == 'ss') {
        return '$numero $_e ${_es ? 'siguientes' : 'seguintes'}';
      }
      return '$numero${sufixo.toLowerCase()}';
    }

    final inicio = comSufixo(m.group(1)!, m.group(2));
    if (m.group(3) == null) {
      return (texto: inicio, plural: m.group(2) == 'ss');
    }
    // Intervalo atravessando capítulo: "14-27,66".
    if (m.group(5) != null) {
      final fim = comSufixo(m.group(5)!, m.group(6));
      return (
        texto:
            '$inicio ${_es ? 'al' : 'ao'} $_capitulo ${m.group(3)}, '
            '$_versiculo $fim',
        plural: true,
      );
    }
    final fim = comSufixo(m.group(3)!, m.group(4));
    return (texto: '$inicio a $fim', plural: true);
  }
}

// --- Abreviaturas correntes ------------------------------------------------

String _normalizarAbreviaturas(String t, IdiomaLeitura idioma) {
  final es = idioma == IdiomaLeitura.espanol;
  var r = t;
  void troca(String padrao, String falado) {
    r = r.replaceAll(RegExp(padrao), falado);
  }

  if (es) {
    troca(r'\bSra\.\s*', 'señora ');
    troca(r'\bSr\.\s*', 'señor ');
    troca(r'\bDra\.\s*', 'doctora ');
    troca(r'\bDr\.\s*', 'doctor ');
    troca(r'\bMons\.\s*', 'monseñor ');
    troca(r'\bSto\.\s*', 'santo ');
    troca(r'\bSta\.\s*', 'santa ');
    troca(r'\bS\.\s+(?=[A-ZÁÉÍÓÚÑ])', 'san ');
    troca(r'\bs\.\s+(?=[IVX])', 'siglo ');
  } else {
    troca(r'\bSrta\.\s*', 'senhorita ');
    troca(r'\bSra\.\s*', 'senhora ');
    troca(r'\bSr\.\s*', 'senhor ');
    troca(r'\bDra\.\s*', 'doutora ');
    troca(r'\bDr\.\s*', 'doutor ');
    troca(r'\bPe\.\s*', 'padre ');
    troca(r'\bMons\.\s*', 'monsenhor ');
    troca(r'\bSto\.\s*', 'santo ');
    troca(r'\bSta\.\s*', 'santa ');
    troca(r'\bS\.\s+(?=[A-ZÁÉÍÓÚÂÊÔÃÕÇ])', 'são ');
    troca(r'\bD\.\s+(?=[A-ZÁÉÍÓÚÂÊÔÃÕÇ])', 'dom ');
    troca(r'\bProfa\.\s*', 'professora ');
    troca(r'\bProf\.\s*', 'professor ');
    troca(r'\bséc\.\s*', 'século ');
  }
  // Comuns aos dois idiomas; as com número só antes de dígito,
  // para "v." de outra coisa não virar versículo.
  troca(r'\bcaps\.\s*(?=\d)', es ? 'capítulos ' : 'capítulos ');
  troca(r'\bcap\.\s*(?=\d)', 'capítulo ');
  troca(r'\bvv\.\s*(?=\d)', 'versículos ');
  troca(r'\bv\.\s*(?=\d)', 'versículo ');
  troca(r'\bpp\.\s*(?=\d)', es ? 'páginas ' : 'páginas ');
  troca(r'\bpág\.\s*(?=\d)', 'página ');
  if (!es) troca(r'\bp\.\s*(?=\d)', 'página ');
  troca(r'\bart\.\s*(?=\d)', es ? 'artículo ' : 'artigo ');
  troca(r'\betc\.', 'etcétera');
  return r;
}

// --- Numerais romanos ------------------------------------------------------

const _romanos = {
  'I': 1,
  'II': 2,
  'III': 3,
  'IV': 4,
  'V': 5,
  'VI': 6,
  'VII': 7,
  'VIII': 8,
  'IX': 9,
  'X': 10,
  'XI': 11,
  'XII': 12,
  'XIII': 13,
  'XIV': 14,
  'XV': 15,
  'XVI': 16,
  'XVII': 17,
  'XVIII': 18,
  'XIX': 19,
  'XX': 20,
  'XXI': 21,
  'XXII': 22,
  'XXIII': 23,
  'XXIV': 24,
  'XXV': 25,
  'XXVI': 26,
  'XXVII': 27,
  'XXVIII': 28,
  'XXIX': 29,
  'XXX': 30,
  'XXXI': 31,
  'XXXII': 32,
  'XXXIII': 33,
  'XXXIV': 34,
  'XXXV': 35,
  'XXXVI': 36,
  'XXXVII': 37,
  'XXXVIII': 38,
  'XXXIX': 39,
};

/// Nomes femininos correntes: ordinal concorda ("Isabel II" é
/// "Isabel segunda"). "parte/carta" entram pelo mesmo motivo.
const _femininos = {
  'Isabel',
  'Maria',
  'Ana',
  'Catarina',
  'Elizabeth',
  'Joana',
  'Teresa',
  'Vitória',
  'Parte',
  'Carta',
  'Seção',
  'Página',
  'Juana',
  'Catalina',
  'Sección',
};

/// Romano depois de nome vira palavra na convenção PT/ES de
/// papas e reis: até X, ordinal ("João Paulo segundo"); de XI
/// em diante, cardinal ("Leão quatorze", "León catorce",
/// "Bento dezesseis"). Depois de século/siglo, sempre cardinal
/// ("século vinte e um").
String _normalizarRomanos(String t, IdiomaLeitura idioma) {
  var r = t.replaceAllMapped(
    RegExp(r'\b(século|siglo)\s+(X{0,3}(?:IX|IV|V?I{0,3}))\b'),
    (m) {
      final valor = _romanos[m.group(2)];
      if (valor == null) return m.group(0)!;
      return '${m.group(1)} ${_cardinal(valor, idioma, feminino: false)}';
    },
  );
  r = r.replaceAllMapped(
    RegExp(
      r'(^|[^\p{L}])((?:[\p{Lu}][\p{Ll}]+)(?:\s+[\p{Lu}][\p{Ll}]+)?)\s+'
      r'(X{0,3}(?:IX|IV|V?I{0,3}))(?![\p{L}0-9])',
      unicode: true,
    ),
    (m) {
      final valor = _romanos[m.group(3)];
      if (valor == null) return m.group(0)!;
      final nome = m.group(2)!;
      final feminino = _femininos.contains(nome.split(' ').last);
      final falado = valor <= 10
          ? _ordinal(valor, idioma, feminino: feminino)
          : _cardinal(valor, idioma, feminino: feminino);
      // "etcétera" e afins já foram expandidos; nome comum em
      // início de frase seguido de romano é nome mesmo.
      return '${m.group(1)}$nome $falado';
    },
  );
  return r;
}

String _ordinal(int valor, IdiomaLeitura idioma, {required bool feminino}) {
  final es = idioma == IdiomaLeitura.espanol;
  const ptM = [
    'primeiro',
    'segundo',
    'terceiro',
    'quarto',
    'quinto',
    'sexto',
    'sétimo',
    'oitavo',
    'nono',
    'décimo',
  ];
  const esM = [
    'primero',
    'segundo',
    'tercero',
    'cuarto',
    'quinto',
    'sexto',
    'séptimo',
    'octavo',
    'noveno',
    'décimo',
  ];
  String comGenero(String palavra) =>
      feminino ? '${palavra.substring(0, palavra.length - 1)}a' : palavra;
  if (valor >= 1 && valor <= 10) {
    return comGenero((es ? esM : ptM)[valor - 1]);
  }
  // 11º em diante ("décimo primeiro", "vigésima segunda"): só
  // aparece em ordinal escrito com º/ª, romano de nome para em X.
  final dezenas = es
      ? {10: 'décimo', 20: 'vigésimo', 30: 'trigésimo'}
      : {10: 'décimo', 20: 'vigésimo', 30: 'trigésimo'};
  final dezena = (valor ~/ 10) * 10;
  final base = dezenas[dezena];
  if (base == null) return '$valor';
  final unidade = valor % 10;
  if (unidade == 0) return comGenero(base);
  return '${comGenero(base)} ${comGenero((es ? esM : ptM)[unidade - 1])}';
}

String _cardinal(int valor, IdiomaLeitura idioma, {required bool feminino}) {
  final es = idioma == IdiomaLeitura.espanol;
  if (valor <= 10) return _ordinal(valor, idioma, feminino: feminino);
  const pt = {
    11: 'onze',
    12: 'doze',
    13: 'treze',
    14: 'quatorze',
    15: 'quinze',
    16: 'dezesseis',
    17: 'dezessete',
    18: 'dezoito',
    19: 'dezenove',
    20: 'vinte',
    30: 'trinta',
  };
  const esMap = {
    11: 'once',
    12: 'doce',
    13: 'trece',
    14: 'catorce',
    15: 'quince',
    16: 'dieciséis',
    17: 'diecisiete',
    18: 'dieciocho',
    19: 'diecinueve',
    20: 'veinte',
    30: 'treinta',
  };
  final mapa = es ? esMap : pt;
  final direto = mapa[valor];
  if (direto != null) return direto;
  final dezena = (valor ~/ 10) * 10;
  final unidade = valor % 10;
  String unidadeFalada() {
    if (es) {
      return switch (unidade) {
        1 => feminino ? 'una' : 'uno',
        2 => 'dos',
        3 => 'tres',
        4 => 'cuatro',
        5 => 'cinco',
        6 => 'seis',
        7 => 'siete',
        8 => 'ocho',
        _ => 'nueve',
      };
    }
    return switch (unidade) {
      1 => feminino ? 'uma' : 'um',
      2 => feminino ? 'duas' : 'dois',
      3 => 'três',
      4 => 'quatro',
      5 => 'cinco',
      6 => 'seis',
      7 => 'sete',
      8 => 'oito',
      _ => 'nove',
    };
  }

  if (es && dezena == 20) {
    // veintiuno, veintidós, veintitrés, veintiséis…
    const acentuadas = {2: 'dós', 3: 'trés', 6: 'séis'};
    return 'veinti${acentuadas[unidade] ?? unidadeFalada()}';
  }
  return '${mapa[dezena]} ${es ? 'y' : 'e'} ${unidadeFalada()}';
}

// ---------------------------------------------------------------------------
// Frases e trechos
// ---------------------------------------------------------------------------

/// Abreviaturas cujo ponto não fecha frase (sem o ponto, em
/// minúsculas). "etc" só fecha quando vem maiúscula depois.
const _abreviaturasFrase = {
  'sr',
  'sra',
  'srta',
  'dr',
  'dra',
  'pe',
  'mons',
  'sto',
  'sta',
  'prof',
  'profa',
  'cf',
  'ex',
  'cap',
  'caps',
  'vol',
  'p',
  'pp',
  'v',
  'vv',
  'n',
  'art',
  'aprox',
  'séc',
  'sec',
  'ed',
  'trad',
  'org',
  'obs',
  'fig',
  'tab',
  'ir',
  'd',
  's',
  'jan',
  'fev',
  'mar',
  'abr',
  'mai',
  'jun',
  'jul',
  'ago',
  'set',
  'out',
  'nov',
  'dez',
  'dom',
  'seg',
  'ter',
  'qua',
  'qui',
  'sex',
  'sáb',
  'sab',
  'pág',
  'pag',
};

/// Divide [texto] em frases sem partir abreviaturas, iniciais
/// ("J. R. R. Tolkien"), decimais ("3.14") nem referência crua
/// ("Eclo 3,3-7.14-17a"). Parágrafo (linha em branco) também
/// fecha frase. Pontuação de fechamento e aspas de fechamento
/// ficam na frase que terminam.
List<String> frasesParaLeitura(String texto) {
  final frases = <String>[];
  final atual = StringBuffer();
  var i = 0;

  void fecha() {
    final frase = atual.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (frase.isNotEmpty) frases.add(frase);
    atual.clear();
  }

  bool ehLetra(String c) => RegExp(r'[\p{L}]', unicode: true).hasMatch(c);
  bool ehMaiuscula(String c) => RegExp(r'[\p{Lu}]', unicode: true).hasMatch(c);
  bool ehDigito(String c) => RegExp(r'\d').hasMatch(c);

  // Próximo caractere que não é espaço, a partir de [de].
  String? proximoUtil(int de) {
    var j = de;
    while (j < texto.length && ' \t'.contains(texto[j])) {
      j++;
    }
    return j < texto.length ? texto[j] : null;
  }

  while (i < texto.length) {
    final c = texto[i];

    // Parágrafo fecha a frase mesmo sem ponto.
    if (c == '\n') {
      var j = i;
      var quebras = 0;
      while (j < texto.length && ' \t\n'.contains(texto[j])) {
        if (texto[j] == '\n') quebras++;
        j++;
      }
      if (quebras >= 2) {
        fecha();
        i = j;
        continue;
      }
      atual.write(' ');
      i = j;
      continue;
    }

    if (c == '.' || c == '!' || c == '?' || c == '…') {
      // Reticências contam como um sinal só.
      var fim = i + 1;
      if (c == '.') {
        while (fim < texto.length && texto[fim] == '.') {
          fim++;
        }
      } else if (c == '!' || c == '?') {
        while (fim < texto.length && (texto[fim] == '!' || texto[fim] == '?')) {
          fim++;
        }
      }
      final reticencias = c == '…' || (c == '.' && fim - i >= 2);

      var fechaFrase = true;
      if (c == '.' && !reticencias) {
        final antes = atual.toString();
        final token = RegExp(
          r'([\p{L}]+)$',
          unicode: true,
        ).firstMatch(antes.trimRight())?.group(1);
        final proximo = proximoUtil(fim);
        if (i > 0 &&
            fim < texto.length &&
            ehDigito(texto[i - 1]) &&
            ehDigito(texto[fim])) {
          fechaFrase = false; // decimal, milhar, versículo cru
        } else if (token != null && token.length == 1 && ehMaiuscula(token)) {
          fechaFrase = false; // inicial de nome
        } else if (token != null &&
            _abreviaturasFrase.contains(token.toLowerCase())) {
          fechaFrase = false;
        } else if (token != null && token.toLowerCase() == 'etc') {
          fechaFrase =
              proximo == null || ehMaiuscula(proximo) || ehDigito(proximo);
        } else if (proximo != null &&
            ehLetra(proximo) &&
            !ehMaiuscula(proximo)) {
          fechaFrase = false; // "ex. de", continuação em minúscula
        }
      } else {
        // ! ? … com continuação em minúscula ("— Vem? perguntou")
        // não partem a frase.
        final proximo = proximoUtil(fim);
        if (proximo != null && ehLetra(proximo) && !ehMaiuscula(proximo)) {
          fechaFrase = false;
        }
      }

      atual.write(texto.substring(i, fim));
      i = fim;
      if (fechaFrase) {
        // Aspas/parênteses de fechamento ficam nesta frase.
        while (i < texto.length && '"”’»)]'.contains(texto[i])) {
          atual.write(texto[i]);
          i++;
        }
        fecha();
      }
      continue;
    }

    atual.write(c);
    i++;
  }
  fecha();
  return frases;
}

/// Quebra [texto] (cru ou já normalizado) em trechos de
/// [minimo] a [maximo] caracteres, juntando frases inteiras.
/// Frase maior que [maximo] é partida em pedaços equilibrados,
/// de preferência em vírgula/ponto e vírgula/dois-pontos/travessão,
/// nunca logo depois de abreviatura ou inicial. O último trecho
/// (e frase curta isolada entre frases longas) pode ficar abaixo
/// de [minimo]: a meta não vale partir frase à toa.
List<String> dividirEmTrechos(
  String texto, {
  int minimo = 80,
  int maximo = 180,
}) {
  if (minimo <= 0 || maximo < minimo) {
    throw ArgumentError('minimo/maximo inválidos: $minimo/$maximo');
  }
  final unidades = <String>[];
  for (final frase in frasesParaLeitura(texto)) {
    if (frase.length <= maximo) {
      unidades.add(frase);
    } else {
      unidades.addAll(_dividirFraseLonga(frase, minimo, maximo));
    }
  }
  if (unidades.isEmpty) return const [];
  return _empacotar(unidades, minimo, maximo);
}

/// Atalho do caminho normal: normaliza para fala e já divide.
List<String> trechosParaLeitura(
  String texto, {
  IdiomaLeitura idioma = IdiomaLeitura.portugues,
  int minimo = 80,
  int maximo = 180,
}) => dividirEmTrechos(
  normalizarParaFala(texto, idioma: idioma),
  minimo: minimo,
  maximo: maximo,
);

/// Frase longa vira pedaços equilibrados (190 caracteres viram
/// dois de ~95, não 180 + 10), cortando perto do alvo.
List<String> _dividirFraseLonga(String frase, int minimo, int maximo) {
  final pedacos = <String>[];
  var resto = frase.trim();
  while (resto.length > maximo) {
    final quantos = (resto.length / maximo).ceil();
    final alvo = resto.length ~/ quantos;
    // Janela viável: pedaço até maximo e resto cabendo nos
    // pedaços que faltam.
    final tetoResto = (quantos - 1) * maximo + (quantos - 1);
    var corte = -1;
    var melhorNota = double.infinity;
    for (var i = 1; i < resto.length && i <= maximo; i++) {
      if (resto[i] != ' ') continue;
      if (resto.length - i - 1 > tetoResto) continue;
      final antes = resto.substring(0, i).trimRight();
      final ultimaPalavra = antes.split(' ').last;
      // Nunca cortar logo depois de abreviatura/inicial: o
      // trecho seguinte começaria órfão do que ela anuncia.
      final semPonto = ultimaPalavra.replaceAll('.', '').toLowerCase();
      if (ultimaPalavra.endsWith('.') &&
          (_abreviaturasFrase.contains(semPonto) ||
              ultimaPalavra.length == 2)) {
        continue;
      }
      var nota = (i - alvo).abs().toDouble();
      // Preferência por pausa natural perto do alvo.
      if (antes.endsWith(',') ||
          antes.endsWith(';') ||
          antes.endsWith(':') ||
          antes.endsWith('—') ||
          antes.endsWith('–')) {
        nota -= minimo / 4;
      }
      if (nota < melhorNota) {
        melhorNota = nota;
        corte = i;
      }
    }
    if (corte <= 0) {
      // Palavra única maior que o teto: corte forçado.
      pedacos.add(resto.substring(0, maximo));
      resto = resto.substring(maximo).trimLeft();
    } else {
      pedacos.add(resto.substring(0, corte).trim());
      resto = resto.substring(corte + 1).trimLeft();
    }
  }
  if (resto.isNotEmpty) pedacos.add(resto);
  return pedacos;
}

/// Empacota unidades em trechos por programação dinâmica:
/// penaliza trecho abaixo do mínimo (o último, menos) e desvio
/// do meio da faixa, sem nunca passar do máximo.
List<String> _empacotar(List<String> unidades, int minimo, int maximo) {
  final n = unidades.length;
  final ideal = (minimo + maximo) / 2;
  final custo = List<double>.filled(n + 1, double.infinity);
  final proximoCorte = List<int>.filled(n + 1, n);
  custo[n] = 0;
  for (var i = n - 1; i >= 0; i--) {
    var comprimento = 0;
    for (var j = i; j < n; j++) {
      comprimento += unidades[j].length + (j > i ? 1 : 0);
      if (comprimento > maximo) break;
      final ultimo = j == n - 1;
      var penalidade = (comprimento - ideal) * (comprimento - ideal) / 100;
      if (comprimento < minimo) {
        final falta = (minimo - comprimento).toDouble();
        penalidade += falta * falta * (ultimo ? 0.5 : 4);
      }
      final total = penalidade + custo[j + 1];
      if (total < custo[i]) {
        custo[i] = total;
        proximoCorte[i] = j + 1;
      }
    }
  }
  final trechos = <String>[];
  var i = 0;
  while (i < n) {
    final j = proximoCorte[i];
    trechos.add(unidades.sublist(i, j).join(' '));
    i = j;
  }
  return trechos;
}

// ---------------------------------------------------------------------------
// Controlador da fila
// ---------------------------------------------------------------------------

/// Fila de leitura com dono e estados, sobre uma voz injetável.
///
/// [ler] normaliza, divide e fala trecho a trecho; uma leitura
/// nova toma o lugar da anterior (a voz é parada antes). Só o
/// [SituacaoAudioLeitura.dono] pausa/retoma/para a própria
/// leitura — passar o dono errado devolve `false` e não mexe em
/// nada, para uma tela não calar a leitura de outra ao fechar.
/// Falha da voz vira estado [EstadoAudioLeitura.erro] com a
/// falha em [SituacaoAudioLeitura.erro]; [ler] não lança por
/// isso. [parar] nunca lança: parar é sempre seguro.
class ControladorAudioLeitura {
  ControladorAudioLeitura({
    required this._voz,
    this.minimo = 80,
    this.maximo = 180,
  });

  final VozAudioLeitura _voz;
  final int minimo;
  final int maximo;

  final _mudancas = StreamController<SituacaoAudioLeitura>.broadcast();
  SituacaoAudioLeitura _situacao = const SituacaoAudioLeitura();

  /// Geração da leitura: parar, trocar de leitura ou descartar
  /// invalida qualquer `falar` ainda pendente.
  int _geracao = 0;
  bool _descartado = false;

  SituacaoAudioLeitura get situacao => _situacao;
  Stream<SituacaoAudioLeitura> get mudancas => _mudancas.stream;
  bool ehDono(String dono) => _situacao.dono == dono;

  void _emitir(SituacaoAudioLeitura nova) {
    if (nova == _situacao) return;
    _situacao = nova;
    if (!_mudancas.isClosed) _mudancas.add(nova);
  }

  /// Lê [texto] para [dono]. Texto que some na normalização
  /// (só hashtag/URL) deixa a fila parada, sem dono.
  Future<void> ler(
    String texto, {
    required String dono,
    IdiomaLeitura idioma = IdiomaLeitura.portugues,
  }) async {
    if (_descartado) throw StateError('Controlador já descartado.');
    final geracao = ++_geracao;
    if (_situacao.ativo) {
      try {
        await _voz.parar();
      } catch (_) {
        // Trocar de leitura nunca trava na voz anterior.
      }
      if (geracao != _geracao) return;
    }
    final trechos = trechosParaLeitura(
      texto,
      idioma: idioma,
      minimo: minimo,
      maximo: maximo,
    );
    if (trechos.isEmpty) {
      _emitir(const SituacaoAudioLeitura());
      return;
    }
    _emitir(
      SituacaoAudioLeitura(
        estado: EstadoAudioLeitura.falando,
        dono: dono,
        totalTrechos: trechos.length,
        trechoAtual: trechos.first,
      ),
    );
    for (var i = 0; i < trechos.length; i++) {
      if (geracao != _geracao) return;
      _emitir(
        _situacao._copia(
          estado: EstadoAudioLeitura.falando,
          indiceAtual: i,
          trechoAtual: trechos[i],
          limparErro: true,
        ),
      );
      try {
        await _voz.falar(trechos[i], idioma: idioma);
      } catch (erro) {
        if (geracao != _geracao) return;
        _emitir(_situacao._copia(estado: EstadoAudioLeitura.erro, erro: erro));
        return;
      }
      if (geracao != _geracao) return;
    }
    _emitir(
      _situacao._copia(
        estado: EstadoAudioLeitura.concluido,
        indiceAtual: trechos.length,
        limparTrecho: true,
        limparErro: true,
      ),
    );
  }

  bool _donoConfere(String? dono) => dono == null || dono == _situacao.dono;

  /// Pausa a fala no meio do trecho. `false` se não estava
  /// falando, se o dono não confere ou se a voz falhou (aí o
  /// estado vira erro).
  Future<bool> pausar({String? dono}) async {
    if (!_situacao.falando || !_donoConfere(dono)) return false;
    final geracao = _geracao;
    _emitir(_situacao._copia(estado: EstadoAudioLeitura.pausado));
    try {
      await _voz.pausar();
    } catch (erro) {
      if (geracao == _geracao) {
        _emitir(_situacao._copia(estado: EstadoAudioLeitura.erro, erro: erro));
      }
      return false;
    }
    return geracao == _geracao;
  }

  /// Retoma de onde pausou. Mesmas regras de [pausar].
  Future<bool> retomar({String? dono}) async {
    if (!_situacao.pausado || !_donoConfere(dono)) return false;
    final geracao = _geracao;
    _emitir(_situacao._copia(estado: EstadoAudioLeitura.falando));
    try {
      await _voz.retomar();
    } catch (erro) {
      if (geracao == _geracao) {
        _emitir(_situacao._copia(estado: EstadoAudioLeitura.erro, erro: erro));
      }
      return false;
    }
    return geracao == _geracao;
  }

  /// Botão único de pausa: pausa se falando, retoma se pausado.
  Future<bool> alternarPausa({String? dono}) =>
      _situacao.pausado ? retomar(dono: dono) : pausar(dono: dono);

  /// Para e limpa a fila. Com [dono] errado, não mexe em nada e
  /// devolve `false`. Nunca lança.
  Future<bool> parar({String? dono}) async {
    if (!_donoConfere(dono)) return false;
    if (_situacao.estado == EstadoAudioLeitura.parado) return true;
    final estavaAtivo = _situacao.ativo;
    _geracao++;
    _emitir(const SituacaoAudioLeitura());
    if (estavaAtivo) {
      try {
        await _voz.parar();
      } catch (_) {
        // Parar nunca quebra quem chamou.
      }
    }
    return true;
  }

  /// Encerra o controlador: para a voz e fecha o fluxo.
  Future<void> dispose() async {
    if (_descartado) return;
    _descartado = true;
    await parar();
    await _mudancas.close();
  }
}
