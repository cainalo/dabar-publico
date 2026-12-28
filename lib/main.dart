/// Dabar — a vida do Caminho, partilhada.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'atualizacao_aviso.dart';
import 'avisos.dart';
import 'capela_secreta.dart';
import 'colecao_pessoal.dart';
import 'notificacoes.dart';
import 'oracoes.dart';
import 'biblia.dart';
import 'santos_seguidos.dart';
import 'screens.dart';
import 'sound.dart';
import 'store.dart';
import 'tempo_liturgico.dart';
import 'theme.dart';
import 'update.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tela inteira (decisão do Cainã, 2026-12-21): as barras do
  // Android recolhem e voltam ao passar o dedo na borda, sumindo
  // de novo sozinhas — immersiveSticky é exatamente esse gesto.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // Sempre vertical (Cainã, 2026-12-22): o Dabar inteiro em pé.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = ShemaStore();
  await store.carregar();
  // Coleção pessoal e santos seguidos, guardados no aparelho:
  // nascem carregados com o app, para Minha coleção e o perfil
  // do santo abrirem já com o estado certo. Falha de leitura
  // não impede abrir — a próxima ação tenta carregar de novo.
  try {
    await Future.wait([
      ColecaoPessoal.instancia.carregar(),
      SantosSeguidos.instancia.carregar(),
    ]);
  } catch (_) {}
  ShemaSom.instancia.ligado = store.perfil.somLigado;
  // Avisos das celebrações marcadas, reagendados a cada abertura.
  unawaited(AvisosCelebracao.instancia.reagendarTodas(store.preparacoes));
  // Liturgia/terço/exame: reagenda a fila de 30 dias a cada abertura.
  unawaited(NotificacoesDabar.instancia.reagendar());
  // Aviso de atualização disponível: checagem periódica com o
  // app fechado (Android, a cada 6 horas, só com internet).
  unawaited(agendarChecagemAtualizacao());
  runApp(ShemaApp(store: store));
}

class ShemaApp extends StatefulWidget {
  const ShemaApp({super.key, required this.store, this.checagemAbertura});
  final ShemaStore store;

  /// Só para teste: troca a checagem de tour/atualização da
  /// abertura. No app vale [checarAtualizacaoETour].
  final Future<void> Function(BuildContext, ShemaStore)? checagemAbertura;

  @override
  State<ShemaApp> createState() => _ShemaAppState();
}

class _ShemaAppState extends State<ShemaApp> with WidgetsBindingObserver {
  final _mensageiro = GlobalKey<ScaffoldMessengerState>();
  final _navegador = GlobalKey<NavigatorState>();
  bool _entrou = false;
  Timer? _timerAtualizacao;
  bool _abrindoAtualizacao = false;
  bool _checagemAberturaPronta = false;
  bool _capelaAberta = false;
  bool _trocandoCapela = false;
  bool _gestosAbertos = false;

  /// Toque duplo em qualquer página: abre a tela vermelha
  /// dos gestos secretos. Desenhar a cruz nela abre a
  /// capela (ou fecha, se ela já estava aberta).
  Future<void> _abrirGestosSecretos() async {
    if (_trocandoCapela) return;
    final navegador = _navegador.currentState;
    if (navegador == null) return;
    // Sair de página secreta só com toque duplo: na capela
    // ou na tela vermelha, o toque duplo fecha direto, sem
    // voltar do Android e sem desenhar cruz de novo.
    if (_capelaAberta || _gestosAbertos) {
      _capelaAberta = false;
      _gestosAbertos = false;
      navegador.pop();
      return;
    }
    _gestosAbertos = true;
    await navegador.push<void>(
      PageRouteBuilder<void>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 500),
        reverseTransitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) =>
            TelaGestosSecretos(aoGesto: _gestoReconhecido),
        transitionsBuilder: (_, animacao, _, child) =>
            FadeTransition(opacity: animacao, child: child),
      ),
    );
    _gestosAbertos = false;
  }

  /// Cruz reconhecida na tela vermelha: troca a vermelha
  /// DIRETO pela capela (pushReplacement, fade de uma para
  /// a outra), sem voltar para a página de baixo e piscar
  /// o fundo branco entre as duas (Cainã, 2026-12-27). Se
  /// a capela já estava aberta por baixo, fecha as duas.
  void _gestoReconhecido(GestoSecreto gesto) {
    if (_trocandoCapela) return;
    final navegador = _navegador.currentState;
    if (navegador == null) return;
    _trocandoCapela = true;
    if (_capelaAberta) {
      _capelaAberta = false;
      navegador.pop();
      navegador.pop();
    } else {
      _capelaAberta = true;
      navegador
          .pushReplacement<void, void>(
            PageRouteBuilder<void>(
              opaque: true,
              transitionDuration: const Duration(milliseconds: 800),
              reverseTransitionDuration: const Duration(milliseconds: 700),
              pageBuilder: (_, _, _) => switch (gesto) {
                GestoSecreto.cruz => const CapelaSecretaScreen(),
                GestoSecreto.circulo => const CapelaSecretaScreen(
                  arte: 'assets/capas/secreta-adoracao.webp',
                  faixaInicial: 1,
                ),
                GestoSecreto.arco => const CapelaSecretaScreen(
                  arte: 'assets/capas/secreta-getsemani.webp',
                  faixaInicial: 2,
                ),
                GestoSecreto.triangulo => const CapelaSecretaScreen(
                  arte: 'assets/capas/secreta-cenaculo.webp',
                  faixaInicial: 1,
                ),
                GestoSecreto.peixe => const CapelaSecretaScreen(
                  arte: 'assets/capas/secreta-tumulo-vazio.webp',
                  faixaInicial: 2,
                ),
              },
              transitionsBuilder: (_, animacao, _, child) =>
                  FadeTransition(opacity: animacao, child: child),
            ),
          )
          .whenComplete(() => _capelaAberta = false);
    }
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      _trocandoCapela = false;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Tocar num aviso da rotina abre direto aquela oração; o da
    // Liturgia abre a Liturgia e o do terço, o terço guiado.
    NotificacoesDabar.aoTocarOracao = (oracaoId) {
      _navegador.currentState?.push(
        MaterialPageRoute(
          builder: (_) =>
              OracaoScreen(store: widget.store, oracao: oracaoPorId(oracaoId)),
        ),
      );
    };
    NotificacoesDabar.aoTocarLiturgia = () {
      _navegador.currentState?.push(
        MaterialPageRoute(builder: (_) => LiturgiaScreen(store: widget.store)),
      );
    };
    NotificacoesDabar.aoTocarTerco = () {
      _navegador.currentState?.push(
        MaterialPageRoute(
          builder: (_) => TercoInicioScreen(store: widget.store),
        ),
      );
    };
    // Tocar no aviso de atualização abre direto a tela dela.
    NotificacoesDabar.aoTocarAtualizacao = (versao) {
      unawaited(_abrirTelaAtualizacao());
    };
    // App aberto pelo toque num aviso: abre o destino agora que
    // quem abre cada tela já está registrado.
    unawaited(NotificacoesDabar.instancia.processarToqueInicial());
    // Enquanto a abertura está na tela, adiantar a leitura da Bíblia
    // (1,4 MB comprimidos): a página dela abre pronta, sem pagar
    // descompressão e interpretação no meio do gesto lateral.
    unawaited(Biblia.carregar().then((_) {}, onError: (_) {}));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final contexto = _navegador.currentContext;
      if (contexto == null) return;
      // Tour da versão nova e atualização obrigatória vêm antes
      // de entrar: a abertura espera, sem deixar usar o app no
      // meio (Cainã, 2026-12-22).
      await (widget.checagemAbertura ?? checarAtualizacaoETour)(
        contexto,
        widget.store,
      );
      if (mounted) setState(() => _checagemAberturaPronta = true);
      // Na capela/tela vermelha a música é a da capela:
      // não sobrepor a trilha da home ao voltar do fundo.
      if (!_capelaAberta && !_gestosAbertos) {
        ShemaSom.instancia.trilhaHome();
      }
      // Com o app aberto por horas, confere de tempos em tempos
      // se saiu versão nova e avisa uma vez só por versão.
      _timerAtualizacao = Timer.periodic(
        const Duration(hours: 1),
        (_) => unawaited(verificarAtualizacaoSeVencida()),
      );
    });
  }

  @override
  void dispose() {
    _timerAtualizacao?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.paused ||
        estado == AppLifecycleState.inactive) {
      ShemaSom.instancia.appAtivo = false;
      ShemaSom.instancia.pararTrilha();
    } else if (estado == AppLifecycleState.resumed) {
      ShemaSom.instancia.appAtivo = true;
      // Voltando ao app, as barras do Android recolhem de novo.
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      // Na capela/tela vermelha a música é a da capela:
      // não sobrepor a trilha da home ao voltar do fundo.
      if (!_capelaAberta && !_gestosAbertos) {
        ShemaSom.instancia.trilhaHome();
      }
      // Voltou ao app depois de horas: se saiu versão nova,
      // avisa uma vez só (a tela bloqueante é da abertura).
      unawaited(verificarAtualizacaoSeVencida());
    }
  }

  /// Abre a tela de atualização a partir do toque no aviso,
  /// conferindo a release de verdade antes de mostrar.
  Future<void> _abrirTelaAtualizacao() async {
    if (_abrindoAtualizacao) return;
    _abrindoAtualizacao = true;
    try {
      final atualizacao = await verificarAtualizacao();
      final navegador = _navegador.currentState;
      if (atualizacao == null || navegador == null || !mounted) return;
      await navegador.push<void>(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) =>
              TelaAtualizacao(atualizacao: atualizacao, store: widget.store),
        ),
      );
    } catch (_) {
      // Sem internet: a próxima abertura mostra a tela de novo.
    } finally {
      _abrindoAtualizacao = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final decoracao = decoracaoDoDia();
    return MaterialApp(
      title: 'Verbum Logos Dabar',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const RolagemFundoJunto(),
      theme: shemaTheme(decoracao.paleta),
      builder: (context, child) => TemaLiturgicoScope(
        paleta: decoracao.paleta,
        // Fundo impasto único atrás de todas as rotas: rola
        // junto na vertical, fica fixo ao trocar de página
        // para o lado (Cainã, 2026-12-27).
        child: ToqueDuploSecretoDetector(
          aoToqueDuplo: _abrirGestosSecretos,
          child: FundoImpastoApp(child: child ?? const SizedBox.shrink()),
        ),
      ),
      navigatorObservers: [ObservadorRotaAtual()],
      scaffoldMessengerKey: _mensageiro,
      navigatorKey: _navegador,
      // Abertura em tela inteira com a ilustração do tempo; tocou,
      // entrou direto na Liturgia Diária, igual ao Dabar pessoal.
      home: !_entrou
          ? AberturaShema(
              aguardando: !_checagemAberturaPronta,
              aoEntrar: () => setState(() => _entrou = true),
            )
          : HomeScreen(store: widget.store),
    );
  }
}
