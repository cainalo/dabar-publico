/// Dabar público — app do perfil @dabar.catolico para todos.
///
/// Casca editorial no estilo das capas do perfil: imagem gerada
/// em pintura com textura, título em serifada elegante, citação,
/// alternando claro e escuro. Sem Studio, sem fichas, sem
/// preparação, sem conta: só Palavra, Liturgia, santos, oração
/// e o acervo das publicações do perfil em versão completa.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'aprofundamento.dart';
import 'biblia.dart';
import 'biblia_marcacoes.dart';
import 'comentarios_biblia.dart';
import 'conteudo_perfil.dart';
import 'escolha_leitura.dart';
import 'icones_principais.dart';
import 'icones_versiculo.dart';
import 'liturgia.dart';
import 'marca.dart';
import 'notificacoes_publico.dart';
import 'oracoes.dart';
import 'santos_base.dart';
import 'santos_completos.dart';
import 'sound.dart';
import 'store.dart';
import 'tempo_liturgico.dart';
import 'theme.dart';
import 'update.dart';
import 'voz_leitura.dart';

part 'screens_biblia.dart';
part 'screens_liturgia.dart';
part 'screens_oracoes.dart';
part 'screens_santo_perfil.dart';
part 'screens_aprofundamento.dart';
part 'conteudo_acervo.dart';

Widget _voltarVidro(BuildContext context, Color cor) {
  return Vidro(
    raio: BorderRadius.circular(999),
    elevacao: .7,
    desfoque: 10,
    child: IconButton(
      icon: IconePrincipalDesenho(
        icone: IconePrincipal.voltar,
        tamanho: 26,
        cor: cor,
      ),
      color: cor,
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  );
}

class _Vazio extends StatelessWidget {
  const _Vazio({required this.icone, required this.texto});
  final IconePrincipal icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SimboloShema(tamanho: 120),
            const SizedBox(height: 14),
            IconePrincipalDesenho(
              icone: icone,
              tamanho: 44,
              cor: ShemaColors.douradoClaro,
            ),
            const SizedBox(height: 10),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration _decoracaoCampo(String dica) => InputDecoration(
  hintText: dica,
  counterText: '',
  filled: true,
  fillColor: ShemaColors.superficie.withValues(alpha: .35),
  hintStyle: const TextStyle(color: ShemaColors.areia),
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide.none,
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide.none,
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide.none,
  ),
);

/// Dia de santo: capa, nome, frase e história completa.
class SantoScreen extends StatelessWidget {
  const SantoScreen({super.key, required this.store, required this.decoracao});

  final ShemaStore store;
  final DecoracaoTempo decoracao;

  @override
  Widget build(BuildContext context) {
    final d = decoracao;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: IlustracaoTelaInteira(
          caminho: d.imagem,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _voltarVidro(context, d.paleta.acentoClaro),
                ),
                const Spacer(),
                IconePrincipalDesenho(
                  icone: IconePrincipal.santo,
                  tamanho: 60,
                  cor: d.paleta.acentoClaro,
                ),
                const SizedBox(height: 12),
                Text(
                  d.liturgia.santo,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(40),
                ),
                const SizedBox(height: 10),
                Text(
                  fraseDoSanto(d.liturgia),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: ShemaColors.marfim,
                    shadows: [Shadow(color: Color(0xB3000000), blurRadius: 6)],
                  ),
                ),
                const SizedBox(height: 24),
                BotaoPrincipal(
                  texto: 'História do santo',
                  altura: 58,
                  cor: d.paleta.acento,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          HistoriaSantoScreen(decoracao: d, store: store),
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

/// Páginas principais do app público.
enum PaginaDabar { inicio, liturgia, conteudo, biblia, oracoes }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, this.paginaInicial});

  final ShemaStore store;
  final PaginaDabar? paginaInicial;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late PaginaDabar _pagina = widget.paginaInicial ?? PaginaDabar.inicio;
  bool _barrasVisiveis = true;

  bool _ouvirRolagem(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (n is UserScrollNotification) {
      if (n.direction == ScrollDirection.reverse && n.metrics.pixels > 24) {
        if (_barrasVisiveis) setState(() => _barrasVisiveis = false);
      } else if (n.direction == ScrollDirection.forward) {
        if (!_barrasVisiveis) setState(() => _barrasVisiveis = true);
      }
    } else if (n is ScrollUpdateNotification && n.metrics.pixels <= 0) {
      if (!_barrasVisiveis) setState(() => _barrasVisiveis = true);
    }
    return false;
  }

  late final _controlador = PageController(initialPage: _pagina.index);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  bool _pelaBarra = false;

  void _ir(PaginaDabar pagina) {
    if (pagina == _pagina) return;
    ShemaSom.instancia.tocar('trocar_pagina');
    ShemaSom.instancia.vibrarLeve();
    // A animação atravessa páginas intermediárias: o som já
    // tocou uma vez aqui, não repete a cada página passada
    // (copiado do Dabar original).
    _pelaBarra = true;
    _controlador
        .animateToPage(
          pagina.index,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() => _pelaBarra = false);
  }

  void _trocouPagina(int indice) {
    final pagina = PaginaDabar.values[indice];
    if (pagina == _pagina) return;
    // Arrastar para o lado também faz o som da troca de página,
    // não só a barra (copiado do Dabar original).
    if (!_pelaBarra) ShemaSom.instancia.tocar('trocar_pagina');
    setState(() {
      _pagina = pagina;
      // Página nova nasce com as barras à vista.
      _barrasVisiveis = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final decoracao = decoracaoDoDia();
    Widget flutuante(Widget filho, {required bool paraBaixo}) => IgnorePointer(
      ignoring: !_barrasVisiveis,
      child: AnimatedSlide(
        offset: _barrasVisiveis
            ? Offset.zero
            : Offset(0, paraBaixo ? 1.6 : -1.6),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: _barrasVisiveis ? 1 : 0,
          duration: const Duration(milliseconds: 280),
          child: filho,
        ),
      ),
    );
    final inset = MediaQuery.paddingOf(context);
    return TemaLiturgicoScope(
      paleta: decoracao.paleta,
      child: Scaffold(
        backgroundColor: ShemaColors.noite,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
            NotificationListener<ScrollNotification>(
              onNotification: _ouvirRolagem,
              child: PageView(
                controller: _controlador,
                onPageChanged: _trocouPagina,
                children: [
                  _InicioScreen(store: widget.store, aoIr: _ir),
                  LiturgiaScreen(store: widget.store),
                  ConteudoScreen(store: widget.store),
                  BibliaScreen(store: widget.store),
                  OracoesScreen(store: widget.store),
                ],
              ),
            ),
            // Sombra em degradê atrás do topo da casca, copiada
            // do Dabar original: os três elementos flutuam com o
            // conteúdo passando por trás deles. Some junto com
            // as barras ao descer e volta ao subir.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _barrasVisiveis ? 1 : 0,
                  duration: const Duration(milliseconds: 280),
                  child: Container(
                    height: inset.top + 104,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          for (final alfa in const [.58, .44, .28, .13, 0.0])
                            ShemaColors.fundoLimpo.withValues(alpha: alfa),
                        ],
                        stops: const [0, .28, .52, .76, 1],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Topo sem barra, copiado do Dabar original: logo ao
            // meio, só santo à esquerda e configurações à direita,
            // cada elemento flutuando por si só em vidro.
            Positioned(
              top: 0,
              left: 14,
              right: 14,
              child: SafeArea(
                bottom: false,
                child: flutuante(
                  _TopoDabar(
                    acento: decoracao.paleta.acento,
                    aoTocarLogo: () => _ir(PaginaDabar.inicio),
                    aoTocarSanto: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => HistoriaSantoScreen(
                          decoracao: decoracao,
                          store: widget.store,
                        ),
                      ),
                    ),
                    aoTocarConfig: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ConfiguracoesScreen(store: widget.store),
                      ),
                    ),
                  ),
                  paraBaixo: false,
                ),
              ),
            ),
            // Barra inferior fina, só ícones, copiada do Dabar
            // original: flutuante e translúcida, um pouco mais
            // para cima, confortável para o dedo sem encostar
            // na borda. Some descendo e volta subindo.
            Positioned(
              bottom: 0,
              left: 14,
              right: 14,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 38),
                  child: flutuante(
                    _BarraInferior(pagina: _pagina, aoIr: _ir),
                    paraBaixo: true,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Elemento flutuante do topo, copiado do Dabar original:
/// vidro desfocado tingido pela cor do tempo, flutuando sobre
/// sombra macia, sem borda.
Widget _flutuanteTopo(
  BuildContext context, {
  required Widget child,
  VoidCallback? onTap,
  String? rotulo,
}) {
  final caixa = Vidro(
    cor: Color.lerp(
      ShemaColors.superficie,
      TemaLiturgicoScope.de(context).acento,
      .16,
    )!,
    raio: BorderRadius.circular(999),
    padding: const EdgeInsets.all(5),
    elevacao: .8,
    // Flutua sobre as páginas que deslizam por trás: desfoque real.
    desfoque: 10,
    child: child,
  );
  if (onTap == null) return caixa;
  return Semantics(
    button: true,
    label: rotulo,
    child: GestureDetector(onTap: onTap, child: caixa),
  );
}

/// Botão redondo das telas internas, no mesmo vidro e tamanho
/// dos elementos flutuantes do topo copiados do Dabar original.
class _BotaoTopo extends StatelessWidget {
  const _BotaoTopo({
    required this.icone,
    required this.rotulo,
    required this.onPressed,
  });

  final IconePrincipal icone;
  final String rotulo;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _flutuanteTopo(
      context,
      rotulo: rotulo,
      onTap: onPressed,
      child: SizedBox(
        width: 32,
        height: 32,
        child: Center(
          child: IconePrincipalDesenho(
            icone: icone,
            tamanho: 22,
            cor: ShemaColors.douradoClaro,
          ),
        ),
      ),
    );
  }
}

class _TopoDabar extends StatelessWidget {
  const _TopoDabar({
    required this.acento,
    required this.aoTocarLogo,
    required this.aoTocarSanto,
    required this.aoTocarConfig,
  });

  final Color acento;
  final VoidCallback aoTocarLogo;
  final VoidCallback aoTocarSanto;
  final VoidCallback aoTocarConfig;

  @override
  Widget build(BuildContext context) {
    // Mesmas medidas do Dabar original em pé.
    const tamanhoTopo = 42.0;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _flutuanteTopo(
              context,
              rotulo: 'Santo do dia',
              onTap: aoTocarSanto,
              child: SizedBox(
                width: tamanhoTopo - 10,
                height: tamanhoTopo - 10,
                child: Center(
                  child: IconePrincipalDesenho(
                    icone: IconePrincipal.santo,
                    tamanho: tamanhoTopo - 20,
                    cor: ShemaColors.douradoClaro,
                  ),
                ),
              ),
            ),
          ),
          _flutuanteTopo(
            context,
            rotulo: 'Início',
            onTap: aoTocarLogo,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: MarcaLogoHorizontal(
                  altura: tamanhoTopo - 14,
                  corSol: acento,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _flutuanteTopo(
              context,
              rotulo: 'Configurações',
              onTap: aoTocarConfig,
              child: SizedBox(
                width: tamanhoTopo - 10,
                height: tamanhoTopo - 10,
                child: Center(
                  child: IconePrincipalDesenho(
                    icone: IconePrincipal.config,
                    tamanho: tamanhoTopo - 22,
                    cor: ShemaColors.douradoClaro,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarraInferior extends StatelessWidget {
  const _BarraInferior({required this.pagina, required this.aoIr});

  final PaginaDabar pagina;
  final ValueChanged<PaginaDabar> aoIr;

  @override
  Widget build(BuildContext context) {
    // Cores por página no mesmo espírito do Dabar original:
    // cada ícone com a sua cor, selecionado em dourado sólido.
    const itens = <(PaginaDabar, IconePrincipal, String, Color)>[
      (PaginaDabar.inicio, IconePrincipal.inicio, 'Início', ShemaColors.ceu),
      (
        PaginaDabar.liturgia,
        IconePrincipal.liturgia,
        'Liturgia',
        ShemaColors.oliva,
      ),
      (
        PaginaDabar.conteudo,
        IconePrincipal.conteudo,
        'Conteúdo',
        ShemaColors.vinho,
      ),
      (
        PaginaDabar.biblia,
        IconePrincipal.biblia,
        'Bíblia',
        ShemaColors.terracota,
      ),
      (
        PaginaDabar.oracoes,
        IconePrincipal.oracoes,
        'Orações',
        ShemaColors.dourado,
      ),
    ];
    return Vidro(
      cor: ShemaColors.superficieLimpa,
      raio: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      elevacao: 1.1,
      // Barra flutua sobre as páginas: desfoque real.
      desfoque: 10,
      child: Row(
        children: [
          for (final (destino, icone, rotulo, cor) in itens)
            Expanded(
              child: _ItemMenuPrincipal(
                rotulo: rotulo,
                icone: icone,
                cor: cor,
                selecionado: pagina == destino,
                onTap: () => aoIr(destino),
              ),
            ),
        ],
      ),
    );
  }
}

/// Item da barra inferior copiado do Dabar original: só ícone,
/// pílula dourada sólida com sombra quando selecionado.
class _ItemMenuPrincipal extends StatelessWidget {
  const _ItemMenuPrincipal({
    required this.rotulo,
    required this.icone,
    required this.cor,
    required this.selecionado,
    required this.onTap,
  });

  final String rotulo;
  final IconePrincipal icone;
  final Color cor;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selecionado,
      label: rotulo,
      child: Tooltip(
        message: rotulo,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              decoration: BoxDecoration(
                color: selecionado ? ShemaColors.dourado : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: selecionado
                    ? [
                        BoxShadow(
                          color: ShemaColors.dourado.withValues(alpha: .65),
                          offset: const Offset(0, 3),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                      ]
                    : const [],
              ),
              child: IconePrincipalDesenho(
                icone: icone,
                cor: selecionado ? ShemaColors.tinta : cor,
                tamanho: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Início editorial: capa do dia grande, publicação em destaque
/// e botão flutuante que abre a página de ferramentas.
class _InicioScreen extends StatelessWidget {
  const _InicioScreen({required this.store, required this.aoIr});

  final ShemaStore store;
  final ValueChanged<PaginaDabar> aoIr;

  @override
  Widget build(BuildContext context) {
    final liturgia = liturgiaDoDia(DateTime.now());
    final destaque = acervoPerfil.first;
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(14, 84, 14, 96),
          children: [
            _CapaEditorial(
              altura: 430,
              imagem: 'assets/capas/belem-escura.webp',
              kicker: 'L I T U R G I A   D E   H O J E',
              titulo: liturgia.titulo,
              citacao: liturgia.leituras.isEmpty
                  ? liturgia.tempo
                  : 'Evangelho · ${liturgia.leituras.last.referencia}',
              clara: false,
              aoTocar: () => aoIr(PaginaDabar.liturgia),
            ),
            const SizedBox(height: 18),
            const FaixaVitral(),
            const SizedBox(height: 18),
            _CardArtigo(artigo: destaque, store: store),
            const SizedBox(height: 18),
            BotaoPrincipal(
              texto: 'Continuar lendo',
              cor: ShemaColors.vitralVermelho,
              altura: 52,
              onPressed: () => aoIr(PaginaDabar.conteudo),
            ),
          ],
        ),
        Positioned(
          right: 18,
          bottom: 84,
          child: Tooltip(
            message: 'Ferramentas',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FerramentasScreen(store: store, aoIr: aoIr),
                  ),
                ),
                borderRadius: BorderRadius.circular(999),
                child: Vidro(
                  cor: ShemaColors.superficie,
                  raio: BorderRadius.circular(999),
                  alphaTopo: .7,
                  alphaBase: .55,
                  padding: const EdgeInsets.all(16),
                  child: const IconePrincipalDesenho(
                    icone: IconePrincipal.combate,
                    tamanho: 27,
                    cor: ShemaColors.douradoClaro,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Página de ferramentas: tudo organizado por caminho, cada
/// entrada com arte própria em faixa larga editorial.
class FerramentasScreen extends StatelessWidget {
  const FerramentasScreen({super.key, required this.store, required this.aoIr});

  final ShemaStore store;
  final ValueChanged<PaginaDabar> aoIr;

  @override
  Widget build(BuildContext context) {
    void empurrar(Widget tela) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => tela));
    void irPagina(PaginaDabar pagina) {
      Navigator.of(context).pop();
      aoIr(pagina);
    }

    final grupos = <(String, List<(String, String, VoidCallback)>)>[
      (
        'Rezar',
        [
          (
            'Terço guiado',
            'assets/capas/lamparina-escura.webp',
            () => irPagina(PaginaDabar.oracoes),
          ),
          (
            'Orações',
            'assets/capas/palavra-clara.webp',
            () => irPagina(PaginaDabar.oracoes),
          ),
          (
            'Manhã e noite',
            'assets/capas/capa-2026-12-21-comeca-o-dia-escutando.webp',
            () => empurrar(RotinaScreen(store: store)),
          ),
          (
            'Exame da noite',
            'assets/capas/capa-tres-perguntas-exame-de-consciencia.webp',
            () => empurrar(ExameScreen(store: store)),
          ),
        ],
      ),
      (
        'Escutar a Palavra',
        [
          (
            'Liturgia de hoje',
            'assets/capas/belem-escura.webp',
            () => irPagina(PaginaDabar.liturgia),
          ),
          (
            'Lectio Divina',
            'assets/capas/capa-2026-12-21-no-principio-era-a-palavra.webp',
            () => empurrar(LectioScreen(store: store)),
          ),
          (
            'Bíblia',
            'assets/capas/capa-2026-12-21-dabar-nao-e-so-palavra.webp',
            () => irPagina(PaginaDabar.biblia),
          ),
        ],
      ),
      (
        'Aprender e combater',
        [
          (
            'Publicações',
            'assets/capas/capa-a-luz-brilha-nas-trevas.webp',
            () => irPagina(PaginaDabar.conteudo),
          ),
          (
            'Catequese em stories',
            'assets/capas/porta-clara.webp',
            () => empurrar(CatequeseScreen(store: store)),
          ),
          (
            'Combate espiritual',
            'assets/capas/capa-as-armas-sao-simples.webp',
            () => empurrar(CombateScreen(store: store)),
          ),
          (
            'Santo do dia',
            'assets/capas/capa-de-greccio-para-o-mundo.webp',
            () => empurrar(
              HistoriaSantoScreen(decoracao: decoracaoDoDia(), store: store),
            ),
          ),
          (
            'Caminho do santo',
            'assets/capas/capa-2026-12-21-palomeras-altas-onde-tudo-comecou.webp',
            () => empurrar(
              CaminhoSantoScreen(store: store, decoracao: decoracaoDoDia()),
            ),
          ),
        ],
      ),
    ];
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        children: [
          const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 66, 14, 30),
              children: [
                for (final (grupo, itens) in grupos) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 18, 6, 12),
                    child: Text(
                      grupo.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.2,
                        color: ShemaColors.douradoClaro,
                      ),
                    ),
                  ),
                  for (final (rotulo, imagem, aoTocar) in itens) ...[
                    _FaixaFerramenta(
                      rotulo: rotulo,
                      imagem: imagem,
                      aoTocar: aoTocar,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 14,
            child: SafeArea(child: _voltarVidro(context, ShemaColors.marfim)),
          ),
        ],
      ),
    );
  }
}

class _FaixaFerramenta extends StatelessWidget {
  const _FaixaFerramenta({
    required this.rotulo,
    required this.imagem,
    required this.aoTocar,
  });

  final String rotulo;
  final String imagem;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(26),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: SizedBox(
            height: 118,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(imagem, fit: BoxFit.cover),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black.withValues(alpha: .72),
                        Colors.black.withValues(alpha: .25),
                        Colors.transparent,
                      ],
                      stops: const [0, .55, 1],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 24, right: 90),
                    child: Text(
                      rotulo,
                      style: const TextStyle(
                        fontFamily: 'ShemaSerif',
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w700,
                        fontSize: 25,
                        height: 1.15,
                        color: ShemaColors.marfim,
                      ),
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

/// Capa no estilo do perfil: imagem gerada, kicker espaçado,
/// título em serifada elegante e citação, clara ou escura.
class _CapaEditorial extends StatelessWidget {
  const _CapaEditorial({
    required this.imagem,
    required this.kicker,
    required this.titulo,
    this.citacao,
    required this.clara,
    this.aoTocar,
    this.altura = 430,
  });

  final String imagem;
  final String kicker;
  final String titulo;
  final String? citacao;
  final bool clara;
  final VoidCallback? aoTocar;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final corTexto = clara ? const Color(0xFF2A1D12) : ShemaColors.marfim;
    final conteudo = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ShemaColors.vitralChumbo.withValues(alpha: .8),
          width: 1.6,
        ),
      ),
      child: ClipRRect(
      borderRadius: BorderRadius.circular(22.4),
      child: SizedBox(
        height: altura,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(imagem, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      kicker,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                        color: corTexto.withValues(alpha: .85),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 300,
                        child: Text(
                          titulo,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'ShemaSerif',
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w700,
                            fontSize: 29,
                            height: 1.18,
                            color: corTexto,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (citacao != null) const SizedBox(height: 8),
                  if (citacao != null)
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: 300,
                          child: Text(
                            citacao!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'ShemaSerif',
                              fontSize: 15,
                              color: corTexto.withValues(alpha: .88),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
    if (aoTocar == null) return conteudo;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(24),
        child: conteudo,
      ),
    );
  }
}

/// Publicação do feed (Cainã, 25/12/2026 18:59): cada conteúdo
/// como post de rede social — cabeçalho do perfil, arte grande
/// própria de ponta a ponta com título e citação sobre ela, e
/// tocar abre o aprofundamento completo. Sem cara de card.
class _CardArtigo extends StatelessWidget {
  const _CardArtigo({required this.artigo, this.store, this.aoTocarTag});

  final ArtigoPerfil artigo;
  final ShemaStore? store;
  final ValueChanged<String>? aoTocarTag;

  @override
  Widget build(BuildContext context) {
    final corTexto = artigo.clara
        ? const Color(0xFF2A1D12)
        : ShemaColors.marfim;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ArtigoScreen(artigo: artigo, store: store),
          ),
        ),
        borderRadius: BorderRadius.circular(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(artigo.capaEfetiva, fit: BoxFit.cover),
                // Véu suave só onde o texto mora, para a arte
                // continuar inteira e o título legível.
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        (artigo.clara ? const Color(0xFFFFF6E6) : Colors.black)
                            .withValues(alpha: .42),
                        Colors.transparent,
                        Colors.transparent,
                        (artigo.clara ? const Color(0xFFFFF6E6) : Colors.black)
                            .withValues(alpha: .78),
                      ],
                      stops: const [0, .3, .55, 1],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
                  child: Column(
                    children: [
                      Text(
                        artigo.kicker.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                          color: corTexto.withValues(alpha: .9),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: 320,
                            child: Text(
                              artigo.titulo,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'ShemaSerif',
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w700,
                                fontSize: 31,
                                height: 1.18,
                                color: corTexto,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final tag in artigo.tags)
                            GestureDetector(
                              onTap: aoTocarTag == null
                                  ? null
                                  : () => aoTocarTag!(tag),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: .38),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: corTexto.withValues(alpha: .45),
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: corTexto,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '“${artigo.citacao}”',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'ShemaSerif',
                          fontSize: 16.5,
                          height: 1.35,
                          color: corTexto.withValues(alpha: .94),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        artigo.referencia,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: corTexto.withValues(alpha: .85),
                        ),
                      ),
                    ],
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

/// Acervo completo das publicações, por seção.
class ConteudoScreen extends StatefulWidget {
  const ConteudoScreen({super.key, this.store});

  final ShemaStore? store;

  @override
  State<ConteudoScreen> createState() => _ConteudoScreenState();
}

class _ConteudoScreenState extends State<ConteudoScreen> {
  String? _secao;
  String? _tag;
  String _busca = '';

  Future<void> _abrirFiltros(List<String> secoes) async {
    final escolhida = await showModalBottomSheet<String?>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Vidro(
        cor: ShemaColors.superficie,
        raio: const BorderRadius.vertical(top: Radius.circular(28)),
        alphaTopo: .82,
        alphaBase: .72,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Seções',
              textAlign: TextAlign.center,
              style: estiloTitulo(24, cor: ShemaColors.douradoClaro),
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _ChipSecao(
                  rotulo: 'Tudo',
                  ativo: _secao == null,
                  aoTocar: () => Navigator.of(context).pop(''),
                ),
                for (final secao in secoes)
                  _ChipSecao(
                    rotulo: secao,
                    ativo: _secao == secao,
                    aoTocar: () => Navigator.of(context).pop(secao),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (escolhida == null || !mounted) return;
    setState(() => _secao = escolhida.isEmpty ? null : escolhida);
  }

  @override
  Widget build(BuildContext context) {
    final secoes = <String>{for (final artigo in acervoPerfil) artigo.secao}
        .toList();
    final tags = <String>{
      for (final artigo in acervoPerfil) ...artigo.tags,
    }.toList()..sort();
    final busca = _busca.trim().toLowerCase();
    final artigos = [
      for (final artigo in acervoPerfil)
        if ((_secao == null || artigo.secao == _secao) &&
            (_tag == null || artigo.tags.contains(_tag)) &&
            (busca.isEmpty ||
                artigo.titulo.toLowerCase().contains(busca) ||
                artigo.secao.toLowerCase().contains(busca) ||
                artigo.tags.any((t) => t.toLowerCase().contains(busca))))
          artigo,
    ];
    return Stack(
      children: [
        ListView(
          // Feed de aprendizado: cards grandes arredondados com
          // pequena margem da borda, rolagem contínua.
          padding: const EdgeInsets.fromLTRB(14, 84, 14, 96),
          children: [
            Vidro(
              cor: ShemaColors.superficie,
              raio: BorderRadius.circular(999),
              alphaTopo: .6,
              alphaBase: .45,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                onChanged: (v) => setState(() => _busca = v),
                style: const TextStyle(fontSize: 16, color: ShemaColors.marfim),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Pesquisar por tema',
                  hintStyle: TextStyle(
                    fontSize: 16,
                    color: ShemaColors.marfim.withValues(alpha: .6),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _ChipSecao(
                    rotulo: 'Tudo',
                    ativo: _tag == null,
                    aoTocar: () => setState(() => _tag = null),
                  ),
                  for (final tag in tags)
                    _ChipSecao(
                      rotulo: tag,
                      ativo: _tag == tag,
                      aoTocar: () =>
                          setState(() => _tag = _tag == tag ? null : tag),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            for (final artigo in artigos) ...[
              _CardArtigo(
                artigo: artigo,
                store: widget.store,
                aoTocarTag: (tag) => setState(() => _tag = tag),
              ),
              const SizedBox(height: 20),
            ],
          ],
        ),
        Positioned(
          left: 18,
          bottom: 84,
          child: Tooltip(
            message: 'Seções',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _abrirFiltros(secoes),
                borderRadius: BorderRadius.circular(999),
                child: Vidro(
                  cor: ShemaColors.superficie,
                  raio: BorderRadius.circular(999),
                  alphaTopo: .62,
                  alphaBase: .5,
                  padding: const EdgeInsets.all(13),
                  child: const IconePrincipalDesenho(
                    icone: IconePrincipal.conteudo,
                    tamanho: 25,
                    cor: ShemaColors.douradoClaro,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChipSecao extends StatelessWidget {
  const _ChipSecao({
    required this.rotulo,
    required this.ativo,
    required this.aoTocar,
  });

  final String rotulo;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: aoTocar,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: ativo
                  ? ShemaColors.dourado.withValues(alpha: .28)
                  : ShemaColors.superficie.withValues(alpha: .55),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: ativo
                    ? ShemaColors.douradoClaro
                    : ShemaColors.marfim.withValues(alpha: .25),
              ),
            ),
            child: Text(
              rotulo,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: ativo
                    ? ShemaColors.douradoClaro
                    : ShemaColors.marfim.withValues(alpha: .85),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Artigo em leitura corrida, sem card, capa no estilo do perfil.
class ArtigoScreen extends StatelessWidget {
  const ArtigoScreen({super.key, required this.artigo, this.store});

  final ArtigoPerfil artigo;

  /// Para abrir a catequese em stories deste artigo.
  final ShemaStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        children: [
          const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
              children: [
                Row(
                  children: [
                    _BotaoTopo(
                      icone: IconePrincipal.voltar,
                      rotulo: 'Voltar',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Center(child: MarcaLogoHorizontal(altura: 30)),
                    ),
                    const SizedBox(width: 42),
                  ],
                ),
                const SizedBox(height: 14),
                _CapaEditorial(
                  imagem: artigo.capaEfetiva,
                  kicker: artigo.kicker.toUpperCase(),
                  titulo: artigo.titulo,
                  citacao: '“${artigo.citacao}”\n${artigo.referencia}',
                  clara: artigo.clara,
                  altura: 400,
                ),
                const SizedBox(height: 24),
                for (final paragrafo in artigo.paragrafos) ...[
                  Text(
                    paragrafo,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                      fontFamily: 'ShemaSerif',
                      fontSize: 18,
                      height: 1.62,
                      color: ShemaColors.marfim,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (store != null) ...[
                  BotaoPrincipal(
                    texto: 'Catequese em stories',
                    iconeDabar: IconePrincipal.catequese,
                    cor: ShemaColors.dourado,
                    altura: 52,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => StoriesCaminhoScreen(
                          store: store!,
                          telas: catequeseDoArtigo(artigo),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                BotaoPrincipal(
                  texto: 'Ver no Instagram',
                  cor: ShemaColors.vinho,
                  altura: 52,
                  onPressed: () => launchUrl(
                    Uri.parse('https://www.instagram.com/dabar.catolico/'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ConfiguracoesScreen extends StatelessWidget {
  const ConfiguracoesScreen({super.key, required this.store});

  final ShemaStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        children: [
          const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
              children: [
                Row(
                  children: [
                    _BotaoTopo(
                      icone: IconePrincipal.voltar,
                      rotulo: 'Voltar',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Center(child: MarcaLogoHorizontal(altura: 30)),
                    ),
                    const SizedBox(width: 42),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Configurações',
                  style: estiloTitulo(30, cor: ShemaColors.douradoClaro),
                ),
                const SizedBox(height: 16),
                _LinhaConfig(
                  rotulo: 'Voz das orações e do terço',
                  icone: IconePrincipal.sino,
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => VozesScreen(store: store),
                    ),
                  ),
                ),
                _LinhaConfig(
                  rotulo: 'Lembretes',
                  icone: IconePrincipal.sino,
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LembretesScreen(),
                    ),
                  ),
                ),
                _LinhaConfig(
                  rotulo: 'Atualização do app',
                  icone: IconePrincipal.renovar,
                  aoTocar: () =>
                      checarAtualizacao(context, manual: true, store: store),
                ),
                _LinhaConfig(
                  rotulo: 'Créditos',
                  icone: IconePrincipal.conteudo,
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CreditosScreen(),
                    ),
                  ),
                ),
                _LinhaConfig(
                  rotulo: 'Sugestões, melhorias e erros',
                  icone: IconePrincipal.conteudo,
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SugestoesScreen(),
                    ),
                  ),
                ),
                _LinhaConfig(
                  rotulo: '@dabar.catolico no Instagram',
                  icone: IconePrincipal.moldura,
                  aoTocar: () => launchUrl(
                    Uri.parse('https://www.instagram.com/dabar.catolico/'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinhaConfig extends StatelessWidget {
  const _LinhaConfig({
    required this.rotulo,
    required this.icone,
    required this.aoTocar,
  });

  final String rotulo;
  final IconePrincipal icone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: aoTocar,
          borderRadius: BorderRadius.circular(20),
          child: Vidro(
            cor: ShemaColors.superficie,
            raio: BorderRadius.circular(20),
            alphaTopo: .5,
            alphaBase: .36,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                IconePrincipalDesenho(
                  icone: icone,
                  tamanho: 26,
                  cor: ShemaColors.douradoClaro,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    rotulo,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ShemaColors.marfim,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: ShemaColors.marfim.withValues(alpha: .7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sugestões, melhorias e erros — análise contínua da equipe.
/// Sem conta e sem servidor próprio por enquanto: o texto é
/// guardado no aparelho e copiado para envio pelo Instagram
/// do perfil. Trocar por backend neutro quando existir, sem
/// expor conta pessoal (anonimato).
class SugestoesScreen extends StatefulWidget {
  const SugestoesScreen({super.key});
  @override
  State<SugestoesScreen> createState() => _SugestoesScreenState();
}

class _SugestoesScreenState extends State<SugestoesScreen> {
  String _tipo = 'Sugestão';
  final _texto = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final mensagem = _texto.text.trim();
    if (mensagem.isEmpty || _enviando) return;
    setState(() => _enviando = true);
    final prefs = await SharedPreferences.getInstance();
    final lista = prefs.getStringList('sugestoes_enviadas') ?? [];
    lista.add('$_tipo: $mensagem');
    await prefs.setStringList('sugestoes_enviadas', lista);
    await Clipboard.setData(
      ClipboardData(text: '[$_tipo — Verbum Logos Dabar]\n$mensagem'),
    );
    await launchUrl(
      Uri.parse('https://www.instagram.com/dabar.catolico/'),
      mode: LaunchMode.externalApplication,
    );
    if (!mounted) return;
    setState(() => _enviando = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Texto copiado. Cole na mensagem do perfil.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        children: [
          const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
              children: [
                Row(
                  children: [
                    _BotaoTopo(
                      icone: IconePrincipal.voltar,
                      rotulo: 'Voltar',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Center(child: MarcaLogoHorizontal(altura: 30)),
                    ),
                    const SizedBox(width: 42),
                  ],
                ),
                const SizedBox(height: 18),
                // Capa no estilo do perfil: impasto inteiro,
                // título serifado, sem borda ornamentada na capa.
                const _CapaEditorial(
                  altura: 300,
                  imagem: 'assets/capas/palavra-clara.webp',
                  kicker: 'S U G E S T Õ E S',
                  titulo: 'Ajude o app a crescer',
                  citacao: 'Sugestão, melhoria ou erro',
                  clara: true,
                ),
                const SizedBox(height: 18),
                const FaixaVitral(),
                const SizedBox(height: 18),
                Row(
                  children: [
                    for (final (tipo, cor) in [
                      ('Sugestão', ShemaColors.vitralAzul),
                      ('Melhoria', ShemaColors.vitralDourado),
                      ('Erro', ShemaColors.vitralVermelho),
                    ]) ...[
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tipo = tipo),
                          child: Vidro(
                            cor: _tipo == tipo
                                ? cor
                                : ShemaColors.superficie,
                            raio: BorderRadius.circular(999),
                            alphaTopo: _tipo == tipo ? .92 : .5,
                            alphaBase: _tipo == tipo ? .85 : .36,
                            bordaCor: cor.withValues(alpha: .8),
                            bordaLargura: 1.4,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            child: Text(
                              tipo,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: _tipo == tipo &&
                                        cor == ShemaColors.vitralDourado
                                    ? ShemaColors.tinta
                                    : ShemaColors.marfim,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (tipo != 'Erro') const SizedBox(width: 10),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                Vidro(
                  cor: ShemaColors.superficie,
                  raio: BorderRadius.circular(28),
                  alphaTopo: .5,
                  alphaBase: .36,
                  bordaCor: ShemaColors.vitralChumbo.withValues(alpha: .8),
                  bordaLargura: 1.6,
                  padding: const EdgeInsets.all(18),
                  child: TextField(
                    controller: _texto,
                    minLines: 6,
                    maxLines: 10,
                    style: const TextStyle(
                      color: ShemaColors.marfim,
                      fontSize: 17,
                      height: 1.4,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Escreva aqui…',
                      hintStyle: TextStyle(color: ShemaColors.areia),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                BotaoPrincipal(
                  texto: 'Enviar',
                  cor: ShemaColors.vitralVermelho,
                  altura: 56,
                  onPressed: _enviando ? null : _enviar,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
