/// Verbum Logos Dabar — app público do perfil @dabar.catolico.
///
/// Palavra, Liturgia diária, santo do dia, orações, terço e
/// todas as publicações do perfil em versão mais completa,
/// para qualquer pessoa baixar e usar.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'notificacoes_publico.dart';
import 'oracoes.dart';
import 'screens.dart';
import 'sound.dart';
import 'store.dart';
import 'theme.dart';
import 'update.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = ShemaStore();
  await store.carregar();
  ShemaSom.instancia.ligado = store.perfil.somLigado;
  runApp(DabarApp(store: store));
}

class DabarApp extends StatefulWidget {
  const DabarApp({super.key, required this.store, this.paginaInicial});

  final ShemaStore store;

  /// Só para teste e print.
  final PaginaDabar? paginaInicial;

  @override
  State<DabarApp> createState() => _DabarAppState();
}

class _DabarAppState extends State<DabarApp> {
  final _navegador = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    // Toque num lembrete abre direto a tela dele; reagenda a
    // fila de 30 dias a cada abertura (sem conta, sem servidor).
    LembretesDabar.aoTocar = _abrirLembrete;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final contexto = _navegador.currentContext;
      if (contexto != null) {
        unawaited(checarAtualizacaoETour(contexto, widget.store));
      }
      unawaited(LembretesDabar.instancia.reagendar());
      unawaited(LembretesDabar.instancia.processarToqueInicial());
    });
  }

  void _abrirLembrete(String payload) {
    final navegador = _navegador.currentState;
    if (navegador == null) return;
    final tela = switch (payload) {
      'liturgia' => LiturgiaScreen(store: widget.store),
      'rotina:manha' || 'rotina:noite' => RotinaScreen(store: widget.store),
      _ when payload.startsWith('oracao:') => OracaoScreen(
        store: widget.store,
        oracao: oracaoPorId(payload.substring('oracao:'.length)),
      ),
      _ => null,
    };
    if (tela != null) {
      navegador.push(MaterialPageRoute<void>(builder: (_) => tela));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Verbum Logos Dabar',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navegador,
      theme: shemaTheme(),
      home: HomeScreen(
        store: widget.store,
        paginaInicial: widget.paginaInicial,
      ),
    );
  }
}
