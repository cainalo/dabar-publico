/// Estudo da Eucaristia (2026-12-29): trilha completa em
/// PT/ES, referências exatas, busca global e progresso salvo.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dabar/busca.dart';
import 'package:dabar/estudo_eucaristia.dart';
import 'package:dabar/idioma.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/store.dart';
import 'package:dabar/theme.dart';

void main() {
  group('conteúdo da trilha', () {
    test('12 etapas, ids únicos, PT e ES completos', () {
      expect(etapasEucaristia, hasLength(12));
      expect(etapasEucaristia.map((e) => e.id).toSet(), hasLength(12));
      for (final etapa in etapasEucaristia) {
        expect(etapa.tituloPt, isNotEmpty, reason: etapa.id);
        expect(etapa.tituloEs, isNotEmpty, reason: etapa.id);
        expect(etapa.aberturaPt.length, greaterThan(120), reason: etapa.id);
        expect(etapa.aberturaEs.length, greaterThan(120), reason: etapa.id);
        expect(etapa.secoes, hasLength(3), reason: etapa.id);
        for (final secao in etapa.secoes) {
          expect(secao.textoPt.length, greaterThan(300), reason: etapa.id);
          expect(secao.textoEs.length, greaterThan(300), reason: etapa.id);
        }
        expect(etapa.repararPt, hasLength(3), reason: etapa.id);
        expect(etapa.repararEs, hasLength(3), reason: etapa.id);
        expect(etapa.citacaoPt, isNotEmpty, reason: etapa.id);
        expect(etapa.citacaoEs, isNotEmpty, reason: etapa.id);
        expect(etapa.citacaoFonte, isNotEmpty, reason: etapa.id);
        expect(etapa.fontes.length, greaterThanOrEqualTo(3), reason: etapa.id);
      }
    });

    test('cobre origem, história, teologia, comungar e requisitos', () {
      final tudo = etapasEucaristia.map((e) => e.corpoBusca).join('\n');
      for (final termo in [
        'João 6',
        'Didaqué',
        'Justino',
        'Irineu',
        'Cipriano',
        'Agostinho',
        'Pascásio',
        'Ratramno',
        'transubstanciação',
        'Suma Teológica III',
        'Trento',
        'Mediator Dei',
        'Sacrosanctum Concilium',
        'Mysterium Fidei',
        'Ecclesia de Eucharistia',
        'Sacramentum Caritatis',
        'Redemptionis Sacramentum',
        'jejum',
        'cân. 916',
        'cân. 897',
        'viático',
      ]) {
        expect(tudo, contains(termo), reason: termo);
      }
    });

    test('busca global encontra etapas do estudo', () {
      final indice = IndiceBusca(
        listaPublicacoes: const [],
        listaOracoes: const [],
        listaSantos: const [],
        mapaSantosCompletos: const {},
      );
      final resposta = indice.buscar('transubstanciação');
      expect(resposta.grupo(GrupoBusca.estudo), isNotEmpty);
      expect(
        resposta.grupo(GrupoBusca.estudo).first.documento.etapaEstudo,
        isNotNull,
      );
      final espanhol = indice.buscar('comulgar bien');
      expect(espanhol.grupo(GrupoBusca.estudo), isNotEmpty);
    });
  });

  group('telas', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      idiomaAtual.value = IdiomaApp.portugues;
    });

    testWidgets('trilha abre etapa e marca progresso salvo', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = ShemaStore();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: Scaffold(body: EstudoScreen(store: store)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('A Eucaristia'), findsOneWidget);
      expect(find.text('0 de 12 etapas'), findsOneWidget);
      expect(find.text('Reconhecer Cristo no partir do pão'), findsOneWidget);

      await tester.tap(find.text('Começar a etapa 1'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Os nomes são um programa'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Os nomes são um programa'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Marcar como concluída'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Marcar como concluída'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Etapa concluída'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('vld_estudo_eucaristia_v1'), ['mapa']);
    });

    testWidgets('espanhol idêntico, só muda o idioma', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      idiomaAtual.value = IdiomaApp.espanol;
      final store = ShemaStore();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: Scaffold(body: EstudoScreen(store: store)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('La Eucaristía'), findsOneWidget);
      expect(
        find.text('Reconocer a Cristo al partir el pan'),
        findsOneWidget,
      );
      idiomaAtual.value = IdiomaApp.portugues;
    });
  });
}
