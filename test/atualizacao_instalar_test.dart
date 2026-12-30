import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dabar/update.dart';

/// Regressão do toque mudo em "Permitir e instalar" (2026-12-19):
/// permissão, instalador e erro precisam ser estados distintos, e
/// voltar da tela de permissão tenta instalar sozinho.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const canal = MethodChannel('br.com.dabarcatolico.dabar/partilha');

  test('resultado do instalador não mistura permissão com erro', () {
    expect(resultadoInstalarDe('instalador'), ResultadoInstalar.instalador);
    expect(resultadoInstalarDe('permissao'), ResultadoInstalar.permissao);
    expect(resultadoInstalarDe('erro'), ResultadoInstalar.erro);
    // Respostas antigas/inesperadas nunca viram "sem permissão".
    expect(resultadoInstalarDe(true), ResultadoInstalar.instalador);
    expect(resultadoInstalarDe(false), ResultadoInstalar.erro);
    expect(resultadoInstalarDe(null), ResultadoInstalar.erro);
  });

  test('teto do download aceita o APK offline da 1.10.0', () {
    // Regressão 2026-12-28: APK de 422.884.854 bytes contra teto
    // de 400 MiB travava a tela em "Baixando… 0 KB".
    expect(tetoBytesAtualizacao, greaterThan(422884854));
  });

  Future<void> abrirTela(
    WidgetTester tester,
    List<Object?> respostas,
    List<MethodCall> chamadas,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var indice = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, (chamada) async {
          chamadas.add(chamada);
          return respostas[indice++];
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(canal, null),
    );
    final pasta = Directory.systemTemp.createTempSync('shema-atualizacao');
    addTearDown(() => pasta.deleteSync(recursive: true));
    await tester.pumpWidget(
      MaterialApp(
        // Ripple sem shader ink sparkle (não carrega no teste).
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: TelaAtualizacao(
          agora: DateTime(2026, 12, 19),
          atualizacao: const AtualizacaoInfo(
            versao: '1.6.2+10',
            urlDownload: 'https://example.com/Shema.apk',
          ),
          pastaApk: pasta,
          baixadorApk: (url, destino, {aoProgresso}) async {
            aoProgresso?.call(10, 10);
            await destino.writeAsBytes([0x50, 0x4B, 0x03, 0x04]);
            return destino;
          },
        ),
      ),
    );
    await tester.pump();
    // Download falso mexe em arquivo de verdade: toque e espera
    // fora do relógio falso do teste.
    await tester.runAsync(() async {
      await tester.tap(find.text('Baixar atualização'));
      // Espera pelo efeito (instalador chamado), não por tempo
      // fixo: no CI o download falso pode passar de 300 ms.
      for (var i = 0; i < 200 && chamadas.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    await tester.pump();
  }

  testWidgets('sem permissão: voltar da tela do Android instala sozinho', (
    tester,
  ) async {
    final chamadas = <MethodCall>[];
    await abrirTela(tester, ['permissao', 'instalador'], chamadas);
    expect(find.text('Permita instalar pelo Dabar'), findsOneWidget);
    expect(find.text('Permitir e instalar'), findsOneWidget);
    expect(chamadas, hasLength(1));
    expect(chamadas.single.method, 'instalarApk');
    expect(
      (chamadas.single.arguments as Map)['caminho'],
      endsWith('Dabar-1.6.2+10.apk'),
    );

    // Concedeu a permissão e voltou: sem novo toque, abre o instalador.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(chamadas, hasLength(2));
    expect(find.text('Pronto para instalar'), findsOneWidget);
    expect(find.text('Instalar agora'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('erro ao instalar aparece e o toque tenta de novo', (
    tester,
  ) async {
    final chamadas = <MethodCall>[];
    await abrirTela(tester, ['erro', 'instalador'], chamadas);
    expect(find.text('Não deu para abrir o instalador'), findsOneWidget);
    expect(find.text('Tentar instalar de novo'), findsOneWidget);
    expect(find.text('Permitir e instalar'), findsNothing);

    await tester.tap(find.text('Tentar instalar de novo'));
    await tester.pump();
    await tester.pump();
    expect(chamadas, hasLength(2));
    expect(find.text('Pronto para instalar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
