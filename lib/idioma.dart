/// Idioma do app (Cainã, 2026-12-27): Português ou Español,
/// escolhido nas Configurações e guardado no aparelho.
///
/// Nesta etapa acompanham o idioma: Configurações, a
/// navegação principal (rótulos) e a página Conteúdo inteira
/// (feed + página interna aprofundada). Bíblia, Liturgia,
/// Orações e Terço ainda estão em português — a estrutura
/// aqui é o ponto único por onde eles vão passar depois:
/// basta ler [idiomaAtual] e acrescentar os textos em
/// [TextosApp].
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum IdiomaApp { portugues, espanol }

const _chaveIdioma = 'vld_idioma_v1';

/// Idioma vigente. Quem mostra texto traduzido ouve este
/// notificador (ValueListenableBuilder) e reconstrói sozinho
/// quando a pessoa troca nas Configurações.
final idiomaAtual = ValueNotifier<IdiomaApp>(IdiomaApp.portugues);

bool get emEspanhol => idiomaAtual.value == IdiomaApp.espanol;

/// Lê a escolha guardada (chamado na abertura, junto da
/// store). Sem escolha guardada, o app nasce em português.
Future<void> carregarIdioma() async {
  final prefs = await SharedPreferences.getInstance();
  idiomaAtual.value = prefs.getString(_chaveIdioma) == 'es'
      ? IdiomaApp.espanol
      : IdiomaApp.portugues;
}

/// Troca o idioma, guarda no aparelho e avisa a interface.
Future<void> definirIdioma(IdiomaApp idioma) async {
  idiomaAtual.value = idioma;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    _chaveIdioma,
    idioma == IdiomaApp.espanol ? 'es' : 'pt',
  );
}

/// Textos da interface nos dois idiomas. Cada texto novo que
/// entrar na tradução nasce aqui, nos dois lados.
class TextosApp {
  const TextosApp(this.idioma);
  final IdiomaApp idioma;

  bool get _es => idioma == IdiomaApp.espanol;

  // Navegação principal.
  String get navLiturgia => _es ? 'Liturgia' : 'Liturgia';
  String get navConteudo => _es ? 'Contenido' : 'Conteúdo';
  String get navOracoes => _es ? 'Oraciones' : 'Orações';
  String get navBiblia => _es ? 'Biblia' : 'Bíblia';
  String get meuPerfil => _es ? 'Mi perfil' : 'Meu perfil';

  // Configurações.
  String get configuracoes => _es ? 'Configuración' : 'Configurações';
  String get idiomaTitulo => _es ? 'Idioma' : 'Idioma';
  String get somLigado => _es ? 'Sonido activado' : 'Som ligado';
  String get somDesligado => _es ? 'Sonido desactivado' : 'Som desligado';
  String get notificacoes => _es ? 'Notificaciones' : 'Notificações';
  String get criarSala => _es ? 'Crear sala' : 'Criar sala';
  String get entrarComQr => _es ? 'Entrar con QR' : 'Entrar com QR';
  String get tempoLiturgico => _es ? 'Tiempo litúrgico' : 'Tempo litúrgico';
  String get creditos => _es ? 'Créditos' : 'Créditos';

  // Conteúdo.
  String get tudo => _es ? 'Todo' : 'Tudo';
  String get filtrarConteudo => _es ? 'Filtrar contenido' : 'Filtrar Conteúdo';
  String get fecharFiltro =>
      _es ? 'Cerrar el filtro de contenido' : 'Fechar filtro do Conteúdo';
  String get verEstePost =>
      _es ? 'Ver esta publicación en Instagram' : 'Ver este post no Instagram';
  String get carrosselPublicado =>
      _es ? 'El carrusel publicado' : 'O carrossel publicado';
  String get legendaPublicacao =>
      _es ? 'Texto de la publicación' : 'Legenda da publicação';
  String get fontes => _es ? 'Fuentes' : 'Fontes';
  String get verEsteReel =>
      _es ? 'Ver este reel en Instagram' : 'Ver este reel no Instagram';
  String get aprofundar => _es ? 'Profundizar' : 'Aprofundar';
  String get verPublicacao => _es ? 'Ver la publicación' : 'Ver a publicação';
  String get verReelPublicacao => _es ? 'Ver el reel' : 'Ver o reel';
  String get fecharPublicacao =>
      _es ? 'Cerrar la publicación' : 'Fechar a publicação';
  String get roteiroDoReel => _es ? 'El guion del reel' : 'O roteiro do reel';
  String get assistirReel => _es ? 'Ver el reel' : 'Assistir ao reel';
  String get pausarReel => _es ? 'Pausar el reel' : 'Pausar o reel';
  String get ativarSomReel =>
      _es ? 'Activar el sonido del reel' : 'Ativar o som do reel';
  String get reelPublicado => _es ? 'Reel publicado' : 'Reel publicado';

  /// Indicador do carrossel no feed: "Card 3 de 5".
  String cardDe(int atual, int total) =>
      _es ? 'Tarjeta $atual de $total' : 'Card $atual de $total';
}

/// Atalho para o idioma vigente.
TextosApp get textos => TextosApp(idiomaAtual.value);
