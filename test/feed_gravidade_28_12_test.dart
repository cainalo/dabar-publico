// Correções Cainã 2026-12-28: abinha acompanhando o dedo,
// barra auxiliar como chão da gravidade, pegar elemento no
// ar, funções clicáveis na gravidade, colisão empurrando sem
// atravessar (formato cápsula, VLD não é quadrado) e travado
// que não arrasta.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/barra_auxiliar.dart';
import 'package:dabar/topo_arrastavel_gravidade.dart';

Widget _app(
  GlobalKey<TopoArrastavelGravidadeState> chave, {
  VoidCallback? aoConfig,
}) {
  Widget caixa(Color cor, String texto) => Container(
    decoration: BoxDecoration(
      color: cor,
      borderRadius: BorderRadius.circular(999),
    ),
    alignment: Alignment.center,
    child: Text(texto, style: const TextStyle(color: Colors.white)),
  );
  return MaterialApp(
    // Ripple sem shader ink sparkle (não carrega no teste).
    theme: ThemeData(splashFactory: InkRipple.splashFactory),
    home: Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: TopoArrastavelGravidade(
              key: chave,
              chaoY: 760,
              topoY: 8,
              elementos: [
                ElementoTopo(
                  id: 'perfil',
                  rotulo: 'Perfil',
                  tamanho: const Size(42, 42),
                  child: caixa(Colors.blue, 'P'),
                ),
                ElementoTopo(
                  id: 'logo',
                  rotulo: 'Verbum Logos Dabar',
                  tamanho: const Size(88, 42),
                  child: caixa(Colors.indigo, 'VLD'),
                ),
                ElementoTopo(
                  id: 'configuracoes',
                  rotulo: 'Configurações',
                  tamanho: const Size(42, 42),
                  onTap: aoConfig,
                  child: caixa(Colors.brown, 'C'),
                ),
              ],
            ),
          ),
          const BarraAuxiliarAbinhas(child: Center(child: Text('funções'))),
        ],
      ),
    ),
  );
}

Future<void> _assentar(WidgetTester tester) async {
  for (var i = 0; i < 700; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  testWidgets('abinha acompanha o dedo e barra fecha arrastando para fora', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(GlobalKey()));
    await tester.pump();
    final abinha = find.byKey(const ValueKey('abinha-esquerda'));
    expect(abinha, findsOneWidget);
    final gesto = await tester.startGesture(tester.getCenter(abinha));
    for (var i = 0; i < 7; i++) {
      await gesto.moveBy(const Offset(10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // No meio do arrasto a barra já surgiu, seguindo o dedo,
    // ainda sem largura total — e a abinha segue montada.
    final larguraMeio = tester
        .getSize(find.byKey(const ValueKey('barra-auxiliar-cafe')))
        .width;
    expect(larguraMeio, greaterThan(60));
    expect(larguraMeio, lessThan(330));
    expect(abinha, findsOneWidget);
    for (var i = 0; i < 22; i++) {
      await gesto.moveBy(const Offset(10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesto.up();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.getSize(find.byKey(const ValueKey('barra-auxiliar-cafe'))).width,
      greaterThan(330),
    );
    expect(find.text('funções'), findsOneWidget);
    // Arrastar a barra para fora fecha e as abinhas voltam.
    final fechar = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('barra-auxiliar-cafe'))),
    );
    for (var i = 0; i < 26; i++) {
      await fechar.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await fechar.up();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('barra-auxiliar-cafe')), findsNothing);
    expect(find.byKey(const ValueKey('abinha-esquerda')), findsOneWidget);
  });

  testWidgets('gravidade: cai no chão, função clica, pega no ar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var configAbriu = 0;
    final chave = GlobalKey<TopoArrastavelGravidadeState>();
    await tester.pumpWidget(_app(chave, aoConfig: () => configAbriu++));
    await tester.pump();
    chave.currentState!.definirGravidade(true);
    await _assentar(tester);
    // Descansou sobre o chão (chaoY=760), sem atravessar.
    for (final id in ['perfil', 'logo', 'configuracoes']) {
      final pos = chave.currentState!.posicaoDe(id);
      expect(pos.dy + 42, closeTo(760, 2), reason: id);
    }
    // Função continua clicável na gravidade.
    await tester.tap(find.byKey(const ValueKey('topo-configuracoes')));
    await tester.pump();
    expect(configAbriu, 1);
    // Jogar para cima e pegar no ar: arrastar segura o elemento.
    final centroLogo = tester.getCenter(
      find.byKey(const ValueKey('topo-logo')),
    );
    final jogar = await tester.startGesture(centroLogo);
    for (var i = 0; i < 8; i++) {
      await jogar.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await jogar.up();
    await tester.pump(const Duration(milliseconds: 120));
    final noAr = chave.currentState!.posicaoDe('logo');
    expect(noAr.dy + 42, lessThan(700), reason: 'logo voando');
    final pegar = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('topo-logo'))),
    );
    for (var i = 0; i < 6; i++) {
      await pegar.moveBy(const Offset(10, 5));
      await tester.pump(const Duration(milliseconds: 16));
    }
    final segurado = chave.currentState!.posicaoDe('logo');
    expect(
      (segurado.dx - noAr.dx).abs(),
      greaterThan(30),
      reason: 'pegou no ar e moveu com o dedo',
    );
    await pegar.up();
    await _assentar(tester);
    expect(chave.currentState!.posicaoDe('logo').dy + 42, closeTo(760, 2));
  });

  testWidgets('colisão empurra sem atravessar; travado não arrasta', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final chave = GlobalKey<TopoArrastavelGravidadeState>();
    await tester.pumpWidget(_app(chave));
    await tester.pump();
    final logoAntes = chave.currentState!.posicaoDe('logo');
    // Arrastar o perfil para cima do VLD: o VLD é empurrado,
    // os dois não ficam sobrepostos.
    final gesto = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('topo-perfil'))),
    );
    for (var i = 0; i < 10; i++) {
      await gesto.moveBy(const Offset(14, 0));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await gesto.up();
    await tester.pump();
    final perfil = chave.currentState!.posicaoDe('perfil');
    final logo = chave.currentState!.posicaoDe('logo');
    expect(
      logo.dx,
      greaterThan(logoAntes.dx + 10),
      reason: 'VLD empurrado pelo perfil',
    );
    final sobreposicaoX =
        (perfil.dx + 42) - logo.dx; // cápsulas: toque, sem atravessar
    expect(sobreposicaoX, lessThan(6));
    // Travar o perfil: arrastar não move; segurar destrava.
    await tester.longPress(find.byKey(const ValueKey('topo-perfil')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Travar neste lugar'));
    await tester.pump(const Duration(milliseconds: 400));
    final travadoEm = chave.currentState!.posicaoDe('perfil');
    await tester.drag(
      find.byKey(const ValueKey('topo-perfil')),
      const Offset(80, 80),
    );
    await tester.pump();
    expect(chave.currentState!.posicaoDe('perfil'), travadoEm);
  });

  testWidgets('barra auxiliar aberta vira chão da gravidade', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final chave = GlobalKey<TopoArrastavelGravidadeState>();
    await tester.pumpWidget(_app(chave));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('abinha-direita')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(topoBarraAuxiliarAberta.value, isNotNull);
    chave.currentState!.definirGravidade(true);
    await _assentar(tester);
    final chao = topoBarraAuxiliarAberta.value!;
    expect(chave.currentState!.posicaoDe('perfil').dy + 42, closeTo(chao, 2));
  });
}
