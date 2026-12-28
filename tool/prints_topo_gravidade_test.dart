// Amostra topo arrastável + gravidade (Cainã, 2026-12-28).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/avatar.dart';
import 'package:dabar/marca.dart';
import 'package:dabar/theme.dart';
import 'package:dabar/topo_arrastavel_gravidade.dart';

final _chave = GlobalKey();
final _topo = GlobalKey<TopoArrastavelGravidadeState>();
const _pasta =
    '/home/hatch/workspace/dabar-publico-prints-reais/topo-gravidade-2026-12-28';

Future<void> _print(WidgetTester tester, String nome) async {
  await tester.runAsync(() async {
    final limite =
        _chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final imagem = await limite.toImage(pixelRatio: 2);
    final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
    Directory(_pasta).createSync(recursive: true);
    File('$_pasta/$nome.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Widget _caixa(Widget child) => Vidro(
  cor: ShemaColors.azulBarra,
  raio: BorderRadius.circular(999),
  padding: const EdgeInsets.all(5),
  elevacao: .8,
  desfoque: 10,
  child: child,
);

void main() {
  setUpAll(() async {
    final fonte = FontLoader('ShemaSerif')
      ..addFont(rootBundle.load('assets/fontes/NotoSerif-Bold.ttf'));
    await fonte.load();
  });

  testWidgets('amostra topo gravidade', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          fontFamily: 'ShemaSerif',
          textTheme: const TextTheme(
            bodyMedium: TextStyle(fontWeight: FontWeight.w700),
            labelLarge: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        builder: (context, child) => RepaintBoundary(key: _chave, child: child),
        home: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/capas/impasto-clara-1.webp',
                fit: BoxFit.cover,
              ),
              Positioned.fill(
                child: TopoArrastavelGravidade(
                  key: _topo,
                  chaoY: 844 - 80,
                  elementos: [
                    ElementoTopo(
                      id: 'perfil',
                      rotulo: 'Meu perfil',
                      tamanho: const Size(42, 42),
                      child: _caixa(
                        const AvatarJogador(
                          estilo: EstiloAvatar(),
                          tamanho: 32,
                        ),
                      ),
                    ),
                    ElementoTopo(
                      id: 'logo',
                      rotulo: 'Verbum Logos Dabar',
                      tamanho: const Size(88, 42),
                      child: _caixa(
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: MarcaLogoHorizontal(altura: 28),
                          ),
                        ),
                      ),
                    ),
                    ElementoTopo(
                      id: 'configuracoes',
                      rotulo: 'Configurações',
                      tamanho: const Size(42, 42),
                      child: _caixa(
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: CustomPaint(painter: _Engrenagem()),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 38,
                child: Vidro(
                  cor: ShemaColors.azulBarra,
                  raio: BorderRadius.circular(999),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  elevacao: 1.1,
                  desfoque: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final cor in [
                        ShemaColors.dourado,
                        Colors.white,
                        Colors.white,
                        Colors.white,
                      ])
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: cor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await _print(tester, '01-topo-normal');
    // Arrastar perfil para o meio da tela.
    await tester.drag(
      find.byKey(const ValueKey('topo-perfil')),
      const Offset(120, 220),
    );
    await tester.pump();
    expect(_topo.currentState!.posicaoDe('perfil').dy, greaterThan(150));
    await _print(tester, '02-perfil-arrastado');
    // Segurar abre configuração do elemento.
    await tester.longPress(find.byKey(const ValueKey('topo-logo')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Modo gravidade'), findsOneWidget);
    expect(find.text('Voltar à posição original'), findsOneWidget);
    await _print(tester, '03-configuracao-elemento');
    await tester.tap(find.text('Modo gravidade'));
    // Cair e quicar: quadros da queda.
    for (var i = 1; i <= 6; i++) {
      for (var q = 0; q < 14; q++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await _print(tester, '04-gravidade-queda-$i');
    }
    expect(_topo.currentState!.gravidadeAtiva, isTrue);
    // Jogar configurações para cima.
    await tester.fling(
      find.byKey(const ValueKey('topo-configuracoes')),
      const Offset(-160, -420),
      1400,
    );
    for (var i = 1; i <= 4; i++) {
      for (var q = 0; q < 13; q++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await _print(tester, '05-jogado-para-cima-$i');
    }
    // Esperar parar no chão (barra inferior).
    for (var i = 0; i < 900; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await _print(tester, '06-parados-no-chao');
    for (final id in ['perfil', 'logo', 'configuracoes']) {
      final pos = _topo.currentState!.posicaoDe(id);
      expect(pos.dy, greaterThan(600), reason: '$id deveria estar no chão');
    }
    // Sair do modo restaura topo.
    _topo.currentState!.definirGravidade(false);
    await tester.pump();
    expect(_topo.currentState!.posicaoDe('perfil').dy, lessThan(20));
    await _print(tester, '07-restaurado');
  });
}

class _Engrenagem extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()..color = ShemaColors.dourado;
    final centro = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(centro.dx, centro.dy);
      canvas.rotate(i * 3.14159 / 4);
      canvas.drawRect(const Rect.fromLTWH(-2.5, -15, 5, 8), tinta);
      canvas.restore();
    }
    canvas.drawCircle(centro, 10, tinta);
    canvas.drawCircle(centro, 4.5, Paint()..color = ShemaColors.azulBarra);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
