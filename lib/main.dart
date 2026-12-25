/// Dabar — app público do perfil @dabar.catolico.
///
/// Palavra, Liturgia diária, santo do dia, orações, terço e
/// todas as publicações do perfil em versão mais completa,
/// para qualquer pessoa baixar e usar.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final contexto = _navegador.currentContext;
      if (contexto != null) {
        unawaited(checarAtualizacaoETour(contexto, widget.store));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dabar',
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
