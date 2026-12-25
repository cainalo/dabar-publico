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

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'biblia.dart';
import 'biblia_marcacoes.dart';
import 'comentarios_biblia.dart';
import 'conteudo_perfil.dart';
import 'escolha_leitura.dart';
import 'icones_principais.dart';
import 'icones_versiculo.dart';
import 'liturgia.dart';
import 'marca.dart';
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
                      builder: (_) => HistoriaSantoScreen(decoracao: d),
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
  late final _controlador = PageController(initialPage: _pagina.index);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _ir(PaginaDabar pagina) {
    if (pagina == _pagina) return;
    _controlador.animateToPage(
      pagina.index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _trocouPagina(int indice) {
    final pagina = PaginaDabar.values[indice];
    if (pagina == _pagina) return;
    setState(() => _pagina = pagina);
    ShemaSom.instancia.tocar('trocar_pagina');
  }

  @override
  Widget build(BuildContext context) {
    final decoracao = decoracaoDoDia();
    return TemaLiturgicoScope(
      paleta: decoracao.paleta,
      child: Scaffold(
        backgroundColor: ShemaColors.noite,
        body: Stack(
          children: [
            const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _TopoDabar(
                    aoTocarLogo: () => _ir(PaginaDabar.inicio),
                    aoTocarSanto: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            HistoriaSantoScreen(decoracao: decoracao),
                      ),
                    ),
                    aoTocarConfig: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ConfiguracoesScreen(store: widget.store),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _controlador,
                      onPageChanged: _trocouPagina,
                      children: [
                        _InicioScreen(store: widget.store, aoIr: _ir),
                        LiturgiaScreen(store: widget.store),
                        const ConteudoScreen(),
                        BibliaScreen(store: widget.store),
                        OracoesScreen(store: widget.store),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 14,
              child: SafeArea(
                top: false,
                child: _BarraInferior(pagina: _pagina, aoIr: _ir),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopoDabar extends StatelessWidget {
  const _TopoDabar({
    required this.aoTocarLogo,
    required this.aoTocarSanto,
    required this.aoTocarConfig,
  });

  final VoidCallback aoTocarLogo;
  final VoidCallback aoTocarSanto;
  final VoidCallback aoTocarConfig;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
      child: Row(
        children: [
          _BotaoTopo(
            icone: IconePrincipal.santo,
            rotulo: 'Santo do dia',
            onPressed: aoTocarSanto,
          ),
          Expanded(
            child: GestureDetector(
              onTap: aoTocarLogo,
              behavior: HitTestBehavior.opaque,
              child: const Center(child: MarcaLogoHorizontal(altura: 34)),
            ),
          ),
          _BotaoTopo(
            icone: IconePrincipal.config,
            rotulo: 'Configurações',
            onPressed: aoTocarConfig,
          ),
        ],
      ),
    );
  }
}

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
    return Tooltip(
      message: rotulo,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(999),
          child: Vidro(
            cor: ShemaColors.superficie,
            raio: BorderRadius.circular(999),
            alphaTopo: .55,
            alphaBase: .4,
            padding: const EdgeInsets.all(10),
            child: IconePrincipalDesenho(
              icone: icone,
              tamanho: 23,
              cor: ShemaColors.marfim,
            ),
          ),
        ),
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
    const itens = <(PaginaDabar, IconePrincipal, String)>[
      (PaginaDabar.inicio, IconePrincipal.inicio, 'Início'),
      (PaginaDabar.liturgia, IconePrincipal.liturgia, 'Liturgia'),
      (PaginaDabar.conteudo, IconePrincipal.conteudo, 'Conteúdo'),
      (PaginaDabar.biblia, IconePrincipal.biblia, 'Bíblia'),
      (PaginaDabar.oracoes, IconePrincipal.oracoes, 'Orações'),
    ];
    return Vidro(
      cor: ShemaColors.superficie,
      raio: BorderRadius.circular(999),
      alphaTopo: .72,
      alphaBase: .58,
      elevacao: 1.2,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: Row(
        children: [
          for (final (destino, icone, rotulo) in itens)
            Expanded(
              child: Tooltip(
                message: rotulo,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => aoIr(destino),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: pagina == destino
                            ? ShemaColors.dourado.withValues(alpha: .22)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Center(
                        child: IconePrincipalDesenho(
                          icone: icone,
                          tamanho: 23,
                          cor: pagina == destino
                              ? ShemaColors.douradoClaro
                              : ShemaColors.marfim.withValues(alpha: .75),
                        ),
                      ),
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

/// Início editorial: capa do dia no estilo do perfil, atalhos e
/// o acervo mais recente alternando claro e escuro.
class _InicioScreen extends StatelessWidget {
  const _InicioScreen({required this.store, required this.aoIr});

  final ShemaStore store;
  final ValueChanged<PaginaDabar> aoIr;

  @override
  Widget build(BuildContext context) {
    final liturgia = liturgiaDoDia(DateTime.now());
    final recentes = acervoPerfil.take(4).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 86),
      children: [
        _CapaEditorial(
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
        Row(
          children: [
            Expanded(
              child: _Atalho(
                rotulo: 'Santo do dia',
                icone: IconePrincipal.santo,
                aoTocar: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        HistoriaSantoScreen(decoracao: decoracaoDoDia()),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Atalho(
                rotulo: 'Terço guiado',
                icone: IconePrincipal.oracoes,
                aoTocar: () => aoIr(PaginaDabar.oracoes),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Atalho(
                rotulo: 'Bíblia',
                icone: IconePrincipal.biblia,
                aoTocar: () => aoIr(PaginaDabar.biblia),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        for (final artigo in recentes) ...[
          _CardArtigo(artigo: artigo),
          const SizedBox(height: 14),
        ],
        BotaoPrincipal(
          texto: 'Ver todo o conteúdo',
          cor: ShemaColors.vinho,
          altura: 52,
          onPressed: () => aoIr(PaginaDabar.conteudo),
        ),
      ],
    );
  }
}

class _Atalho extends StatelessWidget {
  const _Atalho({
    required this.rotulo,
    required this.icone,
    required this.aoTocar,
  });

  final String rotulo;
  final IconePrincipal icone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(20),
        child: Vidro(
          cor: ShemaColors.superficie,
          raio: BorderRadius.circular(20),
          alphaTopo: .5,
          alphaBase: .36,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Column(
            children: [
              IconePrincipalDesenho(
                icone: icone,
                tamanho: 30,
                cor: ShemaColors.douradoClaro,
              ),
              const SizedBox(height: 6),
              Text(
                rotulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: ShemaColors.marfim,
                ),
              ),
            ],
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
    final conteudo = ClipRRect(
      borderRadius: BorderRadius.circular(24),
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

class _CardArtigo extends StatelessWidget {
  const _CardArtigo({required this.artigo});

  final ArtigoPerfil artigo;

  @override
  Widget build(BuildContext context) {
    return _CapaEditorial(
      imagem: artigo.capaEfetiva,
      kicker: artigo.kicker.toUpperCase(),
      titulo: artigo.titulo,
      // Citação no card é conteúdo aprovado (Cainã, 2026-12-25 15:35:
      // "Os cards dos conteúdos estavam bons"), não texto explicativo.
      citacao: '“${artigo.citacao}”\n${artigo.referencia}',
      clara: artigo.clara,
      altura: 360,
      aoTocar: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ArtigoScreen(artigo: artigo)),
      ),
    );
  }
}

/// Acervo completo das publicações, por seção.
class ConteudoScreen extends StatefulWidget {
  const ConteudoScreen({super.key});

  @override
  State<ConteudoScreen> createState() => _ConteudoScreenState();
}

class _ConteudoScreenState extends State<ConteudoScreen> {
  String? _secao;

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
    final artigos = [
      for (final artigo in acervoPerfil)
        if (_secao == null || artigo.secao == _secao) artigo,
    ];
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 86),
          children: [
            // Sem título com o nome da página no topo (Cainã,
            // 25/12/2026 15:37): os cards são o conteúdo, direto.
            for (final artigo in artigos) ...[
              _CardArtigo(artigo: artigo),
              const SizedBox(height: 14),
            ],
          ],
        ),
        Positioned(
          left: 18,
          bottom: 76,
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
  const ArtigoScreen({super.key, required this.artigo});

  final ArtigoPerfil artigo;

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
                const SizedBox(height: 8),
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
