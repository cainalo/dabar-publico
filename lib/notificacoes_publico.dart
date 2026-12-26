/// Lembretes locais opcionais do Dabar público (1.1.0): Liturgia
/// do dia e rotina de orações, configuráveis em Configurações →
/// Lembretes. Sem conta e sem servidor: agenda os próximos 30
/// dias no próprio aparelho e reagenda a cada abertura do app.
///
/// Nasce tudo desligado: quem baixa o app liga o que quiser, na
/// hora que quiser. Agendamento inexato de propósito, como no
/// Dabar pessoal. Tocando no aviso, abre direto a tela dele.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_dados;
import 'package:timezone/timezone.dart' as tz;

import 'liturgia.dart';

enum TipoLembrete { liturgia, manha, angelus, misericordia, noite }

extension TipoLembreteTexto on TipoLembrete {
  String get nome => switch (this) {
    TipoLembrete.liturgia => 'Liturgia do dia',
    TipoLembrete.manha => 'Orações da manhã',
    TipoLembrete.angelus => 'Angelus',
    TipoLembrete.misericordia => 'Hora da Misericórdia',
    TipoLembrete.noite => 'Orações da noite',
  };

  String get chave => 'lembrete_$name';
  String get chaveHora => 'lembrete_hora_$name';

  /// Hora padrão, em minutos desde a meia-noite.
  int get horaPadrao => switch (this) {
    TipoLembrete.liturgia => 7 * 60,
    TipoLembrete.manha => 6 * 60 + 30,
    TipoLembrete.angelus => 12 * 60,
    TipoLembrete.misericordia => 15 * 60,
    TipoLembrete.noite => 21 * 60 + 30,
  };
}

class PreferenciasLembretes {
  const PreferenciasLembretes({this.ligados = const {}, this.horas = const {}});

  /// Tipos ligados (só os que a pessoa ligou).
  final Set<TipoLembrete> ligados;

  /// Hora escolhida por tipo, em minutos desde a meia-noite.
  final Map<TipoLembrete, int> horas;

  bool ligado(TipoLembrete tipo) => ligados.contains(tipo);

  int hora(TipoLembrete tipo) => horas[tipo] ?? tipo.horaPadrao;

  PreferenciasLembretes copiar({TipoLembrete? tipo, bool? ligado, int? hora}) {
    final novosLigados = {...ligados};
    final novasHoras = {...horas};
    if (tipo != null && ligado != null) {
      ligado ? novosLigados.add(tipo) : novosLigados.remove(tipo);
    }
    if (tipo != null && hora != null) novasHoras[tipo] = hora;
    return PreferenciasLembretes(ligados: novosLigados, horas: novasHoras);
  }

  static Future<PreferenciasLembretes> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferenciasLembretes(
      ligados: {
        for (final tipo in TipoLembrete.values)
          if (prefs.getBool(tipo.chave) ?? false) tipo,
      },
      horas: {
        for (final tipo in TipoLembrete.values)
          if (prefs.getInt(tipo.chaveHora) != null)
            tipo: prefs.getInt(tipo.chaveHora)!,
      },
    );
  }

  Future<void> salvar() async {
    final prefs = await SharedPreferences.getInstance();
    for (final tipo in TipoLembrete.values) {
      await prefs.setBool(tipo.chave, ligado(tipo));
      await prefs.setInt(tipo.chaveHora, hora(tipo));
    }
  }
}

class LembretePlanejado {
  const LembretePlanejado({
    required this.id,
    required this.quando,
    required this.titulo,
    required this.corpo,
    required this.payload,
  });
  final int id;
  final DateTime quando;
  final String titulo;
  final String corpo;

  /// Para onde o toque leva: `liturgia`, `rotina:manha`,
  /// `rotina:noite` ou `oracao:<id>`.
  final String payload;
}

int idLembrete(TipoLembrete tipo, int dia) => 810000 + tipo.index * 1000 + dia;

String formatarHoraLembrete(int minutos) =>
    '${(minutos ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutos % 60).toString().padLeft(2, '0')}';

/// No Tempo Pascal o Angelus dá lugar ao Regina Caeli.
bool ehTempoPascal(DateTime dia) => liturgiaDoDia(dia).tempo == 'Tempo Pascal';

/// Título, corpo e destino de um lembrete num dia dado.
(String, String, String) textoLembrete(TipoLembrete tipo, DateTime dia) {
  if (tipo == TipoLembrete.angelus && ehTempoPascal(dia)) {
    return (
      'Regina Caeli',
      'Rainha do céu, alegrai-vos, aleluia.',
      'oracao:regina-caeli',
    );
  }
  return switch (tipo) {
    TipoLembrete.liturgia => _textoLiturgia(dia),
    TipoLembrete.manha => (
      'Orações da manhã',
      'Começa o dia escutando: oferecimento, Pai Nosso e Angelus.',
      'rotina:manha',
    ),
    TipoLembrete.angelus => (
      'Angelus',
      'O anjo do Senhor anunciou a Maria.',
      'oracao:angelus',
    ),
    TipoLembrete.misericordia => (
      'Hora da Misericórdia',
      'Jesus, eu confio em vós.',
      'oracao:hora-da-misericordia',
    ),
    TipoLembrete.noite => (
      'Orações da noite',
      'Antes de dormir, volta para Deus: exame e Salve Rainha.',
      'rotina:noite',
    ),
  };
}

(String, String, String) _textoLiturgia(DateTime dia) {
  final l = liturgiaDoDia(dia);
  final evangelho = l.leituras
      .where((leitura) => leitura.rotulo.toLowerCase().contains('evangelho'))
      .firstOrNull;
  final partes = [
    l.titulo,
    if (evangelho != null) 'Evangelho: ${evangelho.referencia}',
    if (l.santo.isNotEmpty) l.santo,
  ];
  return ('Liturgia do dia', partes.join(' · '), 'liturgia');
}

/// Plano puro (testável): próximos [dias] dias de cada lembrete
/// ligado, só momentos futuros.
List<LembretePlanejado> planejarLembretes(
  PreferenciasLembretes prefs, {
  DateTime? agora,
  int dias = 30,
}) {
  final base = agora ?? DateTime.now();
  final plano = <LembretePlanejado>[];
  for (final tipo in TipoLembrete.values) {
    if (!prefs.ligado(tipo)) continue;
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
      final (titulo, corpo, payload) = textoLembrete(tipo, dia);
      plano.add(
        LembretePlanejado(
          id: idLembrete(tipo, d),
          quando: quando,
          titulo: titulo,
          corpo: corpo,
          payload: payload,
        ),
      );
    }
  }
  plano.sort((a, b) => a.quando.compareTo(b.quando));
  return plano;
}

class LembretesDabar {
  LembretesDabar._();
  static final instancia = LembretesDabar._();

  /// Quem abre a tela do aviso ao tocar nele (o main registra
  /// com o navegador dele). Recebe o payload do lembrete.
  static void Function(String payload)? aoTocar;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _inicializado = false;
  String? _payloadInicial;

  bool get _suportado =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _inicializar() async {
    if (_inicializado || !_suportado) return;
    try {
      tz_dados.initializeTimeZones();
      await _plugin.initialize(
        onDidReceiveNotificationResponse: (resposta) {
          final payload = resposta.payload ?? '';
          if (payload.isNotEmpty) aoTocar?.call(payload);
        },
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _inicializado = true;
      final lancamento = await _plugin.getNotificationAppLaunchDetails();
      if (lancamento?.didNotificationLaunchApp ?? false) {
        _payloadInicial = lancamento?.notificationResponse?.payload;
      }
    } catch (_) {
      // Sem lembrete neste aparelho; o resto segue normal.
    }
  }

  /// Abre o destino do aviso que lançou o app, se houve.
  Future<void> processarToqueInicial() async {
    await _inicializar();
    final payload = _payloadInicial;
    _payloadInicial = null;
    if (payload != null && payload.isNotEmpty) aoTocar?.call(payload);
  }

  Future<bool> pedirPermissao() async {
    if (!_suportado) return false;
    await _inicializar();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static const _detalhes = NotificationDetails(
    android: AndroidNotificationDetails(
      'dabar_lembretes',
      'Lembretes de oração',
      channelDescription: 'Liturgia do dia e rotina de orações',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Cancela a fila antiga e agenda a atual. Chamado ao abrir o
  /// app e a cada mudança nos Lembretes.
  Future<void> reagendar([PreferenciasLembretes? prefs]) async {
    if (!_suportado) return;
    await _inicializar();
    if (!_inicializado) return;
    try {
      for (final tipo in TipoLembrete.values) {
        for (var d = 0; d < 31; d++) {
          await _plugin.cancel(id: idLembrete(tipo, d));
        }
      }
      final plano = planejarLembretes(
        prefs ?? await PreferenciasLembretes.carregar(),
      );
      for (final n in plano) {
        await _plugin.zonedSchedule(
          id: n.id,
          scheduledDate: tz.TZDateTime.from(n.quando, tz.local),
          notificationDetails: _detalhes,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: n.titulo,
          body: n.corpo,
          payload: n.payload,
        );
      }
    } catch (_) {
      // Permissão negada ou plugin indisponível: sem travar o app.
    }
  }
}
