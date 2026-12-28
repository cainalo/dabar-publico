/// Aviso local no aparelho quando a celebração estiver chegando.
///
/// Sem servidor: [FlutterLocalNotificationsPlugin] agenda no próprio
/// aparelho 1 dia antes e 2h antes de cada celebração marcada, se a
/// preparação estiver com o aviso ligado. Reagendar é idempotente (ids
/// estáveis por preparação/celebração/momento), então pode ser chamado
/// ao abrir o app, ao marcar data e ao receber a preparação pela sala.
///
/// Android usa agendamento inexato de propósito: dispensa a permissão
/// de alarme exato e o aviso pode atrasar alguns minutos no modo de
/// economia — para "amanhã" e "daqui a pouco" isso não muda nada.
///
/// O plugin é um só para o app inteiro ([PluginNotificacoes]):
/// celebrações (aqui) e a rotina/Liturgia/atualização
/// (`notificacoes.dart`) dividem a mesma inicialização e o mesmo
/// toque. Inicializar duas vezes fazia a segunda chamada trocar o
/// callback do toque — e o aviso tocado não abria destino nenhum.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_dados;
import 'package:timezone/timezone.dart' as tz;

import 'idioma.dart';
import 'models.dart';
import 'preparacao_data.dart';

/// Plugin de notificações do aparelho, inicializado uma única vez.
///
/// Quem conhece os destinos do toque (`notificacoes.dart`) registra
/// [inicializar] com `aoTocar`; o callback lê o registro na hora do
/// toque, então tanto faz quem inicializa primeiro — avisos de
/// celebração na abertura ou a rotina logo depois.
class PluginNotificacoes {
  PluginNotificacoes._();
  static final instancia = PluginNotificacoes._();

  final plugin = FlutterLocalNotificationsPlugin();

  bool _inicializado = false;
  Future<bool>? _inicializando;
  String? _payloadInicial;
  void Function(String payload)? _aoTocar;

  bool get inicializado => _inicializado;

  bool get suportado =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Inicializa uma vez só; chamadas seguintes devolvem o mesmo
  /// resultado e, se trouxerem [aoTocar], só atualizam o destino
  /// do toque. `false` = sem notificação neste aparelho.
  Future<bool> inicializar({void Function(String payload)? aoTocar}) {
    if (aoTocar != null) _aoTocar = aoTocar;
    if (_inicializado) return Future<bool>.value(true);
    if (!suportado) return Future<bool>.value(false);
    // Chamadas simultâneas (abertura do app agenda celebrações e
    // rotina ao mesmo tempo) dividem a mesma inicialização.
    return _inicializando ??= _inicializar().whenComplete(() {
      _inicializando = null;
    });
  }

  Future<bool> _inicializar() async {
    try {
      tz_dados.initializeTimeZones();
      await plugin.initialize(
        onDidReceiveNotificationResponse: (resposta) {
          _aoTocar?.call(resposta.payload ?? '');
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
      // App aberto pelo toque num aviso: guarda o destino para
      // quem conhece as telas processar depois de registrá-las.
      final lancamento = await plugin.getNotificationAppLaunchDetails();
      if (lancamento?.didNotificationLaunchApp ?? false) {
        _payloadInicial = lancamento?.notificationResponse?.payload;
      }
      return true;
    } catch (_) {
      // Sem notificação neste aparelho; o resto do app segue normal.
      return false;
    }
  }

  /// Destino do aviso que lançou o app, uma vez só.
  String? consumirPayloadInicial() {
    final payload = _payloadInicial;
    _payloadInicial = null;
    return payload;
  }

  /// Pede a permissão de notificação. Só chamar no momento certo:
  /// quando a pessoa liga um aviso ou marca uma data futura.
  Future<bool> pedirPermissao() async {
    if (!await inicializar()) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
      }
      return await plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// A permissão está concedida agora? Sem pedir nada: é o que o
  /// interruptor das Configurações mostra, para ele não dizer
  /// "ligado" com a permissão revogada no sistema.
  Future<bool> permitido() async {
    if (!await inicializar()) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.areNotificationsEnabled() ??
            false;
      }
      return (await plugin
                  .resolvePlatformSpecificImplementation<
                    IOSFlutterLocalNotificationsPlugin
                  >()
                  ?.checkPermissions())
              ?.isEnabled ??
          false;
    } catch (_) {
      return false;
    }
  }
}

class AvisosCelebracao {
  AvisosCelebracao._();
  static final instancia = AvisosCelebracao._();

  FlutterLocalNotificationsPlugin get _plugin =>
      PluginNotificacoes.instancia.plugin;

  bool get _suportado => PluginNotificacoes.instancia.suportado;

  Future<void> inicializar() async {
    await PluginNotificacoes.instancia.inicializar();
  }

  /// Pede a permissão de notificação. Só chamar no momento certo:
  /// quando a pessoa marca uma data futura com o aviso ligado.
  Future<bool> pedirPermissao() =>
      PluginNotificacoes.instancia.pedirPermissao();

  NotificationDetails _detalhes(String descricao) => NotificationDetails(
    android: AndroidNotificationDetails(
      'celebracoes',
      emEspanhol ? 'Celebraciones' : 'Celebrações',
      channelDescription: descricao,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  /// Cancela os avisos de uma preparação e agenda os atuais.
  /// Celebrações além das atuais também são canceladas (índices até 7),
  /// para data apagada ou preparação trocada não deixar aviso órfão.
  Future<void> reagendarPreparacao(Preparacao preparacao) async {
    if (!_suportado) return;
    if (!await PluginNotificacoes.instancia.inicializar()) return;
    try {
      // Índices 0-7: celebrações; 8: encontro de preparação.
      for (var c = 0; c < 9; c++) {
        for (var m = 0; m < 2; m++) {
          await _plugin.cancel(id: idAviso(preparacao.id, c, m));
        }
      }
      if (preparacao.avisoEncontroLigado &&
          preparacao.encontroDataHora != null) {
        final dataHora = preparacao.encontroDataHora!;
        final momentos = momentosAviso(dataHora);
        final quem = [
          for (final t in preparacao.encontroTarefas)
            if (t.responsavel.isNotEmpty) '${t.tarefa}: ${t.responsavel}',
        ].join(' · ');
        for (var m = 0; m < momentos.length; m++) {
          final momento = momentos[m];
          await _plugin.zonedSchedule(
            id: idAviso(preparacao.id, 8, m),
            scheduledDate: tz.TZDateTime.from(momento.quando, tz.local),
            notificationDetails: _detalhes(
              emEspanhol
                  ? 'Aviso cuando la preparación o la celebración '
                        'esté llegando'
                  : 'Aviso quando a preparação ou a celebração '
                        'estiver chegando',
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: momento.rotulo == 'amanhã'
                ? (emEspanhol ? 'Preparación mañana' : 'Preparação amanhã')
                : (emEspanhol
                      ? 'Preparación dentro de poco'
                      : 'Preparação daqui a pouco'),
            body:
                '${preparacao.nome} · ${formatarDataHora(dataHora)}'
                '${quem.isEmpty ? '' : ' · $quem'}',
            payload: preparacao.id,
          );
        }
      }
      if (!preparacao.avisoLigado) return;
      for (var c = 0; c < preparacao.celebracoes.length; c++) {
        final celebracao = preparacao.celebracoes[c];
        final dataHora = celebracao.dataHora;
        if (dataHora == null) continue;
        final momentos = momentosAviso(dataHora);
        for (var m = 0; m < momentos.length; m++) {
          final momento = momentos[m];
          await _plugin.zonedSchedule(
            id: idAviso(preparacao.id, c, m),
            // TZDateTime.from preserva o instante; o fuso local do
            // aparelho já está embutido no DateTime de origem.
            scheduledDate: tz.TZDateTime.from(momento.quando, tz.local),
            notificationDetails: _detalhes(
              emEspanhol
                  ? 'Aviso cuando la celebración esté llegando'
                  : 'Aviso quando a celebração estiver chegando',
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: momento.rotulo == 'amanhã'
                ? (emEspanhol ? 'Celebración mañana' : 'Celebração amanhã')
                : (emEspanhol
                      ? 'Celebración dentro de poco'
                      : 'Celebração daqui a pouco'),
            body:
                '${preparacao.nome} · ${celebracao.titulo} · '
                '${formatarDataHora(dataHora)}',
            payload: preparacao.id,
          );
        }
      }
    } catch (_) {
      // Permissão negada ou plugin indisponível: sem aviso, sem travar.
    }
  }

  /// Apaga os avisos de uma preparação excluída, sem deixar órfão.
  Future<void> cancelarPreparacao(String preparacaoId) async {
    if (!_suportado) return;
    if (!await PluginNotificacoes.instancia.inicializar()) return;
    try {
      for (var c = 0; c < 9; c++) {
        for (var m = 0; m < 2; m++) {
          await _plugin.cancel(id: idAviso(preparacaoId, c, m));
        }
      }
    } catch (_) {
      // Sem plugin ou sem permissão: nada a cancelar.
    }
  }

  Future<void> reagendarTodas(List<Preparacao> preparacoes) async {
    for (final p in preparacoes) {
      await reagendarPreparacao(p);
    }
  }
}
