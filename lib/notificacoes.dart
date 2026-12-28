/// Notificações do Verbum Logos Dabar, por tipos: Orações
/// (rotina do dia), Liturgia (a da manhã) e Atualização (aviso
/// de versão nova disponível).
///
/// Rotina de orações recomendada (Cainã, 2026-12-22): guia ao
/// longo do dia com horários tradicionais — Angelus às 06:00,
/// 12:00 e 18:00 (no Tempo Pascal, Regina Caeli), Hora da
/// Misericórdia às 15:00 — sem ser Liturgia das Horas. Só o
/// Angelus do meio-dia nasce ligado, como ele pediu; o resto do
/// plano vem marcado como recomendado, desligado, para ele ligar
/// o que quiser.
///
/// Liturgia da manhã: nasce ligada às 07:00, com horário
/// configurável nas Configurações. O corpo traz a celebração do
/// dia, a referência do Evangelho, o santo do dia (sem repetir
/// quando a celebração já é ele) e a palavra do dia — em
/// português, o primeiro versículo do Evangelho, lido da
/// Bíblia embutida; em espanhol, a palavra sorteada de
/// `palavra_dia.dart`, que já nasce em espanhol. Expandido
/// (BigText), o aviso mostra o corpo inteiro.
///
/// Sem servidor: agenda os próximos 30 dias no próprio aparelho
/// (o corpo da Liturgia e o Angelus/Regina Caeli mudam com o dia)
/// e reagenda a cada abertura do app, então a fila nunca acaba.
/// Agendamento inexato de propósito, como nos avisos de
/// celebração. Tocando no aviso, abre direto o destino dele.
///
/// Idioma: títulos e rótulos seguem o idioma do app (PT/ES). O
/// dado da Liturgia — celebração, santo, versículo — continua em
/// português, porque é assim que ele existe no app; nada aqui
/// finge tradução dele.
///
/// O plugin é o compartilhado de `avisos.dart`
/// ([PluginNotificacoes]): inicialização única para celebrações,
/// rotina, Liturgia e atualização, com um só toque despachado
/// para o destino certo.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import 'avisos.dart';
import 'biblia.dart';
import 'idioma.dart';
import 'liturgia.dart';
import 'palavra_dia.dart';
import 'theme.dart';

/// Tipos agendáveis. Os três primeiros já existiam — a ordem não
/// muda, porque o índice entra no id da notificação.
enum TipoNotificacao {
  liturgia,
  terco,
  exame,
  oferecimento,
  angelusManha,
  angelusMeioDia,
  misericordia,
  angelusTarde,
}

extension TipoNotificacaoRotina on TipoNotificacao {
  /// Nome na rotina do dia.
  String get nome => switch (this) {
    TipoNotificacao.liturgia => 'Liturgia do dia',
    TipoNotificacao.terco => 'Terço',
    TipoNotificacao.exame => 'Exame da noite',
    TipoNotificacao.oferecimento => 'Oferecimento do dia',
    TipoNotificacao.angelusManha => 'Angelus da manhã',
    TipoNotificacao.angelusMeioDia => 'Angelus',
    TipoNotificacao.misericordia => 'Hora da Misericórdia',
    TipoNotificacao.angelusTarde => 'Angelus da tarde',
  };

  /// Nombre en la rutina del día.
  String get nomeEs => switch (this) {
    TipoNotificacao.liturgia => 'Liturgia del día',
    TipoNotificacao.terco => 'Rosario',
    TipoNotificacao.exame => 'Examen de la noche',
    TipoNotificacao.oferecimento => 'Ofrecimiento del día',
    TipoNotificacao.angelusManha => 'Ángelus de la mañana',
    TipoNotificacao.angelusMeioDia => 'Ángelus',
    TipoNotificacao.misericordia => 'Hora de la Misericordia',
    TipoNotificacao.angelusTarde => 'Ángelus de la tarde',
  };

  /// Nome no idioma do app.
  String get nomeAtual => emEspanhol ? nomeEs : nome;

  /// Oração que o item abre ao tocar (null = tela própria).
  String? get oracaoId => switch (this) {
    TipoNotificacao.oferecimento => 'oferecimento-do-dia',
    TipoNotificacao.angelusManha ||
    TipoNotificacao.angelusMeioDia ||
    TipoNotificacao.angelusTarde => 'angelus',
    TipoNotificacao.misericordia => 'hora-da-misericordia',
    TipoNotificacao.exame => 'exame-da-noite',
    TipoNotificacao.liturgia || TipoNotificacao.terco => null,
  };

  bool get ehAngelus =>
      this == TipoNotificacao.angelusManha ||
      this == TipoNotificacao.angelusMeioDia ||
      this == TipoNotificacao.angelusTarde;

  /// Item do plano recomendado (marcado na rotina). Os Angelus
  /// da manhã e da tarde são opcionais: o do meio-dia é o que o
  /// Cainã pediu ligado, e às 18:00 o plano traz o Terço.
  bool get recomendado => switch (this) {
    TipoNotificacao.angelusManha || TipoNotificacao.angelusTarde => false,
    _ => true,
  };
}

/// No Tempo Pascal o Angelus dá lugar ao Regina Caeli.
bool ehTempoPascal(DateTime dia) => liturgiaDoDia(dia).tempo == 'Tempo Pascal';

class PreferenciasNotificacao {
  const PreferenciasNotificacao({
    this.liturgia = true,
    this.terco = false,
    this.exame = false,
    this.oferecimento = false,
    this.angelusManha = false,
    this.angelusMeioDia = true,
    this.misericordia = false,
    this.angelusTarde = false,
    this.atualizacaoDisponivel = true,
    this.horaLiturgia = 7 * 60,
    this.horaTerco = 18 * 60,
    this.horaExame = 21 * 60 + 30,
    this.horaOferecimento = 6 * 60 + 30,
    this.horaAngelusManha = 6 * 60,
    this.horaAngelusMeioDia = 12 * 60,
    this.horaMisericordia = 15 * 60,
    this.horaAngelusTarde = 18 * 60,
  });

  final bool liturgia;
  final bool terco;
  final bool exame;
  final bool oferecimento;
  final bool angelusManha;
  final bool angelusMeioDia;
  final bool misericordia;
  final bool angelusTarde;

  /// Avisa quando há versão nova do Dabar para baixar.
  final bool atualizacaoDisponivel;

  /// Minutos desde a meia-noite.
  final int horaLiturgia;
  final int horaTerco;
  final int horaExame;
  final int horaOferecimento;
  final int horaAngelusManha;
  final int horaAngelusMeioDia;
  final int horaMisericordia;
  final int horaAngelusTarde;

  bool ligada(TipoNotificacao tipo) => switch (tipo) {
    TipoNotificacao.liturgia => liturgia,
    TipoNotificacao.terco => terco,
    TipoNotificacao.exame => exame,
    TipoNotificacao.oferecimento => oferecimento,
    TipoNotificacao.angelusManha => angelusManha,
    TipoNotificacao.angelusMeioDia => angelusMeioDia,
    TipoNotificacao.misericordia => misericordia,
    TipoNotificacao.angelusTarde => angelusTarde,
  };

  int hora(TipoNotificacao tipo) => switch (tipo) {
    TipoNotificacao.liturgia => horaLiturgia,
    TipoNotificacao.terco => horaTerco,
    TipoNotificacao.exame => horaExame,
    TipoNotificacao.oferecimento => horaOferecimento,
    TipoNotificacao.angelusManha => horaAngelusManha,
    TipoNotificacao.angelusMeioDia => horaAngelusMeioDia,
    TipoNotificacao.misericordia => horaMisericordia,
    TipoNotificacao.angelusTarde => horaAngelusTarde,
  };

  PreferenciasNotificacao copiar({
    bool? liturgia,
    bool? terco,
    bool? exame,
    bool? oferecimento,
    bool? angelusManha,
    bool? angelusMeioDia,
    bool? misericordia,
    bool? angelusTarde,
    bool? atualizacaoDisponivel,
    int? horaLiturgia,
    int? horaTerco,
    int? horaExame,
    int? horaOferecimento,
    int? horaAngelusManha,
    int? horaAngelusMeioDia,
    int? horaMisericordia,
    int? horaAngelusTarde,
  }) => PreferenciasNotificacao(
    liturgia: liturgia ?? this.liturgia,
    terco: terco ?? this.terco,
    exame: exame ?? this.exame,
    oferecimento: oferecimento ?? this.oferecimento,
    angelusManha: angelusManha ?? this.angelusManha,
    angelusMeioDia: angelusMeioDia ?? this.angelusMeioDia,
    misericordia: misericordia ?? this.misericordia,
    angelusTarde: angelusTarde ?? this.angelusTarde,
    atualizacaoDisponivel: atualizacaoDisponivel ?? this.atualizacaoDisponivel,
    horaLiturgia: horaLiturgia ?? this.horaLiturgia,
    horaTerco: horaTerco ?? this.horaTerco,
    horaExame: horaExame ?? this.horaExame,
    horaOferecimento: horaOferecimento ?? this.horaOferecimento,
    horaAngelusManha: horaAngelusManha ?? this.horaAngelusManha,
    horaAngelusMeioDia: horaAngelusMeioDia ?? this.horaAngelusMeioDia,
    horaMisericordia: horaMisericordia ?? this.horaMisericordia,
    horaAngelusTarde: horaAngelusTarde ?? this.horaAngelusTarde,
  );

  PreferenciasNotificacao copiarTipo(
    TipoNotificacao tipo, {
    bool? ligado,
    int? hora,
  }) => switch (tipo) {
    TipoNotificacao.liturgia => copiar(liturgia: ligado, horaLiturgia: hora),
    TipoNotificacao.terco => copiar(terco: ligado, horaTerco: hora),
    TipoNotificacao.exame => copiar(exame: ligado, horaExame: hora),
    TipoNotificacao.oferecimento => copiar(
      oferecimento: ligado,
      horaOferecimento: hora,
    ),
    TipoNotificacao.angelusManha => copiar(
      angelusManha: ligado,
      horaAngelusManha: hora,
    ),
    TipoNotificacao.angelusMeioDia => copiar(
      angelusMeioDia: ligado,
      horaAngelusMeioDia: hora,
    ),
    TipoNotificacao.misericordia => copiar(
      misericordia: ligado,
      horaMisericordia: hora,
    ),
    TipoNotificacao.angelusTarde => copiar(
      angelusTarde: ligado,
      horaAngelusTarde: hora,
    ),
  };

  static Future<PreferenciasNotificacao> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferenciasNotificacao(
      liturgia: prefs.getBool('notif_liturgia') ?? true,
      terco: prefs.getBool('notif_terco') ?? false,
      exame: prefs.getBool('notif_exame') ?? false,
      oferecimento: prefs.getBool('notif_oferecimento') ?? false,
      angelusManha: prefs.getBool('notif_angelus_manha') ?? false,
      angelusMeioDia: prefs.getBool('notif_angelus_meio_dia') ?? true,
      misericordia: prefs.getBool('notif_misericordia') ?? false,
      angelusTarde: prefs.getBool('notif_angelus_tarde') ?? false,
      atualizacaoDisponivel:
          prefs.getBool('notif_atualizacao_disponivel') ?? true,
      horaLiturgia: prefs.getInt('notif_hora_liturgia') ?? 7 * 60,
      horaTerco: prefs.getInt('notif_hora_terco') ?? 18 * 60,
      horaExame: prefs.getInt('notif_hora_exame') ?? 21 * 60 + 30,
      horaOferecimento: prefs.getInt('notif_hora_oferecimento') ?? 6 * 60 + 30,
      horaAngelusManha: prefs.getInt('notif_hora_angelus_manha') ?? 6 * 60,
      horaAngelusMeioDia:
          prefs.getInt('notif_hora_angelus_meio_dia') ?? 12 * 60,
      horaMisericordia: prefs.getInt('notif_hora_misericordia') ?? 15 * 60,
      horaAngelusTarde: prefs.getInt('notif_hora_angelus_tarde') ?? 18 * 60,
    );
  }

  Future<void> salvar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_liturgia', liturgia);
    await prefs.setBool('notif_terco', terco);
    await prefs.setBool('notif_exame', exame);
    await prefs.setBool('notif_oferecimento', oferecimento);
    await prefs.setBool('notif_angelus_manha', angelusManha);
    await prefs.setBool('notif_angelus_meio_dia', angelusMeioDia);
    await prefs.setBool('notif_misericordia', misericordia);
    await prefs.setBool('notif_angelus_tarde', angelusTarde);
    await prefs.setBool('notif_atualizacao_disponivel', atualizacaoDisponivel);
    await prefs.setInt('notif_hora_liturgia', horaLiturgia);
    await prefs.setInt('notif_hora_terco', horaTerco);
    await prefs.setInt('notif_hora_exame', horaExame);
    await prefs.setInt('notif_hora_oferecimento', horaOferecimento);
    await prefs.setInt('notif_hora_angelus_manha', horaAngelusManha);
    await prefs.setInt('notif_hora_angelus_meio_dia', horaAngelusMeioDia);
    await prefs.setInt('notif_hora_misericordia', horaMisericordia);
    await prefs.setInt('notif_hora_angelus_tarde', horaAngelusTarde);
  }
}

class NotificacaoPlanejada {
  const NotificacaoPlanejada({
    required this.id,
    required this.quando,
    required this.titulo,
    required this.corpo,
    required this.payload,
    this.oracao = false,
  });
  final int id;
  final DateTime quando;
  final String titulo;
  final String corpo;

  /// Para onde o toque leva: `oracao:<id>`, `liturgia`, `terco`.
  final String payload;

  /// Canal próprio das orações da rotina.
  final bool oracao;
}

/// Ids fixos, longe dos avisos de celebração: tipo × 1000 + dia.
int idNotificacao(TipoNotificacao tipo, int dia) =>
    910000 + tipo.index * 1000 + dia;

String formatarHora(int minutos) =>
    '${(minutos ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutos % 60).toString().padLeft(2, '0')}';

/// O santo já é a celebração do dia? "Santo Estêvão, primeiro
/// mártir" como título e como santo não entra duas vezes no
/// corpo. Compara sem acento nem caixa, e um contendo o outro
/// também conta ("São João, evangelista" dentro de um título
/// maior, ou o contrário).
bool santoJaEhCelebracao(String titulo, String santo) {
  final t = normalizarTexto(titulo).trim();
  final s = normalizarTexto(santo).trim();
  if (t.isEmpty || s.isEmpty) return false;
  if (t == s || t.contains(s) || s.contains(t)) return true;
  // Núcleo do nome, sem o aposto: "São João" dentro de um
  // título maior já é o santo, mesmo com ", evangelista" fora.
  final nucleoSanto = s.split(',').first.trim();
  final nucleoTitulo = t.split(',').first.trim();
  return (nucleoSanto.length > 3 && t.contains(nucleoSanto)) ||
      (nucleoTitulo.length > 3 && s.contains(nucleoTitulo));
}

/// Palavra do dia para o corpo do aviso. Em português, o
/// primeiro versículo do Evangelho do dia, da Bíblia
/// embutida. Em espanhol, a palavra sorteada de
/// `palavra_dia.dart`, que já nasce em espanhol — melhor uma
/// palavra de verdade na língua da pessoa que o versículo do
/// Evangelho em português com rótulo espanhol. Sem Bíblia em
/// português, não há palavra: o corpo segue com celebração,
/// Evangelho e santo, sem inventar texto.
({String texto, String referencia})? _palavraDoAviso(
  DateTime dia,
  LeituraLiturgica? evangelho, {
  required bool espanhol,
  Biblia? biblia,
}) {
  if (espanhol) {
    final palavra = palavraDoDia(dia);
    return (texto: palavra.textoEs, referencia: palavra.referenciaEs);
  }
  if (biblia != null && evangelho != null) {
    final versiculos = biblia.resolver(evangelho.referencia);
    if (versiculos.isNotEmpty) {
      final primeiro = versiculos.first;
      return (texto: primeiro.texto.trim(), referencia: primeiro.referencia);
    }
  }
  if (biblia != null) {
    final palavra = palavraDoDia(dia);
    final texto = palavra.textoPt(biblia);
    final referencia = palavra.referenciaPt(biblia);
    if (texto != null && referencia != null) {
      return (texto: texto.trim(), referencia: referencia);
    }
  }
  return null;
}

/// Versículo longo não estoura o aviso: corta com reticências,
/// que é corte honesto de prévia, não texto alterado.
String _resumirPalavra(String texto, {int maximo = 280}) {
  final limpo = texto.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (limpo.length <= maximo) return limpo;
  final corte = limpo.lastIndexOf(' ', maximo);
  return '${limpo.substring(0, corte > 0 ? corte : maximo).trim()}…';
}

/// Título e corpo da Liturgia da manhã de um dia: celebração,
/// Evangelho, santo do dia sem duplicar e palavra do dia, uma
/// parte por linha (o BigText mostra tudo ao expandir).
///
/// Rótulos no idioma pedido; celebração e santo são o dado
/// em português do app, sem fingir tradução, e a palavra em
/// espanhol é a sorteada, espanhola de verdade. [biblia]
/// entra de quem agenda (já carregada); sem ela, o corpo em
/// português sai sem a palavra.
(String, String) textoLiturgia(DateTime dia, {bool? espanhol, Biblia? biblia}) {
  final es = espanhol ?? emEspanhol;
  final l = liturgiaDoDia(dia);
  final evangelho = l.leituras
      .where((leitura) => leitura.rotulo.toLowerCase().contains('evangelho'))
      .firstOrNull;
  final palavra = _palavraDoAviso(dia, evangelho, espanhol: es, biblia: biblia);
  final partes = [
    l.titulo,
    if (evangelho != null)
      '${es ? 'Evangelio' : 'Evangelho'}: ${evangelho.referencia}',
    if (l.santo.isNotEmpty && !santoJaEhCelebracao(l.titulo, l.santo))
      '${es ? 'Santo del día' : 'Santo do dia'}: ${l.santo}',
    if (palavra != null)
      '${es ? 'Palabra del día' : 'Palavra do dia'}: '
          '“${_resumirPalavra(palavra.texto)}” — ${palavra.referencia}',
  ];
  return (es ? 'Liturgia del día' : 'Liturgia do dia', partes.join('\n'));
}

/// Título, corpo e destino de um item da rotina num dia dado.
/// No Tempo Pascal, os horários do Angelus viram Regina Caeli.
(String, String, String) textoRotina(
  TipoNotificacao tipo,
  DateTime dia, {
  bool? espanhol,
  Biblia? biblia,
}) {
  final es = espanhol ?? emEspanhol;
  if (tipo.ehAngelus && ehTempoPascal(dia)) {
    return (
      'Regina Caeli',
      es
          ? 'Reina del cielo, alégrate, aleluya.'
          : 'Rainha do céu, alegrai-vos, aleluia.',
      'oracao:regina-caeli',
    );
  }
  return switch (tipo) {
    TipoNotificacao.liturgia => (
      textoLiturgia(dia, espanhol: es, biblia: biblia).$1,
      textoLiturgia(dia, espanhol: es, biblia: biblia).$2,
      'liturgia',
    ),
    TipoNotificacao.terco => (
      es ? 'Hora del rosario' : 'Hora do terço',
      es
          ? 'Reza el rosario de hoy con tus intenciones.'
          : 'Reza o terço de hoje com as tuas intenções.',
      'terco',
    ),
    TipoNotificacao.exame => (
      es ? 'Examen de la noche' : 'Exame da noite',
      es
          ? 'Revisa el día ante Dios antes de dormir.'
          : 'Revê o dia diante de Deus antes de dormir.',
      'oracao:exame-da-noite',
    ),
    TipoNotificacao.oferecimento => (
      es ? 'Ofrecimiento del día' : 'Oferecimento do dia',
      es
          ? 'Ofrece a Dios las oraciones, obras, alegrías y '
                'sufrimientos de hoy.'
          : 'Oferece a Deus as orações, obras, alegrias e '
                'sofrimentos de hoje.',
      'oracao:oferecimento-do-dia',
    ),
    TipoNotificacao.angelusManha ||
    TipoNotificacao.angelusMeioDia ||
    TipoNotificacao.angelusTarde => (
      es ? 'Ángelus' : 'Angelus',
      es
          ? 'El ángel del Señor anunció a María.'
          : 'O anjo do Senhor anunciou a Maria.',
      'oracao:angelus',
    ),
    TipoNotificacao.misericordia => (
      es ? 'Hora de la Misericordia' : 'Hora da Misericórdia',
      es ? 'Jesús, en ti confío.' : 'Jesus, eu confio em vós.',
      'oracao:hora-da-misericordia',
    ),
  };
}

/// Plano puro (testável): próximos [dias] dias de cada tipo ligado,
/// só momentos futuros.
List<NotificacaoPlanejada> planejarNotificacoes(
  PreferenciasNotificacao prefs, {
  DateTime? agora,
  int dias = 30,
  bool? espanhol,
  Biblia? biblia,
}) {
  final base = agora ?? DateTime.now();
  final plano = <NotificacaoPlanejada>[];
  for (final tipo in TipoNotificacao.values) {
    if (!prefs.ligada(tipo)) continue;
    final minutos = prefs.hora(tipo);
    for (var d = 0; d < dias; d++) {
      final dia = DateTime(base.year, base.month, base.day + d);
      final quando = DateTime(
        dia.year,
        dia.month,
        dia.day,
        minutos ~/ 60,
        minutos % 60,
      );
      if (!quando.isAfter(base)) continue;
      final (titulo, corpo, payload) = textoRotina(
        tipo,
        dia,
        espanhol: espanhol,
        biblia: biblia,
      );
      plano.add(
        NotificacaoPlanejada(
          id: idNotificacao(tipo, d),
          quando: quando,
          titulo: titulo,
          corpo: corpo,
          payload: payload,
          oracao: tipo != TipoNotificacao.liturgia,
        ),
      );
    }
  }
  plano.sort((a, b) => a.quando.compareTo(b.quando));
  return plano;
}

/// Versão já avisada na notificação de atualização, para não
/// repetir o mesmo aviso a cada abertura.
const chaveVersaoAtualizacaoAvisada = 'notif_atualizacao_versao_avisada';

/// Para onde o toque num aviso leva, pelo payload dele.
enum DestinoNotificacao { liturgia, terco, oracao, atualizacao, desconhecido }

/// Lê o payload de um aviso: `liturgia`, `terco`,
/// `oracao:<id>` ou `atualizacao:<versão>`. Qualquer outra
/// coisa — payload antigo, vazio, ou o id da preparação dos
/// avisos de celebração (`avisos.dart`), que não têm tela
/// própria registrada — é [DestinoNotificacao.desconhecido]:
/// o toque só abre o app, sem inventar destino.
({DestinoNotificacao destino, String? valor}) interpretarPayloadNotificacao(
  String? payload,
) {
  final limpo = (payload ?? '').trim();
  if (limpo == 'liturgia') {
    return (destino: DestinoNotificacao.liturgia, valor: null);
  }
  if (limpo == 'terco') {
    return (destino: DestinoNotificacao.terco, valor: null);
  }
  if (limpo.startsWith('oracao:') && limpo.length > 'oracao:'.length) {
    return (
      destino: DestinoNotificacao.oracao,
      valor: limpo.substring('oracao:'.length),
    );
  }
  if (limpo.startsWith('atualizacao:') &&
      limpo.length > 'atualizacao:'.length) {
    return (
      destino: DestinoNotificacao.atualizacao,
      valor: limpo.substring('atualizacao:'.length),
    );
  }
  return (destino: DestinoNotificacao.desconhecido, valor: null);
}

class NotificacoesDabar {
  NotificacoesDabar._();
  static final instancia = NotificacoesDabar._();

  /// Quem abre a oração ao tocar no aviso da rotina. Recebe o
  /// id da oração (`angelus`, `regina-caeli`, ...).
  static void Function(String oracaoId)? aoTocarOracao;

  /// Quem abre a Liturgia / o terço ao tocar no aviso.
  static void Function()? aoTocarLiturgia;
  static void Function()? aoTocarTerco;

  /// Quem abre a tela de atualização ao tocar no aviso de
  /// versão nova. Recebe a versão avisada (ex.: `2.32.0+62`).
  static void Function(String versao)? aoTocarAtualizacao;

  FlutterLocalNotificationsPlugin get _plugin =>
      PluginNotificacoes.instancia.plugin;

  bool get _suportado => PluginNotificacoes.instancia.suportado;

  /// Toque que chegou antes de quem abre a tela ser registrado
  /// (app lançado pelo aviso): fica guardado para
  /// [processarToqueInicial] despachar depois do registro, em
  /// vez de se perder.
  String? _payloadPendente;

  /// Abre o destino do aviso tocado. Destino conhecido sem
  /// quem abra registrado ainda fica pendente; destino
  /// desconhecido só abre o app.
  void _despachar(String payload) {
    final interpretado = interpretarPayloadNotificacao(payload);
    switch (interpretado.destino) {
      case DestinoNotificacao.liturgia:
        final abrir = aoTocarLiturgia;
        if (abrir == null) {
          _payloadPendente = payload;
        } else {
          abrir();
        }
      case DestinoNotificacao.terco:
        final abrir = aoTocarTerco;
        if (abrir == null) {
          _payloadPendente = payload;
        } else {
          abrir();
        }
      case DestinoNotificacao.oracao:
        final abrir = aoTocarOracao;
        if (abrir == null) {
          _payloadPendente = payload;
        } else {
          abrir(interpretado.valor!);
        }
      case DestinoNotificacao.atualizacao:
        final abrir = aoTocarAtualizacao;
        if (abrir == null) {
          _payloadPendente = payload;
        } else {
          abrir(interpretado.valor ?? '');
        }
      case DestinoNotificacao.desconhecido:
        break;
    }
  }

  /// Inicialização única do plugin, dividida com os avisos de
  /// celebração: registra este despacho como destino do toque,
  /// tenha quem for inicializado primeiro.
  Future<bool> _inicializar() =>
      PluginNotificacoes.instancia.inicializar(aoTocar: _despachar);

  /// Abre o destino do aviso que lançou o app, se houve. O main
  /// chama depois de registrar os `aoTocar...`.
  Future<void> processarToqueInicial() async {
    await _inicializar();
    final payload =
        PluginNotificacoes.instancia.consumirPayloadInicial() ??
        _payloadPendente;
    _payloadPendente = null;
    if (payload == null || payload.isEmpty) return;
    // Quem abre as telas usa o Navigator, que só existe depois
    // que o MaterialApp monta o primeiro quadro.
    try {
      await WidgetsBinding.instance.endOfFrame;
    } catch (_) {
      // Sem binding (teste solto): despacha mesmo assim.
    }
    _despachar(payload);
  }

  Future<bool> pedirPermissao() async {
    await _inicializar();
    return PluginNotificacoes.instancia.pedirPermissao();
  }

  /// A permissão está concedida agora, sem pedir nada. É o que
  /// o interruptor das Configurações reflete.
  Future<bool> permitido() async {
    await _inicializar();
    return PluginNotificacoes.instancia.permitido();
  }

  /// Detalhes da Liturgia da manhã: BigText com o corpo
  /// inteiro ao expandir o aviso.
  NotificationDetails _detalhesLiturgia(String titulo, String corpo) {
    final es = emEspanhol;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'dabar_diario',
        es ? 'Liturgia del día' : 'Liturgia do dia',
        channelDescription: es
            ? 'Liturgia diaria con celebración, Evangelio y '
                  'palabra del día (textos en portugués)'
            : 'Liturgia diária com celebração, Evangelho e '
                  'palavra do dia',
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(corpo, contentTitle: titulo),
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  NotificationDetails _detalhesOracoes(String titulo, String corpo) {
    final es = emEspanhol;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'dabar_oracoes',
        es ? 'Oraciones del día' : 'Orações do dia',
        channelDescription: es
            ? 'Rutina de oraciones a lo largo del día'
            : 'Rotina de orações ao longo do dia',
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(corpo, contentTitle: titulo),
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// Bíblia para a palavra do aviso; sem ela, o corpo sai sem
  /// versículo em português, mas o aviso sai do mesmo jeito.
  Future<Biblia?> _biblia() async {
    try {
      return await Biblia.carregar();
    } catch (_) {
      return null;
    }
  }

  /// Idioma em que a fila atual foi agendada, para reagendar
  /// quando a pessoa troca o idioma do app: aviso já agendado
  /// não muda de língua sozinho.
  static const _chaveIdiomaAgendado = 'notif_idioma_agendado';

  /// Reagenda só se o idioma mudou desde o último agendamento
  /// (a tela de Notificações chama ao abrir).
  Future<void> reagendarSeIdiomaMudou() async {
    if (!_suportado) return;
    final prefs = await SharedPreferences.getInstance();
    final atual = emEspanhol ? 'es' : 'pt';
    if (prefs.getString(_chaveIdiomaAgendado) == atual) return;
    await reagendar();
  }

  /// Cancela a fila antiga e agenda a atual. Chamado ao abrir o app
  /// e a cada mudança nas Configurações.
  Future<void> reagendar([PreferenciasNotificacao? prefs]) async {
    if (!_suportado) return;
    if (!await _inicializar()) return;
    try {
      for (final tipo in TipoNotificacao.values) {
        for (var d = 0; d < 31; d++) {
          await _plugin.cancel(id: idNotificacao(tipo, d));
        }
      }
      final plano = planejarNotificacoes(
        prefs ?? await PreferenciasNotificacao.carregar(),
        espanhol: emEspanhol,
        biblia: await _biblia(),
      );
      for (final n in plano) {
        await _plugin.zonedSchedule(
          id: n.id,
          scheduledDate: tz.TZDateTime.from(n.quando, tz.local),
          notificationDetails: n.oracao
              ? _detalhesOracoes(n.titulo, n.corpo)
              : _detalhesLiturgia(n.titulo, n.corpo),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: n.titulo,
          body: n.corpo,
          payload: n.payload,
        );
      }
      final guardadas = await SharedPreferences.getInstance();
      await guardadas.setString(_chaveIdiomaAgendado, emEspanhol ? 'es' : 'pt');
    } catch (_) {
      // Permissão negada ou plugin indisponível: sem travar o app.
    }
  }

  /// Id fixo do aviso de atualização: versão nova troca o aviso
  /// em vez de empilhar outro, e atualizar cancela o mesmo id.
  static const idAvisoAtualizacao = 930000;

  /// Aviso imediato de atualização disponível. Respeita a
  /// preferência e a permissão já dada — nunca pede permissão
  /// aqui; pedir é só nas Configurações. Tocando, abre a tela
  /// de atualização. `true` só quando o aviso foi mostrado,
  /// para quem chama marcar a versão como já avisada.
  Future<bool> avisarAtualizacaoDisponivel(String versao) async {
    if (!_suportado) return false;
    final prefs = await PreferenciasNotificacao.carregar();
    if (!prefs.atualizacaoDisponivel) return false;
    if (!await _inicializar()) return false;
    try {
      if (!await permitido()) return false;
      final es = emEspanhol;
      final corpo = es
          ? 'Versión ${versao.split('+').first} de Verbum Logos Dabar'
          : 'Versão ${versao.split('+').first} do Dabar';
      await _plugin.show(
        id: idAvisoAtualizacao,
        title: es ? 'Actualización disponible' : 'Atualização disponível',
        body: corpo,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'dabar_atualizacao',
            es ? 'Actualización del Dabar' : 'Atualização do Dabar',
            channelDescription: es
                ? 'Versión nueva del Dabar para descargar'
                : 'Versão nova do Dabar para baixar',
            importance: Importance.high,
            priority: Priority.high,
            styleInformation: BigTextStyleInformation(corpo),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: 'atualizacao:$versao',
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Tira o aviso de atualização da barra: já atualizou, ou a
  /// versão avisada não é mais a mais nova.
  Future<void> cancelarAvisoAtualizacao() async {
    if (!_suportado) return;
    if (!await _inicializar()) return;
    try {
      await _plugin.cancel(id: idAvisoAtualizacao);
    } catch (_) {
      // Sem plugin: nada a cancelar.
    }
  }

  /// Teste na hora, a partir das Configurações: pede permissão e
  /// mostra a Liturgia de hoje agora, do mesmo jeito que a da
  /// manhã. `false` = sem permissão.
  Future<bool> testarAgora() async {
    if (!await pedirPermissao()) return false;
    if (!await _inicializar()) return false;
    try {
      final (titulo, corpo) = textoLiturgia(
        DateTime.now(),
        espanhol: emEspanhol,
        biblia: await _biblia(),
      );
      await _plugin.show(
        id: 919999,
        title: titulo,
        body: corpo,
        notificationDetails: _detalhesLiturgia(titulo, corpo),
        payload: 'liturgia',
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Cor e ícone de cada item da rotina.
(IconData, Color) _visualTipo(TipoNotificacao tipo) => switch (tipo) {
  TipoNotificacao.liturgia => (Icons.menu_book, ShemaColors.dourado),
  TipoNotificacao.terco => (Icons.favorite, ShemaColors.vinho),
  TipoNotificacao.exame => (Icons.nightlight_round, ShemaColors.azul),
  TipoNotificacao.oferecimento => (Icons.wb_sunny, ShemaColors.terracota),
  TipoNotificacao.angelusManha => (Icons.wb_twilight, ShemaColors.douradoClaro),
  TipoNotificacao.angelusMeioDia => (
    Icons.notifications_active,
    ShemaColors.dourado,
  ),
  TipoNotificacao.misericordia => (Icons.favorite_border, ShemaColors.tijolo),
  TipoNotificacao.angelusTarde => (Icons.nights_stay, ShemaColors.ceu),
};

/// Nome do item hoje, no idioma do app: no Tempo Pascal,
/// Angelus vira Regina Caeli.
String nomeTipoHoje(TipoNotificacao tipo, [DateTime? dia]) {
  if (tipo.ehAngelus && ehTempoPascal(dia ?? DateTime.now())) {
    return 'Regina Caeli';
  }
  return tipo.nomeAtual;
}

/// Configurações → Notificações, por tipos: Orações (rotina do
/// dia), Liturgia e Atualização. Sem letrinha miúda.
class NotificacoesScreen extends StatefulWidget {
  const NotificacoesScreen({
    super.key,
    this.aoAbrirOracao,
    this.aoAbrirLiturgia,
    this.aoAbrirTerco,
  });

  /// Abre a oração pelo id (quem chama conhece as telas).
  final void Function(String oracaoId)? aoAbrirOracao;
  final void Function()? aoAbrirLiturgia;
  final void Function()? aoAbrirTerco;

  @override
  State<NotificacoesScreen> createState() => _NotificacoesScreenState();
}

/// Aviso de falta de permissão, no idioma do app.
String get _avisoSemPermissao => emEspanhol
    ? 'Permite las notificaciones para recibir los avisos'
    : 'Permita as notificações para ser avisado';

class _NotificacoesScreenState extends State<NotificacoesScreen>
    with WidgetsBindingObserver {
  PreferenciasNotificacao _prefs = const PreferenciasNotificacao();
  bool _carregado = false;

  /// Permissão do sistema agora. O interruptor mostra
  /// preferência E permissão: ligado nas preferências com a
  /// permissão revogada aparece desligado, porque aviso nenhum
  /// chega. `null` enquanto confere (mostra a preferência).
  bool? _permitido;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PreferenciasNotificacao.carregar().then((prefs) {
      if (mounted) {
        setState(() {
          _prefs = prefs;
          _carregado = true;
        });
      }
    });
    _conferirPermissao();
    // Trocou o idioma desde o último agendamento: a fila de 30
    // dias reagenda já na língua nova.
    NotificacoesDabar.instancia.reagendarSeIdiomaMudou();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    // Voltou das configurações do sistema: a permissão pode
    // ter mudado lá fora.
    if (estado == AppLifecycleState.resumed) _conferirPermissao();
  }

  Future<void> _conferirPermissao() async {
    final permitido = await NotificacoesDabar.instancia.permitido();
    if (mounted) setState(() => _permitido = permitido);
  }

  bool _ligadaDeVerdade(bool preferencia) =>
      preferencia && (_permitido ?? true);

  Future<void> _aplicar(PreferenciasNotificacao prefs) async {
    setState(() => _prefs = prefs);
    await prefs.salvar();
    await NotificacoesDabar.instancia.reagendar(prefs);
  }

  Future<bool> _permitiu() async {
    final permitiu = await NotificacoesDabar.instancia.pedirPermissao();
    if (mounted) setState(() => _permitido = permitiu);
    if (!permitiu && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_avisoSemPermissao)));
    }
    return permitiu;
  }

  Future<void> _alternar(TipoNotificacao tipo, bool ligado) async {
    if (ligado && !await _permitiu()) return;
    await _aplicar(_prefs.copiarTipo(tipo, ligado: ligado));
  }

  Future<void> _alternarAtualizacao(bool ligado) async {
    if (ligado && !await _permitiu()) return;
    await _aplicar(_prefs.copiar(atualizacaoDisponivel: ligado));
    if (!ligado) {
      await NotificacoesDabar.instancia.cancelarAvisoAtualizacao();
    }
  }

  Future<void> _escolherHora(TipoNotificacao tipo) async {
    final minutos = _prefs.hora(tipo);
    final escolhida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutos ~/ 60, minute: minutos % 60),
    );
    if (escolhida == null) return;
    await _aplicar(
      _prefs.copiarTipo(tipo, hora: escolhida.hour * 60 + escolhida.minute),
    );
  }

  Widget _secao(String titulo) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
    child: Text(
      titulo,
      textAlign: TextAlign.center,
      style: estiloTitulo(19, cor: ShemaColors.douradoClaro),
    ),
  );

  Widget _linha(TipoNotificacao tipo) {
    final (icone, cor) = _visualTipo(tipo);
    final ligada = _prefs.ligada(tipo);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cor.withValues(alpha: .45)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
      child: Row(
        children: [
          Icon(icone, color: cor),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              nomeTipoHoje(tipo),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: ligada ? () => _escolherHora(tipo) : null,
            child: Text(
              formatarHora(_prefs.hora(tipo)),
              style: const TextStyle(fontSize: 17),
            ),
          ),
          Switch(
            value: _ligadaDeVerdade(ligada),
            onChanged: _carregado ? (v) => _alternar(tipo, v) : null,
          ),
        ],
      ),
    );
  }

  Widget _linhaAtualizacao() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ShemaColors.dourado.withValues(alpha: .45)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
      child: Row(
        children: [
          const Icon(Icons.system_update, color: ShemaColors.dourado),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              emEspanhol
                  ? 'Actualización disponible'
                  : 'Atualização disponível',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          Switch(
            value: _ligadaDeVerdade(_prefs.atualizacaoDisponivel),
            onChanged: _carregado ? _alternarAtualizacao : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IdiomaApp>(
      valueListenable: idiomaAtual,
      builder: (context, idioma, _) {
        final es = idioma == IdiomaApp.espanol;
        return Scaffold(
          body: FundoShema(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Cabecalho(titulo: textos.notificacoes),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _secao(textos.navOracoes),
                          BotaoPrincipal(
                            texto: es
                                ? 'Rutina de oraciones'
                                : 'Rotina de orações',
                            icone: Icons.schedule,
                            cor: ShemaColors.vinho,
                            onPressed: _carregado
                                ? () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => RotinaOracoesScreen(
                                        prefs: _prefs,
                                        aoAplicar: _aplicar,
                                        aoAbrirOracao: widget.aoAbrirOracao,
                                        aoAbrirLiturgia: widget.aoAbrirLiturgia,
                                        aoAbrirTerco: widget.aoAbrirTerco,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          _secao('Liturgia'),
                          _linha(TipoNotificacao.liturgia),
                          _secao(es ? 'Actualización' : 'Atualização'),
                          _linhaAtualizacao(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  BotaoPrincipal(
                    texto: es ? 'Probar ahora' : 'Testar agora',
                    icone: Icons.notifications_active,
                    cor: ShemaColors.oliva,
                    onPressed: () async {
                      final ok = await NotificacoesDabar.instancia
                          .testarAgora();
                      await _conferirPermissao();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? (es
                                      ? 'Notificación enviada: mira la '
                                            'barra superior'
                                      : 'Notificação enviada — confere '
                                            'a barra de cima')
                                : _avisoSemPermissao,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Rotina de orações: o plano recomendado ao longo do dia, em
/// linha do tempo. Cada item liga/desliga, o horário muda por
/// toque e tocar no nome abre a oração.
class RotinaOracoesScreen extends StatefulWidget {
  const RotinaOracoesScreen({
    super.key,
    required this.prefs,
    required this.aoAplicar,
    this.aoAbrirOracao,
    this.aoAbrirLiturgia,
    this.aoAbrirTerco,
  });

  final PreferenciasNotificacao prefs;
  final Future<void> Function(PreferenciasNotificacao) aoAplicar;
  final void Function(String oracaoId)? aoAbrirOracao;
  final void Function()? aoAbrirLiturgia;
  final void Function()? aoAbrirTerco;

  @override
  State<RotinaOracoesScreen> createState() => _RotinaOracoesScreenState();
}

class _RotinaOracoesScreenState extends State<RotinaOracoesScreen>
    with WidgetsBindingObserver {
  late PreferenciasNotificacao _prefs = widget.prefs;

  /// Permissão do sistema agora; o interruptor mostra
  /// preferência E permissão, como na tela de Notificações.
  bool? _permitido;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _conferirPermissao();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _conferirPermissao();
  }

  Future<void> _conferirPermissao() async {
    final permitido = await NotificacoesDabar.instancia.permitido();
    if (mounted) setState(() => _permitido = permitido);
  }

  Future<void> _aplicar(PreferenciasNotificacao prefs) async {
    setState(() => _prefs = prefs);
    await widget.aoAplicar(prefs);
  }

  Future<void> _alternar(TipoNotificacao tipo, bool ligado) async {
    if (ligado) {
      final permitiu = await NotificacoesDabar.instancia.pedirPermissao();
      if (mounted) setState(() => _permitido = permitiu);
      if (!permitiu && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_avisoSemPermissao)));
        return;
      }
    }
    await _aplicar(_prefs.copiarTipo(tipo, ligado: ligado));
  }

  Future<void> _escolherHora(TipoNotificacao tipo) async {
    final minutos = _prefs.hora(tipo);
    final escolhida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutos ~/ 60, minute: minutos % 60),
    );
    if (escolhida == null) return;
    await _aplicar(
      _prefs.copiarTipo(tipo, hora: escolhida.hour * 60 + escolhida.minute),
    );
  }

  void _abrir(TipoNotificacao tipo) {
    final oracaoId = tipo.oracaoId;
    if (oracaoId != null) {
      // No Tempo Pascal, o Angelus abre o Regina Caeli.
      final id = tipo.ehAngelus && ehTempoPascal(DateTime.now())
          ? 'regina-caeli'
          : oracaoId;
      widget.aoAbrirOracao?.call(id);
    } else if (tipo == TipoNotificacao.liturgia) {
      widget.aoAbrirLiturgia?.call();
    } else if (tipo == TipoNotificacao.terco) {
      widget.aoAbrirTerco?.call();
    }
  }

  Widget _item(TipoNotificacao tipo, {required bool ultimo}) {
    final (icone, cor) = _visualTipo(tipo);
    final ligada = _prefs.ligada(tipo);
    final ligadaDeVerdade = ligada && (_permitido ?? true);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Linha do dia: fio dourado com o ponto de cada hora.
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 13,
                  height: 13,
                  margin: const EdgeInsets.only(top: 22),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ligadaDeVerdade ? cor : Colors.transparent,
                    border: Border.all(color: cor, width: 2),
                  ),
                ),
                if (!ultimo)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: ShemaColors.dourado.withValues(alpha: .35),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: ligadaDeVerdade ? .06 : .03,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: cor.withValues(alpha: ligadaDeVerdade ? .55 : .25),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 2, 6, 2),
                child: Row(
                  children: [
                    Icon(icone, color: cor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () => _abrir(tipo),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  nomeTipoHoje(tipo),
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (tipo.recomendado)
                                const Text(
                                  'Recomendado',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: ShemaColors.douradoClaro,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: ligada ? () => _escolherHora(tipo) : null,
                      child: Text(
                        formatarHora(_prefs.hora(tipo)),
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                    Switch(
                      value: ligadaDeVerdade,
                      onChanged: (v) => _alternar(tipo, v),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itens = [...TipoNotificacao.values]
      ..sort((a, b) => _prefs.hora(a).compareTo(_prefs.hora(b)));
    return ValueListenableBuilder<IdiomaApp>(
      valueListenable: idiomaAtual,
      builder: (context, idioma, _) => Scaffold(
        body: FundoShema(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Cabecalho(
                  titulo: idioma == IdiomaApp.espanol
                      ? 'Rutina de oraciones'
                      : 'Rotina de orações',
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (var i = 0; i < itens.length; i++)
                          _item(itens[i], ultimo: i == itens.length - 1),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
