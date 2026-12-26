import 'package:dabar/conteudo_perfil.dart';
import 'package:dabar/liturgia.dart';
import 'package:dabar/main.dart';
import 'package:dabar/oracoes.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/store.dart';
import 'package:dabar/update.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('acervo reúne as publicações em versão completa', () {
    // 17 na primeira versão: os 3 do pacote de 23/12 nunca
    // publicado no Instagram ficam segurados fora do app
    // (conteudo-segurado-23-12.md) até o Cainã decidir.
    expect(acervoPerfil.length, 17);
    final idsAcervo = acervoPerfil.map((a) => a.id);
    expect(idsAcervo, isNot(contains('deus-se-fez-homem')));
    expect(idsAcervo, isNot(contains('a-palavra-se-fez-carne')));
    expect(idsAcervo, isNot(contains('sao-paulo-novo-arcebispo-dom-sergio')));
    final ids = acervoPerfil.map((a) => a.id).toSet();
    expect(ids.length, acervoPerfil.length);
    for (final artigo in acervoPerfil) {
      expect(artigo.titulo.trim(), isNotEmpty);
      expect(artigo.citacao.trim(), isNotEmpty);
      expect(artigo.paragrafos.length, greaterThanOrEqualTo(2));
      final texto = artigo.paragrafos.join(' ').toLowerCase();
      expect(texto.contains('studio de cartões'), isFalse);
      expect(texto.contains('ficha escaneada'), isFalse);
    }
    // Capas alternam clara e escura na ordem do acervo.
    for (var i = 1; i < acervoPerfil.length; i++) {
      expect(acervoPerfil[i].clara, isNot(acervoPerfil[i - 1].clara));
    }
  });

  test('liturgia do Natal tem leituras completas', () {
    final liturgia = liturgiaDoDia(DateTime(2026, 12, 25));
    expect(liturgia.leituras, isNotEmpty);
    expect(
      liturgia.leituras.map((l) => l.referencia).join(' '),
      contains('Jo 1'),
    );
  });

  test('terço guiado sem intenções pessoais', () {
    final passos = passosDoTerco(ConjuntoMisterios.gozosos);
    expect(passos.length, greaterThan(50));
    expect(passos.where((p) => p.titulo == 'Intenções'), isEmpty);
  });

  testWidgets('app abre no início editorial', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DabarApp(store: ShemaStore()));
    await tester.pump(const Duration(milliseconds: 300));
    // Barra inferior fina, só ícones, sem legenda (Cainã, 2026-12-25).
    expect(find.text('Início'), findsNothing);
    expect(find.text('Orações'), findsNothing);
    // Sem título de seção desnecessário (Cainã, 2026-12-25 15:32),
    // mas a citação no card do artigo fica: "Os cards dos conteúdos
    // estavam bons" (Cainã, 2026-12-25 15:35).
    expect(find.text('Do perfil, mais completo'), findsNothing);
    expect(
      find.textContaining('Quero representar o Menino nascido em Belém'),
      findsWidgets,
    );
    expect(find.text('Studio'), findsNothing);
  });

  testWidgets('conteúdo lista o acervo', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DabarApp(store: ShemaStore(), paginaInicial: PaginaDabar.conteudo),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // Sem título com o nome da página no topo (Cainã, 25/12/2026
    // 15:37: "O título que estou dizendo é o 'conteúdo' no topo").
    expect(find.text('Conteúdo'), findsNothing);
    // Sem texto explicativo da página (Cainã, 2026-12-25).
    expect(
      find.text('Todas as publicações do @dabar.catolico, mais completas.'),
      findsNothing,
    );
    // Citação no card é conteúdo aprovado (Cainã, 2026-12-25 15:35).
    expect(
      find.textContaining('Quero representar o Menino nascido em Belém'),
      findsWidgets,
    );
  });

  // Mesmo problema do Conteúdo (Cainã, 25/12/2026 15:37).
  testWidgets('bíblia sem título com o nome da página', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DabarApp(store: ShemaStore(), paginaInicial: PaginaDabar.biblia),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Bíblia'), findsNothing);
    expect(find.text('Buscar'), findsWidgets);
  });

  testWidgets('orações sem título com o nome da página', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DabarApp(store: ShemaStore(), paginaInicial: PaginaDabar.oracoes),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Orações'), findsNothing);
    expect(find.text('Terço guiado'), findsWidgets);
  });

  test('artigo tem capa clara ou escura coerente', () {
    const artigo = ArtigoPerfil(
      id: 'x',
      secao: 'Doutrina',
      kicker: 'Doutrina',
      titulo: 'Título',
      citacao: 'Citação',
      referencia: 'Jo 1,1',
      clara: true,
      paragrafos: ['Um.', 'Dois.'],
    );
    expect(artigo.capaEfetiva, contains('clara'));
  });

  test('atualização lê versão e novidades do corpo da release', () {
    expect(
      urlVersao,
      'https://api.github.com/repos/cainalo/dabar-publico/releases/latest',
    );
    // Comparação inclui o build.
    expect(compararVersoes('1.0.0+2', '1.0.0+1'), greaterThan(0));
    expect(compararVersoes('1.0.0+1', '1.0.0+1'), 0);
    expect(compararVersoes('1.0.1+1', '1.0.0+9'), greaterThan(0));
    final novidades = novidadesDaRelease(
      'Dabar-Version: 1.0.0+1\n'
      'Dabar-Novidades:\n'
      '- O Dabar chegou | O app do perfil para todos. | '
      'assets/novidades/inicio.webp\n'
      '- Liturgia de cada dia | Leituras completas. | '
      'assets/novidades/liturgia.webp\n',
    );
    expect(novidades.length, 2);
    expect(novidades.first.titulo, 'O Dabar chegou');
    expect(novidades.first.imagem, 'assets/novidades/inicio.webp');
    // Tour só depois de atualizar, uma vez só.
    expect(deveMostrarTour(versaoVista: '', atual: '1.0.0+1'), isFalse);
    expect(deveMostrarTour(versaoVista: '1.0.0+1', atual: '1.0.0+1'), isFalse);
    expect(deveMostrarTour(versaoVista: '1.0.0+1', atual: '1.0.1+2'), isTrue);
  });

  test('atualização só baixa da release oficial, por HTTPS', () {
    expect(
      urlDownloadOficial(
        'https://github.com/cainalo/dabar-publico/releases/download/'
        'dabar-2/Dabar.apk',
      ),
      isTrue,
    );
    // Outro site, outro repo, outro arquivo e HTTP: recusados.
    expect(urlDownloadOficial('https://exemplo.com/Dabar.apk'), isFalse);
    expect(
      urlDownloadOficial(
        'https://github.com/outro/dabar-publico/releases/download/'
        'dabar-2/Dabar.apk',
      ),
      isFalse,
    );
    expect(
      urlDownloadOficial(
        'https://github.com/cainalo/dabar-publico/releases/download/'
        'dabar-2/Outro.apk',
      ),
      isFalse,
    );
    expect(
      urlDownloadOficial(
        'http://github.com/cainalo/dabar-publico/releases/download/'
        'dabar-2/Dabar.apk',
      ),
      isFalse,
    );
    // Redirecionamento só para os endereços do GitHub.
    expect(
      redirecionamentoOficial(
        Uri.parse('https://release-assets.githubusercontent.com/x'),
      ),
      isTrue,
    );
    expect(
      redirecionamentoOficial(Uri.parse('https://exemplo.com/x')),
      isFalse,
    );
    // Imagem de novidade da rede: só do próprio repositório.
    expect(
      imagemNovidadeOficial(
        'https://raw.githubusercontent.com/cainalo/dabar-publico/'
        'main/assets/novidades_b64/inicio.b64',
      ),
      isTrue,
    );
    expect(imagemNovidadeOficial('https://exemplo.com/inicio.webp'), isFalse);
  });
}
