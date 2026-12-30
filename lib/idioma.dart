/// Idioma do app (Cainã, 2026-12-27): Português ou Español,
/// escolhido nas Configurações e guardado no aparelho.
///
/// Acompanham o idioma: Configurações, navegação, Conteúdo,
/// Bíblia (interface e nomes dos livros), Liturgia (interface,
/// títulos e rótulos), Orações e Terço (interface e textos em
/// espanhol), perfil/avatar, santo e atualização. O texto dos
/// versículos continua o da Bíblia portuguesa embutida até
/// entrar uma Bíblia espanhola de domínio público aprovada.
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
  String get navEstudo => _es ? 'Estudio' : 'Estudo';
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

  // Funções novas (2026-12-28).
  String get palavraDoDia => _es ? 'Palabra del día' : 'Palavra do dia';
  String get arteCompartilhar =>
      _es ? 'Arte para compartir' : 'Arte para compartilhar';
  String get minhaColecao => _es ? 'Mi colección' : 'Minha coleção';
  String get guardar => _es ? 'Guardar' : 'Guardar';
  String get guardado => _es ? 'Guardado' : 'Guardado';
  String get marcarLido => _es ? 'Marcar como leído' : 'Marcar como lido';
  String get jaLido => _es ? 'Ya leído' : 'Já lido';
  String get naoLidos => _es ? 'No leídos' : 'Não lidos';
  String get favoritos => _es ? 'Favoritos' : 'Favoritos';
  String get versiculos => _es ? 'Versículos' : 'Versículos';
  String get santos => _es ? 'Santos' : 'Santos';
  String get nadaGuardado =>
      _es ? 'Nada guardado todavía' : 'Nada guardado ainda';
  String get buscar => _es ? 'Buscar' : 'Buscar';
  String get buscarDica =>
      _es ? 'Tema, santo, libro o palabra' : 'Tema, santo, livro ou palavra';
  String get oracoesBusca => _es ? 'Oraciones' : 'Orações';
  String get seguir => _es ? 'Seguir' : 'Seguir';
  String get seguindo => _es ? 'Siguiendo' : 'Seguindo';
  String get santoDoDia => _es ? 'Santo del día' : 'Santo do dia';
  String get voceSegue => _es ? 'Sigues' : 'Você segue';
  String get santosQueSigo => _es ? 'Santos que sigo' : 'Santos que sigo';
  String get verPerfil => _es ? 'Ver perfil' : 'Ver perfil';
  String get deixarSeguir => _es ? 'Dejar de seguir' : 'Deixar de seguir';
  String get ouvir => _es ? 'Escuchar' : 'Ouvir';
  String get ouvirLeituras =>
      _es ? 'Escuchar las lecturas' : 'Ouvir as leituras';
  String get pausar => _es ? 'Pausar' : 'Pausar';
  String get continuar => _es ? 'Continuar' : 'Continuar';
  String get parar => _es ? 'Detener' : 'Parar';
  String get sugestoesErros =>
      _es ? 'Sugerencias y errores' : 'Sugestões e erros';
  String get enviar => _es ? 'Enviar' : 'Enviar';
  String get copiadoInstagram => _es
      ? 'Copiado. Pégalo en el Instagram del perfil.'
      : 'Copiado. Cole no Instagram do perfil.';

  // Bíblia.
  String get marcacoes => _es ? 'Marcaciones' : 'Marcações';
  String get historico => _es ? 'Historial' : 'Histórico';
  String get antigoTestamento =>
      _es ? 'Antiguo Testamento' : 'Antigo Testamento';
  String get novoTestamento => _es ? 'Nuevo Testamento' : 'Novo Testamento';
  String get passarNovoTestamento =>
      _es ? 'Pasar al Nuevo Testamento' : 'Passar para o Novo Testamento';
  String get voltarAntigoTestamento =>
      _es ? 'Volver al Antiguo Testamento' : 'Voltar para o Antigo Testamento';
  String get menuBiblia => _es ? 'Menú de la Biblia' : 'Menu da Bíblia';
  String get fecharMenuBiblia =>
      _es ? 'Cerrar el menú de la Biblia' : 'Fechar menu da Bíblia';
  String continuarLeitura(String titulo) =>
      _es ? 'Continuar · $titulo' : 'Continuar · $titulo';
  String get paginaAnterior => _es ? 'Página anterior' : 'Página anterior';
  String get paginaSeguinte => _es ? 'Página siguiente' : 'Página seguinte';
  String paginaDe(int pagina, int total) => '$pagina de $total';
  String capituloN(int capitulo) => 'Capítulo $capitulo';
  String get semTexto => _es ? 'Sin texto' : 'Sem texto';
  String get capituloAnterior =>
      _es ? 'Capítulo anterior' : 'Capítulo anterior';
  String get proximoCapitulo => _es ? 'Capítulo siguiente' : 'Próximo capítulo';
  String get capituloSeguinte =>
      _es ? 'Capítulo siguiente' : 'Capítulo seguinte';
  String get sublinhar => _es ? 'Subrayar' : 'Sublinhar';
  String get favoritar => _es ? 'Añadir a favoritos' : 'Favoritar';
  String get escreverNota => _es ? 'Escribir nota' : 'Escrever nota';
  String get editarNota => _es ? 'Editar nota' : 'Editar nota';
  String get copiarCitacao => _es ? 'Copiar la cita' : 'Copiar citação';
  String get citacaoCopiada => _es ? 'Cita copiada' : 'Citação copiada';
  String get arteVersiculo => _es ? 'Arte del versículo' : 'Arte do versículo';
  String get partilharCitacao =>
      _es ? 'Compartir la cita' : 'Partilhar citação';
  String get limparMarcacoes => _es ? 'Borrar las marcas' : 'Limpar marcações';
  String get fechar => _es ? 'Cerrar' : 'Fechar';
  String get semCor => _es ? 'Sin color' : 'Sem cor';
  String get comentarioVersiculo =>
      _es ? 'Comentario de este versículo' : 'Comentário deste versículo';
  String get aindaSemComentario => _es
      ? 'Aún sin comentario en este pasaje'
      : 'Ainda sem comentário nesta passagem';
  String get cancelarSelecao =>
      _es ? 'Cancelar la selección' : 'Cancelar seleção';
  String get artePartilhar =>
      _es ? 'Arte para compartir' : 'Arte para partilhar';
  String get comentarios => _es ? 'Comentarios' : 'Comentários';
  String get naoConseguiPartilha =>
      _es ? 'No pude abrir el compartir.' : 'Não consegui abrir a partilha.';
  String get arteSalvaGaleria =>
      _es ? 'Arte guardada en la galería.' : 'Arte salva na galeria.';
  String get naoConseguiSalvarArte =>
      _es ? 'No pude guardar el arte.' : 'Não consegui salvar a arte.';
  String get compartilharArte =>
      _es ? 'Compartir el arte' : 'Compartilhar arte';
  String get salvarGaleria =>
      _es ? 'Guardar en la galería' : 'Salvar na galeria';
  String get quadrado => _es ? 'Cuadrado' : 'Quadrado';
  String get notaApagada => _es ? 'Nota borrada' : 'Nota apagada';
  String get notaSalva => _es ? 'Nota guardada' : 'Nota salva';
  String notaDe(String referencia) => 'Nota · $referencia';
  String get escrevaNota => _es ? 'Escribe tu nota' : 'Escreva sua nota';
  String get apagarNota => _es ? 'Borrar la nota' : 'Apagar nota';
  String get salvarNota => _es ? 'Guardar la nota' : 'Salvar nota';
  String get buscarNaBiblia => _es ? 'Buscar en la Biblia' : 'Buscar na Bíblia';
  String get palavraOuReferencia =>
      _es ? 'Palabra o referencia' : 'Palavra ou referência';
  String get oQueProcura => _es ? '¿Qué buscas?' : 'O que você procura?';
  String get nadaEncontrado => _es ? 'Nada encontrado' : 'Nada encontrado';
  String get lerReferencia => _es ? 'Leer la referencia' : 'Ler a referência';
  String referenciaVersiculos(int total) => _es
      ? 'Referencia · $total ${total == 1 ? 'versículo' : 'versículos'}'
      : 'Referência · $total ${total == 1 ? 'versículo' : 'versículos'}';
  String resultadosBusca(int total, int mostrados) => _es
      ? '$total ${total == 1 ? 'resultado' : 'resultados'}'
            '${total > mostrados ? ' · primeros $mostrados' : ''}'
      : '$total ${total == 1 ? 'resultado' : 'resultados'}'
            '${total > mostrados ? ' · primeiros $mostrados' : ''}';
  String get todas => _es ? 'Todas' : 'Todas';
  String get notas => _es ? 'Notas' : 'Notas';
  String get marcadas => _es ? 'Marcadas' : 'Marcadas';
  String get semFavoritos => _es ? 'Sin favoritos' : 'Sem favoritos';
  String get semNotas => _es ? 'Sin notas' : 'Sem notas';
  String get semMarcacoes => _es ? 'Sin marcas' : 'Sem marcações';
  String get apagarMarcacao => _es ? 'Borrar la marca' : 'Apagar marcação';
  String get marcacaoApagada => _es ? 'Marca borrada' : 'Marcação apagada';
  String get limparHistoricoPergunta =>
      _es ? '¿Borrar el historial?' : 'Limpar o histórico?';
  String get limpar => _es ? 'Borrar' : 'Limpar';
  String get voltar => _es ? 'Volver' : 'Voltar';
  String get limparHistorico =>
      _es ? 'Borrar el historial' : 'Limpar histórico';
  String get semLeiturasAinda =>
      _es ? 'Aún sin lecturas' : 'Sem leituras ainda';
  String versiculoN(int numero) =>
      _es ? 'Versículo $numero' : 'Versículo $numero';
  String get tirarHistorico =>
      _es ? 'Quitar del historial' : 'Tirar do histórico';
  String get escolherLeitura => _es ? 'Elegir lectura' : 'Escolher leitura';
  String get outroTrecho => _es ? 'Otro pasaje' : 'Outro trecho';
  String confirmarReferencia(String referencia) =>
      _es ? 'Confirmar · $referencia' : 'Confirmar · $referencia';
  String get toqueVersiculos =>
      _es ? 'Toca los versículos' : 'Toque nos versículos';
  String get nota => _es ? 'Nota' : 'Nota';

  // Créditos.
  String get creditosBibliaTitulo => _es ? 'Biblia' : 'Bíblia';
  String get creditosBiblia => _es
      ? 'Biblia Portuguesa Mundial (eBible.org). Dominio público, '
            'borrador en revisión, sin aprobación eclesiástica verificada.'
      : 'Bíblia Portuguesa Mundial, eBible.org (porbrbsl). Domínio público. '
            'Rascunho ainda em revisão, sem aprovação eclesiástica '
            'verificada. Pode diferir da tradução oficial da CNBB.';
  String get creditosLiturgiaTitulo =>
      _es ? 'Liturgia Diaria' : 'Liturgia Diária';
  String get creditosLiturgia => _es
      ? 'Referencias del Leccionario romano en Brasil. Texto oficial: '
            'Liturgia Diaria de las Ediciones CNBB.'
      : 'Referências do Lecionário romano no Brasil. Texto oficial: '
            'Liturgia Diária das Edições CNBB.';
  String get creditosCantosTitulo =>
      _es ? 'Cantos del Camino' : 'Cantos do Caminho';
  String get creditosCantos => _es
      ? 'Nombres y etapas: Ressuscitou, portal del Camino Neocatecumenal '
            'en Brasil (cn.org.br). Letras, partituras y grabaciones no '
            'están en la app.'
      : 'Nomes e etapas: Ressuscitou, portal do Caminho Neocatecumenal '
            'no Brasil (cn.org.br). Letras, partituras e gravações não '
            'estão no app.';
  String get creditosImagensTitulo => _es ? 'Imágenes' : 'Imagens';
  String get creditosImagens => _es
      ? 'Ilustraciones originales de Dabar, inspiradas en el lenguaje de los '
            'iconos. Ninguna obra de Kiko Argüello es copiada.'
      : 'Ilustrações originais do Dabar, inspiradas na linguagem dos '
            'ícones. Nenhuma obra do Kiko Argüello é copiada.';
  String get creditosComentariosTitulo => _es ? 'Comentarios' : 'Comentários';
  String get creditosComentarios => _es
      ? 'Comentarios de los versículos: redacción de Dabar, en la tradición de la '
            'Iglesia. Citas de los cantos: el pasaje del que nació cada canto.'
      : 'Comentários dos versículos: redação do Dabar, na tradição da '
            'Igreja. Citações dos cantos: a passagem de onde cada canto '
            'nasceu.';
  String get creditosSonsTitulo => _es ? 'Sonidos' : 'Sons';
  String get creditosSons => _es
      ? 'Música y efectos originales sintetizados para Dabar.'
      : 'Trilha e efeitos originais sintetizados para o Dabar.';

  // Liturgia.
  String corLiturgica(String cor) =>
      _es ? 'Color ${nomeCorLiturgica(cor)}' : 'Cor $cor';
  String anoSemana(String cicloDominical, String cicloSemanal) => _es
      ? 'Año $cicloDominical · semana $cicloSemanal'
      : 'Ano $cicloDominical · semana $cicloSemanal';
  String santoDoDiaNome(String nome) =>
      _es ? 'Santo del día · $nome' : 'Santo do dia · $nome';
  String get evangelho => _es ? 'Evangelio' : 'Evangelho';
  String get paixao => _es ? 'Pasión' : 'Paixão';
  String get textoPassagemAusente => _es
      ? 'El texto de este pasaje aún no entró en la Biblia de la app.'
      : 'Texto desta passagem ainda não entrou na Bíblia do app.';
  String get aclamacao => _es ? 'Aclamación' : 'Aclamação';
  String get entrada => _es ? 'Entrada' : 'Entrada';
  String get comunhao => _es ? 'Comunión' : 'Comunhão';
  String get antifonaO => _es ? 'Antífona de la O' : 'Antífona do Ó';
  String get reflexao => _es ? 'Reflexión' : 'Reflexão';
  String get propositoHoje => _es ? 'Propósito de hoy' : 'Propósito de hoje';

  // Orações e terço.
  String get oracoesAnteriores =>
      _es ? 'Oraciones anteriores' : 'Orações anteriores';
  String get maisOracoes => _es ? 'Más oraciones' : 'Mais orações';
  String get tercoGuiado => _es ? 'Rosario guiado' : 'Terço guiado';
  String get comecar => _es ? 'Empezar' : 'Começar';
  String get minhasIntencoes => _es ? 'Mis intenciones' : 'Minhas intenções';
  String minhasIntencoesAtivas(int ativas) =>
      _es ? 'Mis intenciones · $ativas' : 'Minhas intenções · $ativas';
  String get novaIntencao => _es ? 'Nueva intención' : 'Nova intenção';
  String get nenhumaIntencao =>
      _es ? 'Ninguna intención aquí' : 'Nenhuma intenção aqui';
  String get jaFoi => _es ? 'Ya rezada' : 'Já foi';
  String get suaIntencao => _es ? 'Tu intención' : 'Sua intenção';
  String get desmarcar => _es ? 'Desmarcar' : 'Desmarcar';
  String get personalizar => _es ? 'Personalizar' : 'Personalizar';
  String get excluirIntencao =>
      _es ? 'Eliminar la intención' : 'Excluir intenção';
  String get imagem => _es ? 'Imagen' : 'Imagem';
  String imagemNome(String nome) => _es ? 'Imagen $nome' : 'Imagem $nome';
  String get escrevaIntencao =>
      _es ? 'Escribe tu intención' : 'Escreva sua intenção';
  String get escrevaAIntencao =>
      _es ? 'Escribe la intención' : 'Escreva a intenção';
  String get categoria => _es ? 'Categoría' : 'Categoria';
  String get cor => _es ? 'Color' : 'Cor';
  String corN(int n) => _es ? 'Color $n' : 'Cor $n';
  String get novaIntencaoTitulo => _es ? 'Nueva intención' : 'Nova intenção';
  String get personalizarIntencao =>
      _es ? 'Personalizar la intención' : 'Personalizar intenção';
  String get guardarIntencao =>
      _es ? 'Guardar la intención' : 'Guardar intenção';
  String get somDesligadoAviso =>
      _es ? 'El sonido está desactivado.' : 'O som está desligado.';
  String get oracaoSemVoz => _es
      ? 'Esta oración aún no tiene voz grabada.'
      : 'Esta oração ainda não tem voz gravada.';
  String get naoConseguiTocarVoz => _es
      ? 'No pude reproducir la voz grabada.'
      : 'Não consegui tocar a voz gravada.';

  /// Limite declarado da leitura corrida: sem gravação na voz
  /// do perfil (Serena/Forte), não se usa a voz do aparelho.
  String semGravacaoNaVoz(String nome) => _es
      ? 'Aún sin grabación en la voz $nome para este texto. '
            'No uso la voz del dispositivo.'
      : 'Ainda sem gravação na voz $nome para este texto. '
            'Não uso a voz do aparelho.';
  String ouvirEm(String idioma) =>
      _es ? 'Escuchar en $idioma' : 'Ouvir em $idioma';
  String get ouvirAveMaria => _es ? 'Escuchar el Ave María' : 'Ouvir Ave Maria';
  String get ouvirLeitura => _es ? 'Escuchar la lectura' : 'Ouvir a leitura';
  String get vozes => _es ? 'Voces' : 'Vozes';
  String get comecarTerco => _es ? 'Empezar el rosario' : 'Começar o terço';
  String get continuarTerco =>
      _es ? 'Continuar el rosario' : 'Continuar o terço';
  String get fruto => _es ? 'Fruto' : 'Fruto';
  String lerPassagem(String referencia) =>
      _es ? 'Leer el pasaje · $referencia' : 'Ler a passagem · $referencia';
  String get contaAnterior => _es ? 'Cuenta anterior' : 'Conta anterior';
  String get voltarOracoes =>
      _es ? 'Volver a las oraciones' : 'Voltar às orações';
  String get ouvirSempre => _es ? 'Escuchar siempre' : 'Ouvir sempre';
  String get proximaConta => _es ? 'Siguiente cuenta' : 'Próxima conta';
  String get rezarDeNovo => _es ? 'Rezar de nuevo' : 'Rezar de novo';
  String get amem => _es ? 'Amén' : 'Amém';
  String misterioN(int n) => _es ? '$n.º misterio' : '$nº mistério';
  String aveMariaDezena(int conta, int dezena) => _es
      ? 'Ave María $conta de la $dezena.ª decena'
      : 'Ave Maria $conta da $dezenaª dezena';
  String aveMariaInicial(int n) =>
      _es ? 'Ave María inicial $n' : 'Ave Maria inicial $n';
  String get paiNossoInicial =>
      _es ? 'Padre nuestro inicial' : 'Pai Nosso inicial';
  String get sinalDaCruz => _es ? 'Señal de la cruz' : 'Sinal da cruz';

  // Perfil e avatar.
  String get meuAvatar => _es ? 'Mi avatar' : 'Meu avatar';
  String get vozesLeitura => _es ? 'Voces de lectura' : 'Vozes de leitura';
  String get semNomeAinda => _es ? 'Aún sin nombre' : 'Sem nome ainda';
  String pontosN(int pontos) => _es ? '$pontos puntos' : '$pontos pontos';
  String diasSeguidosN(int dias) =>
      _es ? '$dias día(s) seguidos' : '$dias dia(s) seguidos';
  String get avatar => _es ? 'Avatar' : 'Avatar';
  String get acessorio => _es ? 'Accesorio' : 'Acessório';
  String get moldura => _es ? 'Marco' : 'Moldura';
  String get formato => _es ? 'Formato' : 'Formato';
  String get fundo => _es ? 'Fondo' : 'Fundo';
  String get resplendor => _es ? 'Resplandor' : 'Resplendor';
  String get desfazer => _es ? 'Deshacer' : 'Desfazer';
  String get aleatorizar => _es ? 'Aleatorizar' : 'Aleatorizar';
  String get seuNomeApelido =>
      _es ? 'Tu nombre o apodo' : 'Seu nome ou apelido';
  String get salvarAvatar => _es ? 'Guardar el avatar' : 'Salvar avatar';

  // Tempo litúrgico e santo.
  String get solenidade => _es ? 'Solemnidad' : 'Solenidade';
  String get festa => _es ? 'Fiesta' : 'Festa';
  String get comemoracao => _es ? 'Memoria' : 'Comemoração';
  String get historiaSanto => _es ? 'Historia del santo' : 'História do santo';
  String get partilharIntencao =>
      _es ? 'Compartir la intención' : 'Partilhar intenção';
  String get partilharFoto => _es ? 'Compartir la foto' : 'Partilhar foto';
  String get liturgiaDoDia => _es ? 'Liturgia del día' : 'Liturgia do dia';
  String get silencio => _es ? 'Silencio' : 'Silêncio';
  String get preparando => _es ? 'Preparando…' : 'Preparando…';
  String get entrar => _es ? 'Entrar' : 'Entrar';

  // Perfil do santo.
  String get historia => _es ? 'Historia' : 'História';
  String get oracao => _es ? 'Oración' : 'Oração';
  String get frase => _es ? 'Frase' : 'Frase';
  String get padroeiro => _es ? 'Patrono' : 'Padroeiro';
  String get paraGuardar => _es ? 'Para guardar' : 'Para guardar';
  String get momento => _es ? 'Momento' : 'Momento';
  String get publicacoes => _es ? 'Publicaciones' : 'Publicações';
  String hojeIgrejaCelebra(String nome) =>
      _es ? 'Hoy la Iglesia celebra a $nome.' : 'Hoje a Igreja celebra $nome.';
  String reconheceSePor(String atributos) =>
      _es ? 'Se le reconoce por: $atributos.' : 'Reconhece-se por: $atributos.';
  String padroeiroDe(String padroeiro) =>
      _es ? 'Patrono: $padroeiro' : 'Padroeiro: $padroeiro';

  // Atualização.
  String get dabarAtualizado => _es ? 'Dabar actualizado' : 'Dabar atualizado';
  String versaoInstalada(String versao) =>
      _es ? 'Versión $versao instalada.' : 'Versão $versao instalada.';
  String get dabarEstaAtualizado =>
      _es ? 'Dabar está actualizado.' : 'O Dabar está atualizado.';
  String versaoN(String versao) => _es ? 'Versión $versao' : 'Versão $versao';
  String get baixaAtualizacaoContinuar => _es
      ? 'Descarga la actualización para seguir en Dabar.'
      : 'Baixa a atualização para continuar no Dabar.';
  String get temDabarNovo => _es ? '¡Hay un Dabar nuevo!' : 'Tem Dabar novo!';
  String get baixando => _es ? 'Descargando…' : 'Baixando…';
  String get instalarAgora => _es ? 'Instalar ahora' : 'Instalar agora';
  String get permitirEInstalar =>
      _es ? 'Permitir e instalar' : 'Permitir e instalar';
  String get tentarInstalarDeNovo =>
      _es ? 'Intentar instalar de nuevo' : 'Tentar instalar de novo';
  String get tentarDeNovo => _es ? 'Intentarlo de nuevo' : 'Tentar de novo';
  String get baixarAtualizacao =>
      _es ? 'Descargar la actualización' : 'Baixar atualização';
  String baixandoTamanho(String tamanho) =>
      _es ? 'Descargando… $tamanho' : 'Baixando… $tamanho';
  String baixandoProgresso(int porcento, String recebido, String total) => _es
      ? 'Descargando… $porcento% · $recebido de $total'
      : 'Baixando… $porcento% · $recebido de $total';
  String get prontoParaInstalar =>
      _es ? 'Listo para instalar' : 'Pronto para instalar';
  String get permitaInstalarPeloDabar =>
      _es ? 'Permite instalar desde Dabar' : 'Permita instalar pelo Dabar';
  String get naoDeuAbrirInstalador => _es
      ? 'No se pudo abrir el instalador'
      : 'Não deu para abrir o instalador';
  String get naoDeuBaixar =>
      _es ? 'No se pudo descargar' : 'Não deu para baixar';
  String get oQueMudou => _es ? 'Qué cambió' : 'O que mudou';
  String get proximo => _es ? 'Siguiente' : 'Próximo';
  String get pular => _es ? 'Saltar' : 'Pular';

  // Sala e mural.
  String get encontroTurma => _es ? 'Encuentro del grupo' : 'Encontro da turma';
  String get anfitriao => _es ? 'Anfitrión' : 'Anfitrião';
  String get naoConseguiAbrirSala => _es
      ? 'No pude abrir la sala en la red. Revisa el Wi-Fi e inténtalo de nuevo.'
      : 'Não consegui abrir a sala na rede. Confira o Wi-Fi e tente de novo.';
  String get comoQuerEncontrar =>
      _es ? '¿Cómo quieres encontrarte?' : 'Como você quer se encontrar?';
  String get nomeEncontro => _es ? 'Nombre del encuentro' : 'Nome do encontro';
  String get abrindo => _es ? 'Abriendo…' : 'Abrindo…';
  String get comTurmaQr => _es ? 'Con el grupo por QR' : 'Com a turma pelo QR';
  String get sozinhoBots => _es ? 'Solo, con bots' : 'Sozinho, com bots';
  String get irmao => _es ? 'Hermano' : 'Irmão';
  String get naoConseguiEntrar => _es
      ? 'No pude entrar. Revisa si están en el mismo Wi-Fi y lee el QR de nuevo.'
      : 'Não consegui entrar. Confira se estão no mesmo Wi-Fi e leia o QR de novo.';
  String get aponteQrAnfitriao => _es
      ? 'Apunta al QR de entrada del anfitrión.'
      : 'Aponte para o QR de entrada do anfitrião.';
  String get digitarCodigoManual =>
      _es ? 'Escribir el código manualmente' : 'Digitar código manualmente';
  String get enderecoSala => _es
      ? 'Dirección de la sala (ej.: 192.168.0.10:8741)'
      : 'Endereço da sala (ex.: 192.168.0.10:8741)';
  String get codigoSala => _es ? 'Código de la sala' : 'Código da sala';
  String get entrando => _es ? 'Entrando…' : 'Entrando…';
  String get entrarNaSala => _es ? 'Entrar en la sala' : 'Entrar na sala';
  String get lerQrCamera =>
      _es ? 'Leer QR con la cámara' : 'Ler QR com a câmera';
  String get encerrarSalaTodos =>
      _es ? '¿Cerrar la sala para todos?' : 'Encerrar a sala para todos?';
  String get sairDaSala => _es ? '¿Salir de la sala?' : 'Sair da sala?';
  String get salaFechaEncontroTermina => _es
      ? 'La sala se cierra y el encuentro termina.'
      : 'A sala fecha e o encontro termina.';
  String get podeVoltarQr => _es
      ? 'Puedes volver por el QR, sin perder tu lugar.'
      : 'Você pode voltar pelo QR, sem perder seu lugar.';
  String get qrDaSala => _es ? 'QR de la sala' : 'QR da sala';
  String get conexaoCaiu => _es
      ? 'La conexión cayó. Tu lugar y votos están guardados.'
      : 'Conexão caiu. Seu lugar e votos estão guardados.';
  String get reconectar => _es ? 'Reconectar' : 'Reconectar';
  String get anfitriaoMinusculo => _es ? 'anfitrión' : 'anfitrião';
  String get reconectarMinusculo => _es ? 'reconectar…' : 'reconectar…';
  String get quemJaChegou => _es ? 'Quién ya llegó' : 'Quem já chegou';
  String get mostrarQrTurma => _es
      ? 'Mostrar QR para que el grupo entre'
      : 'Mostrar QR para a turma entrar';
  String get personagem => _es ? 'Personaje' : 'Personagem';
  String get estouPronto => _es ? 'Estoy listo' : 'Estou pronto';
  String get estouProntoCheck => _es ? 'Estoy listo ✓' : 'Estou pronto ✓';
  String get votarRoteiro =>
      _es ? 'Votar el guion del encuentro' : 'Votar no roteiro do encontro';
  String get enviadoTravado => _es
      ? 'Enviado y bloqueado.\nEsperando al grupo…'
      : 'Enviado e travado.\nEsperando a turma…';
  String get esperandoTurmaQr => _es
      ? 'Esperando a que el grupo entre por el QR…'
      : 'Esperando a turma entrar pelo QR…';
  String get sairRecolhimento =>
      _es ? 'Salir del recogimiento' : 'Sair do recolhimento';
  String get modoRecolhimento =>
      _es ? 'Modo recogimiento' : 'Modo recolhimento';
  String get recolhimento => _es ? 'Recogimiento' : 'Recolhimento';
  String get verLiturgia => _es ? 'Ver la liturgia' : 'Ver a liturgia';
  String entrarEm(String area) => _es ? 'Entrar en $area' : 'Entrar em $area';
  String get voltarAmbiente =>
      _es ? 'Volver al ambiente' : 'Voltar ao ambiente';
  String get placarEncontro =>
      _es ? 'Marcador del encuentro' : 'Placar do encontro';
  String proximoFila(String area) =>
      _es ? 'Siguiente de la fila: $area' : 'Próximo da fila: $area';
  String comecarArea(String area) => _es ? 'Empezar $area' : 'Começar $area';
  String get votarDeNovo => _es ? 'Votar de nuevo' : 'Votar de novo';
  String get encerrarEncontro =>
      _es ? 'Cerrar el encuentro' : 'Encerrar encontro';
  String get esperandoAnfitriao => _es
      ? 'Esperando a que el anfitrión empiece lo siguiente…'
      : 'Esperando o anfitrião começar o próximo…';
  String versaoTurmaN(int n) =>
      _es ? 'Versión del grupo $n' : 'Versão da turma $n';
  String fotoN(int n) => _es ? 'Foto $n' : 'Foto $n';
  String get podioEncontro => _es ? 'Podio del encuentro' : 'Pódio do encontro';
  String posicaoN(int n) => _es ? '$n.º' : '$nº';
  String get voltarHome => _es ? 'Volver al inicio' : 'Voltar para a home';
  String get queTurmaQuerFazer =>
      _es ? '¿Qué quiere hacer el grupo?' : 'O que a turma quer fazer?';
  String escolhaAte3(int votaram, int total) => _es
      ? 'Elige hasta 3 · $votaram de $total'
      : 'Escolha até 3 · $votaram de $total';
  String get fecharVotacaoFila => _es
      ? 'Cerrar la votación y montar la fila'
      : 'Fechar votação e montar a fila';
  String get instalarDabar => _es ? 'Instalar Dabar' : 'Instalar o Dabar';
  String get entrarNaSalaQr => _es ? 'Entrar en la sala' : 'Entrar na sala';
  String codigoSalaValor(String codigo) =>
      _es ? 'Código de la sala: $codigo' : 'Código da sala: $codigo';
  String get comoQuerJogar =>
      _es ? '¿Cómo quieres jugar?' : 'Como você quer jogar?';
  String get jogarSozinhoBots =>
      _es ? 'Jugar solo, con bots' : 'Jogar sozinho, com bots';
  String get voce => _es ? 'Tú' : 'Você';
  String get criarSalaTurma =>
      _es ? 'Crear sala con el grupo' : 'Criar sala com a turma';
  String get nenhumaCompeticao =>
      _es ? 'Ninguna competición ahora' : 'Nenhuma competição agora';
  String jaEnviaram(int enviaram, int total) => _es
      ? '$enviaram de $total ya enviaron'
      : '$enviaram de $total já enviaram';
  String get enviarMeuCanto => _es ? 'Enviar mi canto' : 'Enviar meu canto';
  String get abrirVotacao => _es ? 'Abrir la votación' : 'Abrir a votação';
  String get fecharVotacaoRevelar =>
      _es ? 'Cerrar la votación y revelar' : 'Fechar votação e revelar';
  String get toqueEscolha =>
      _es ? 'Toca tu elección.' : 'Toque na sua escolha.';
  String get votoRegistrado => _es
      ? 'Voto registrado. Esperando a que el anfitrión revele…'
      : 'Voto registrado. Esperando o anfitrião revelar…';
  String get resultado => _es ? 'Resultado' : 'Resultado';
  String votosN(int n) => _es ? '$n voto(s)' : '$n voto(s)';
  String get entendiVoltar => _es ? 'Entendido, volver' : 'Entendi, voltar';
  String numeroN(int n) => _es ? 'N.º $n' : 'Nº $n';
  String ouvirNumeroN(int n) => _es ? 'Escuchar n.º $n' : 'Ouvir Nº $n';
  String get tirarFotoTema =>
      _es ? 'Tomar la foto del tema' : 'Tirar a foto do tema';
  String get escolherGaleria =>
      _es ? 'Elegir de la galería' : 'Escolher da galeria';
  String get seApareceAlguem => _es
      ? 'Si aparece alguien, la persona lo permitió.'
      : 'Se aparece alguém, a pessoa permitiu.';
  String get trocar => _es ? 'Cambiar' : 'Trocar';
  String get enviarFoto => _es ? 'Enviar foto' : 'Enviar foto';
  String get mural => _es ? 'Mural' : 'Mural';
  String get muralDaSala => _es ? 'Mural de la sala' : 'Mural da sala';
  String get nadaPorAqui =>
      _es ? 'Nada por aquí todavía' : 'Nada por aqui ainda';
  String get partilharFotoVideo =>
      _es ? 'Compartir foto o video' : 'Partilhar foto ou vídeo';
  String get apagar => _es ? 'Borrar' : 'Apagar';
  String get apagarPartilha =>
      _es ? '¿Borrar esta publicación?' : 'Apagar esta partilha?';
  String get saiMuralAlbum => _es
      ? 'Sale del mural y de tu álbum.'
      : 'Ela sai do mural e do seu álbum.';
  String get guardarMeuAlbum =>
      _es ? 'Guardar en mi álbum' : 'Guardar no meu álbum';
  String get guardadoAlbum =>
      _es ? 'Guardado en tu álbum.' : 'Guardado no seu álbum.';
  String get convivencia => _es ? 'Convivencia' : 'Convivência';
  String get confirmePermissao => _es
      ? 'Confirma el permiso de quien aparece en la foto o video.'
      : 'Confirme a permissão de quem aparece na foto ou vídeo.';
  String get partilhar => _es ? 'Compartir' : 'Partilhar';
  String get tirarFoto => _es ? 'Tomar foto' : 'Tirar foto';
  String get filmar => _es ? 'Filmar' : 'Filmar';
  String get fotoGaleria => _es ? 'Foto de la galería' : 'Foto da galeria';
  String get videoGaleria => _es ? 'Video de la galería' : 'Vídeo da galeria';
  String get legendaCurta => _es ? 'Texto corto' : 'Legenda curta';
  String get aparecemPessoas =>
      _es ? '¿Aparecen personas?' : 'Aparecem pessoas?';
  String get quemAparecePermitiu => _es
      ? 'Quien aparece permitió compartir. Menor solo con el responsable presente.'
      : 'Quem aparece permitiu partilhar. Menor só com o responsável presente.';
  String get enviando => _es ? 'Enviando…' : 'Enviando…';
  String get meuAlbum => _es ? 'Mi álbum' : 'Meu álbum';
  String get albumVazio => _es ? 'Álbum vacío' : 'Álbum vazio';
  String get salvar => _es ? 'Guardar' : 'Salvar';

  /// Indicador do carrossel no feed: "Card 3 de 5".
  String cardDe(int atual, int total) =>
      _es ? 'Tarjeta $atual de $total' : 'Card $atual de $total';
}

/// Atalho para o idioma vigente.
TextosApp get textos => TextosApp(idiomaAtual.value);

/// Nomes dos 73 livros em espanhol (forma católica tradicional),
/// pela chave do nome em português como vem na Bíblia embutida.
const nomesLivrosEspanhol = <String, String>{
  'Gênesis': 'Génesis',
  'Êxodo': 'Éxodo',
  'Levítico': 'Levítico',
  'Números': 'Números',
  'Deuteronômio': 'Deuteronomio',
  'Josué': 'Josué',
  'Juízes': 'Jueces',
  'Rute': 'Rut',
  '1 Samuel': '1 Samuel',
  '2 Samuel': '2 Samuel',
  '1 Reis': '1 Reyes',
  '2 Reis': '2 Reyes',
  '1 Crônicas': '1 Crónicas',
  '2 Crônicas': '2 Crónicas',
  'Esdras': 'Esdras',
  'Neemias': 'Nehemías',
  'Tobias': 'Tobías',
  'Judite': 'Judit',
  'Ester': 'Ester',
  '1 Macabeus': '1 Macabeos',
  '2 Macabeus': '2 Macabeos',
  'Jó': 'Job',
  'Salmos': 'Salmos',
  'Provérbios': 'Proverbios',
  'Eclesiastes': 'Eclesiastés',
  'Cântico dos Cânticos': 'Cantar de los Cantares',
  'Sabedoria': 'Sabiduría',
  'Eclesiástico': 'Eclesiástico',
  'Isaías': 'Isaías',
  'Jeremias': 'Jeremías',
  'Lamentações': 'Lamentaciones',
  'Baruc': 'Baruc',
  'Ezequiel': 'Ezequiel',
  'Daniel': 'Daniel',
  'Oseias': 'Oseas',
  'Joel': 'Joel',
  'Amós': 'Amós',
  'Abdias': 'Abdías',
  'Jonas': 'Jonás',
  'Miqueias': 'Miqueas',
  'Naum': 'Nahún',
  'Habacuc': 'Habacuc',
  'Sofonias': 'Sofonías',
  'Ageu': 'Ageo',
  'Zacarias': 'Zacarías',
  'Malaquias': 'Malaquías',
  'Mateus': 'Mateo',
  'Marcos': 'Marcos',
  'Lucas': 'Lucas',
  'João': 'Juan',
  'Atos dos Apóstolos': 'Hechos de los Apóstoles',
  'Romanos': 'Romanos',
  '1 Coríntios': '1 Corintios',
  '2 Coríntios': '2 Corintios',
  'Gálatas': 'Gálatas',
  'Efésios': 'Efesios',
  'Filipenses': 'Filipenses',
  'Colossenses': 'Colosenses',
  '1 Tessalonicenses': '1 Tesalonicenses',
  '2 Tessalonicenses': '2 Tesalonicenses',
  '1 Timóteo': '1 Timoteo',
  '2 Timóteo': '2 Timoteo',
  'Tito': 'Tito',
  'Filêmon': 'Filemón',
  'Hebreus': 'Hebreos',
  'Tiago': 'Santiago',
  '1 Pedro': '1 Pedro',
  '2 Pedro': '2 Pedro',
  '1 João': '1 Juan',
  '2 João': '2 Juan',
  '3 João': '3 Juan',
  'Judas': 'Judas',
  'Apocalipse': 'Apocalipsis',
};

/// Nome do livro no idioma vigente.
String nomeLivroIdioma(String nomePortugues) => emEspanhol
    ? (nomesLivrosEspanhol[nomePortugues] ?? nomePortugues)
    : nomePortugues;

/// Categorias da página da Bíblia.
String nomeCategoriaBiblia(String categoria) {
  if (!emEspanhol) return categoria;
  return switch (categoria) {
    'Pentateuco' => 'Pentateuco',
    'Livros históricos' => 'Libros históricos',
    'Sapienciais' => 'Sapienciales',
    'Profetas' => 'Profetas',
    'Evangelhos e Atos' => 'Evangelios y Hechos',
    'Cartas' => 'Cartas',
    'Apocalipse' => 'Apocalipsis',
    _ => categoria,
  };
}

/// Abreviaturas dos livros nas referências (Lc 1,38) em espanhol.
const _abreviaturasEspanhol = <String, String>{
  'Gn': 'Gén',
  'Ex': 'Éx',
  'Lv': 'Lev',
  'Nm': 'Núm',
  'Dt': 'Dt',
  'Js': 'Jos',
  'Jz': 'Jue',
  'Rt': 'Rut',
  '1Sm': '1 Sam',
  '2Sm': '2 Sam',
  '1Rs': '1 Re',
  '2Rs': '2 Re',
  '1Cr': '1 Crón',
  '2Cr': '2 Crón',
  'Esd': 'Esd',
  'Ne': 'Neh',
  'Tb': 'Tob',
  'Jt': 'Jdt',
  'Est': 'Est',
  '1Mc': '1 Mac',
  '2Mc': '2 Mac',
  'Jó': 'Job',
  'Sl': 'Sal',
  'Pr': 'Prov',
  'Ecl': 'Ecl',
  'Ct': 'Cant',
  'Sb': 'Sab',
  'Eclo': 'Eclo',
  'Is': 'Is',
  'Jr': 'Jer',
  'Lm': 'Lam',
  'Br': 'Bar',
  'Ez': 'Ez',
  'Dn': 'Dan',
  'Os': 'Os',
  'Jl': 'Jl',
  'Am': 'Am',
  'Ab': 'Abd',
  'Jn': 'Jon',
  'Mq': 'Miq',
  'Na': 'Nah',
  'Hab': 'Hab',
  'Sf': 'Sof',
  'Ag': 'Age',
  'Zc': 'Zac',
  'Ml': 'Mal',
  'Mt': 'Mt',
  'Mc': 'Mc',
  'Lc': 'Lc',
  'Jo': 'Jn',
  'At': 'Hch',
  'Rm': 'Rom',
  '1Cor': '1 Cor',
  '2Cor': '2 Cor',
  'Gl': 'Gál',
  'Ef': 'Ef',
  'Fl': 'Flp',
  'Cl': 'Col',
  '1Ts': '1 Tes',
  '2Ts': '2 Tes',
  '1Tm': '1 Tim',
  '2Tm': '2 Tim',
  'Tt': 'Tit',
  'Fm': 'Flm',
  'Hb': 'Heb',
  'Tg': 'Sant',
  '1Pd': '1 Pe',
  '2Pd': '2 Pe',
  '1Jo': '1 Jn',
  '2Jo': '2 Jn',
  '3Jo': '3 Jn',
  'Jd': 'Jds',
  'Ap': 'Ap',
};

/// Referência bíblica no idioma vigente: troca a abreviatura ou
/// o nome do livro no começo (\"Sl 22,1\" → \"Sal 22,1\",
/// \"Lucas 1,5\" → \"Lucas 1,5\", \"João 3,16\" → \"Juan 3,16\").
String referenciaIdioma(String referencia) {
  if (!emEspanhol || referencia.isEmpty) return referencia;
  for (final e in nomesLivrosEspanhol.entries) {
    if (referencia == e.key || referencia.startsWith('${e.key} ')) {
      return e.value + referencia.substring(e.key.length);
    }
  }
  final m = RegExp(r'^([1-3]?[A-ZÀ-Ú][a-zà-ú]{0,3})(\s.*)$')
      .firstMatch(referencia);
  if (m != null) {
    final es = _abreviaturasEspanhol[m.group(1)];
    if (es != null) return '$es${m.group(2)}';
  }
  return referencia;
}

/// Rótulos das leituras da Liturgia Diária.
String rotuloLeituraIdioma(String rotulo) {
  if (!emEspanhol) return rotulo;
  return switch (rotulo) {
    'Primeira leitura' => 'Primera lectura',
    'Segunda leitura' => 'Segunda lectura',
    'Terceira leitura' => 'Tercera lectura',
    'Quarta leitura' => 'Cuarta lectura',
    'Quinta leitura' => 'Quinta lectura',
    'Sexta leitura' => 'Sexta lectura',
    'Sétima leitura' => 'Séptima lectura',
    'Primeira leitura (missa do dia)' => 'Primera lectura (misa del día)',
    'Segunda leitura (missa do dia)' => 'Segunda lectura (misa del día)',
    'Evangelho (missa do dia)' => 'Evangelio (misa del día)',
    'Salmo responsorial' => 'Salmo responsorial',
    'Evangelho' => 'Evangelio',
    'Paixão do Senhor' => 'Pasión del Señor',
    'Cântico' => 'Cántico',
    'Epístola' => 'Epístola',
    _ => rotulo,
  };
}

/// Tempo litúrgico no idioma vigente.
String nomeTempoIdioma(String tempo) {
  if (!emEspanhol) return tempo;
  return switch (tempo) {
    'Advento' => 'Adviento',
    'Tempo do Natal' => 'Tiempo de Navidad',
    'Quaresma' => 'Cuaresma',
    'Tríduo Pascal' => 'Triduo Pascual',
    'Tempo Pascal' => 'Tiempo Pascual',
    'Tempo Comum' => 'Tiempo Ordinario',
    _ => tempo,
  };
}

/// Cor litúrgica no idioma vigente.
String nomeCorLiturgica(String cor) {
  if (!emEspanhol) return cor;
  return switch (cor) {
    'Verde' => 'Verde',
    'Roxo' => 'Morado',
    'Branco' => 'Blanco',
    'Vermelho' => 'Rojo',
    'Rosa' => 'Rosa',
    'Preto' => 'Negro',
    'Dourado' => 'Dorado',
    _ => cor,
  };
}

/// Título do dia litúrgico gerado em português, traduzido por
/// padrões conhecidos (domingos, oitavas, festas fixas). Título
/// que é nome de santo fica como está até entrar o mapa de
/// nomes de santos em espanhol.
String tituloLiturgiaIdioma(String titulo) {
  if (!emEspanhol || titulo.isEmpty) return titulo;
  const fixos = <String, String>{
    'Natal do Senhor': 'Navidad del Señor',
    'Sagrada Família de Jesus, Maria e José':
        'Sagrada Familia de Jesús, María y José',
    'Epifania do Senhor': 'Epifanía del Señor',
    'Batismo do Senhor': 'Bautismo del Señor',
    'Quinta-feira Santa — Missa da Ceia do Senhor':
        'Jueves Santo — Misa de la Cena del Señor',
    'Sexta-feira Santa — Paixão do Senhor': 'Viernes Santo — Pasión del Señor',
    'Sábado Santo — Vigília Pascal': 'Sábado Santo — Vigilia Pascual',
    'Domingo da Páscoa da Ressurreição': 'Domingo de Pascua de la Resurrección',
    'Domingo de Pentecostes': 'Domingo de Pentecostés',
    'Ascensão do Senhor': 'Ascensión del Señor',
    'Quarta-feira de Cinzas': 'Miércoles de Ceniza',
    'Domingo de Ramos': 'Domingo de Ramos',
    'Santíssima Trindade': 'Santísima Trinidad',
    'Corpus Christi': 'Corpus Christi',
    'Sagrado Coração de Jesus': 'Sagrado Corazón de Jesús',
    'Imaculado Coração de Maria': 'Inmaculado Corazón de María',
    'Cristo Rei': 'Cristo Rey',
    'Todos os Santos': 'Todos los Santos',
    'Fiéis Defuntos': 'Fieles Difuntos',
    'Imaculada Conceição': 'Inmaculada Concepción',
    'Nossa Senhora Aparecida': 'Nuestra Señora Aparecida',
    'Anunciação do Senhor': 'Anunciación del Señor',
    'Assunção de Nossa Senhora': 'Asunción de Nuestra Señora',
    'Natividade de Nossa Senhora': 'Natividad de Nuestra Señora',
    'Apresentação do Senhor': 'Presentación del Señor',
    'Transfiguração do Senhor': 'Transfiguración del Señor',
    'Exaltação da Santa Cruz': 'Exaltación de la Santa Cruz',
    'Dedicação da Basílica de São João de Latrão':
        'Dedicación de la Basílica de San Juan de Letrán',
  };
  final fixo = fixos[titulo];
  if (fixo != null) return fixo;
  var t = titulo;
  t = t.replaceAllMapped(
    RegExp(r'^(\d+)º Domingo do Advento$'),
    (m) => '${m.group(1)}.º Domingo de Adviento',
  );
  t = t.replaceAllMapped(
    RegExp(r'^(\d+)º Domingo da Quaresma$'),
    (m) => '${m.group(1)}.º Domingo de Cuaresma',
  );
  t = t.replaceAllMapped(
    RegExp(r'^(\d+)º Domingo da Páscoa$'),
    (m) => '${m.group(1)}.º Domingo de Pascua',
  );
  t = t.replaceAllMapped(
    RegExp(r'^(\d+)º Domingo do Tempo Comum$'),
    (m) => '${m.group(1)}.º Domingo del Tiempo Ordinario',
  );
  t = t.replaceAllMapped(
    RegExp(r'^(\d+)º Domingo do Natal$'),
    (m) => '${m.group(1)}.º Domingo de Navidad',
  );
  t = t.replaceAllMapped(
    RegExp(r'^(\d+)º dia da Oitava do Natal$'),
    (m) => '${m.group(1)}.º día de la Octava de Navidad',
  );
  t = t.replaceAllMapped(
    RegExp(r'^(\d+)º dia da Oitava da Páscoa$'),
    (m) => '${m.group(1)}.º día de la Octava de Pascua',
  );
  t = t.replaceAll('Semana Santa', 'Semana Santa');
  t = t.replaceAll('Segunda-feira', 'Lunes');
  t = t.replaceAll('Terça-feira', 'Martes');
  t = t.replaceAll('Quarta-feira', 'Miércoles');
  t = t.replaceAll('Quinta-feira', 'Jueves');
  t = t.replaceAll('Sexta-feira', 'Viernes');
  t = t.replaceAll('Sábado', 'Sábado');
  t = t.replaceAll('Domingo', 'Domingo');
  t = t.replaceAll('da Quaresma', 'de Cuaresma');
  t = t.replaceAll('do Advento', 'de Adviento');
  t = t.replaceAll('da Páscoa', 'de Pascua');
  t = t.replaceAll('do Tempo Comum', 'del Tiempo Ordinario');
  t = t.replaceAll('do Natal', 'de Navidad');
  return t;
}

/// Reflexão e propósito do dia: textos-modelo por tempo
/// litúrgico, traduzidos inteiros.
String reflexaoPropositoIdioma(String texto) {
  if (!emEspanhol) return texto;
  const mapa = <String, String>{
    'O Advento treina o olhar: nem tudo que demora está perdido. '
            'A Palavra de hoje convida a vigiar sem ansiedade, preparando '
            'a casa interior para Aquele que vem.':
        'El Adviento entrena la mirada: no todo lo que tarda está perdido. '
        'La Palabra de hoy invita a velar sin ansiedad, preparando '
        'la casa interior para Aquel que viene.',
    'Separe dez minutos sem tela para escutar a leitura do dia e '
            'arrume um canto da casa como sinal de espera.':
        'Reserva diez minutos sin pantalla para escuchar la lectura del día y '
        'arregla un rincón de la casa como señal de espera.',
    'O Natal não é só memória bonita: é Deus perto, no meio da vida '
            'comum. A liturgia de hoje pede olhos simples para reconhecer '
            'essa presença.':
        'La Navidad no es solo un recuerdo bonito: es Dios cerca, en medio de la vida '
        'común. La liturgia de hoy pide ojos sencillos para reconocer '
        'esa presencia.',
    'Agradeça a uma pessoa que foi sinal de Deus para você e, se '
            'puder, partilhe uma foto ou intenção no mural.':
        'Agradece a una persona que fue señal de Dios para ti y, si '
        'puedes, comparte una foto o intención en el mural.',
    'A Quaresma é caminho de volta. A Palavra de hoje não acusa para '
            'humilhar; ela chama para recomeçar com verdade e misericórdia.':
        'La Cuaresma es camino de vuelta. La Palabra de hoy no acusa para '
        'humillar; llama a recomenzar con verdad y misericordia.',
    'Escolha uma renúncia pequena e concreta hoje e transforme o que '
            'sobrar em ajuda para alguém.':
        'Elige hoy una renuncia pequeña y concreta y convierte lo que '
        'sobre en ayuda para alguien.',
    'Nestes dias a Igreja acompanha Jesus de perto: mesa, cruz e '
            'silêncio. Não é tempo de pressa, é tempo de permanecer.':
        'En estos días la Iglesia acompaña a Jesús de cerca: mesa, cruz y '
        'silencio. No es tiempo de prisa, es tiempo de permanecer.',
    'Guarde um tempo de silêncio e participe da celebração sem '
            'fotografar nem competir: só estar.':
        'Guarda un tiempo de silencio y participa en la celebración sin '
        'fotografiar ni competir: solo estar.',
    'A Páscoa muda o centro: a vida venceu. A liturgia de hoje '
            'convida a viver como quem já viu a manhã depois da noite.':
        'La Pascua cambia el centro: la vida venció. La liturgia de hoy '
        'invita a vivir como quien ya vio la mañana después de la noche.',
    'Conte a alguém uma boa notícia de verdade e celebre um sinal '
            'pequeno de vida nova.':
        'Cuenta a alguien una buena noticia de verdad y celebra una señal '
        'pequeña de vida nueva.',
    'No Tempo Comum, Deus fala no ritmo dos dias: trabalho, família, '
            'comunidade e escolhas pequenas. A Palavra de hoje é lâmpada '
            'para o passo de agora.':
        'En el Tiempo Ordinario, Dios habla en el ritmo de los días: trabajo, familia, '
        'comunidad y elecciones pequeñas. La Palabra de hoy es lámpara '
        'para el paso de ahora.',
    'Releia o Evangelho do dia aqui mesmo e guarde uma frase '
            'para repetir durante o dia.':
        'Vuelve a leer el Evangelio del día aquí mismo y guarda una frase '
        'para repetir durante el día.',
  };
  final direto = mapa[texto];
  if (direto != null) return direto;
  // Antífona do Ó: modelo com nome variável.
  final m = RegExp(
    r'^A Igreja chama Cristo por um nome antigo e novo: (.+)\. '
    r'A espera deixa de ser ideia e vira rosto: Deus vem ao encontro '
    r'da nossa história, inclusive onde ela parecia cortada\.$',
  ).firstMatch(texto);
  if (m != null) {
    return 'La Iglesia llama a Cristo por un nombre antiguo y nuevo: '
        '${m.group(1)}. La espera deja de ser idea y se vuelve rostro: '
        'Dios viene al encuentro de nuestra historia, incluso donde '
        'parecía cortada.';
  }
  if (texto.startsWith('Hoje, nomeie diante de Deus')) {
    return 'Hoy, nombra ante Dios una espera concreta y da un paso '
        'pequeño de confianza: un mensaje, un perdón o una oración breve.';
  }
  return texto;
}

/// Categorias das intenções do terço.
String nomeCategoriaIntencao(String nome) {
  if (!emEspanhol) return nome;
  return switch (nome) {
    'Família' => 'Familia',
    'Saúde' => 'Salud',
    'Fé e conversão' => 'Fe y conversión',
    'Trabalho e estudos' => 'Trabajo y estudios',
    'Comunidade' => 'Comunidad',
    'Gratidão' => 'Gratitud',
    'Almas' => 'Almas',
    'Paz e proteção' => 'Paz y protección',
    _ => nome,
  };
}

/// Nomes das opções do avatar (personagem, acessório, moldura,
/// formato, fundo, resplendor), pela chave do nome em português.
String nomeOpcaoAvatar(String nome) {
  if (!emEspanhol) return nome;
  const mapa = <String, String>{
    'Peregrina': 'Peregrina',
    'Profeta': 'Profeta',
    'Salmista': 'Salmista',
    'Guardião': 'Guardián',
    'Anjo': 'Ángel',
    'Irmã': 'Hermana',
    'Irmão': 'Hermano',
    'Pastor': 'Pastor',
    'Criança': 'Niño',
    'Cantora': 'Cantora',
    'Monge': 'Monje',
    'Pescador': 'Pescador',
    'Viúva': 'Viuda',
    'Jovem': 'Joven',
    'Missionária': 'Misionera',
    'Semeadora': 'Sembradora',
    'Vigia': 'Vigía',
    'Carpinteiro': 'Carpintero',
    'Tecelã': 'Tejedora',
    'Oleiro': 'Alfarero',
    'Faroleira': 'Farera',
    'Ferreiro': 'Herrero',
    'Hortelã': 'Hortelana',
    'Padeiro': 'Panadero',
    'Apicultora': 'Apicultora',
    'Nenhum': 'Ninguno',
    'Terço': 'Rosario',
    'Vela': 'Vela',
    'Livro': 'Libro',
    'Violão': 'Guitarra',
    'Feliz': 'Feliz',
    'Alegre': 'Alegre',
    'Sereno': 'Sereno',
    'Cantando': 'Cantando',
    'Surpreso': 'Sorprendido',
    'Confiante': 'Confiado',
    'Nova Eva': 'Nueva Eva',
    'Nenhuma': 'Ninguna',
    'Anel de ouro': 'Anillo de oro',
    'Arco': 'Arco',
    'Contas': 'Cuentas',
    'Raios': 'Rayos',
    'Folhas': 'Hojas',
    'Estrelas': 'Estrellas',
    'Chamas': 'Llamas',
    'Cruzes': 'Cruces',
    'Uvas': 'Uvas',
    'Trigo': 'Trigo',
    'Peixes': 'Peces',
    'Lírios': 'Lirios',
    'Palmas': 'Palmas',
    'Âncoras': 'Anclas',
    'Rosas': 'Rosas',
    'Sinos': 'Campanas',
    'Colmeias': 'Colmenas',
    'Cálices': 'Cálices',
    'Círculo': 'Círculo',
    'Quadrado': 'Cuadrado',
    'Escudo': 'Escudo',
    'Gota': 'Gota',
    'Ogiva': 'Ojiva',
    'Losango': 'Rombo',
    'Oval': 'Óvalo',
    'Hexágono': 'Hexágono',
    'Mandorla': 'Mandorla',
    'Sino': 'Campana',
    'Porta': 'Puerta',
    'Coração': 'Corazón',
    'Aurora': 'Aurora',
    'Noite': 'Noche',
    'Caverna': 'Cueva',
    'Vinha': 'Viña',
    'Mar': 'Mar',
    'Chama': 'Llama',
    'Deserto': 'Desierto',
    'Jardim': 'Jardín',
    'Natal': 'Navidad',
    'Oliveira': 'Olivo',
    'Forja': 'Forja',
    'Manhã': 'Mañana',
    'Dourado': 'Dorado',
    'Azul': 'Azul',
    'Celeste': 'Celeste',
    'Turquesa': 'Turquesa',
    'Verde': 'Verde',
    'Vinho': 'Vino',
    'Terracota': 'Terracota',
    'Rosa': 'Rosa',
    'Roxo': 'Morado',
    'Marrom': 'Marrón',
    'Pedra': 'Piedra',
    'Marfim': 'Marfil',
    'Esmeralda': 'Esmeralda',
    'Ametista': 'Amatista',
    'Cobre': 'Cobre',
    'Sálvia': 'Salvia',
  };
  return mapa[nome] ?? nome;
}

/// Data por extenso no idioma vigente (\"segunda-feira, 28 de
/// dezembro de 2026\" / \"lunes, 28 de diciembre de 2026\").
String dataIdioma(DateTime data) {
  if (!emEspanhol) {
    const dias = [
      'segunda-feira',
      'terça-feira',
      'quarta-feira',
      'quinta-feira',
      'sexta-feira',
      'sábado',
      'domingo',
    ];
    const meses = [
      'janeiro',
      'fevereiro',
      'março',
      'abril',
      'maio',
      'junho',
      'julho',
      'agosto',
      'setembro',
      'outubro',
      'novembro',
      'dezembro',
    ];
    return '${dias[data.weekday - 1]}, ${data.day} de '
        '${meses[data.month - 1]} de ${data.year}';
  }
  const dias = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];
  const meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  return '${dias[data.weekday - 1]}, ${data.day} de '
      '${meses[data.month - 1]} de ${data.year}';
}

/// Antífonas e aclamações-modelo da Liturgia, traduzidas
/// inteiras. Texto fora do mapa (aclamação própria do dia)
/// fica como está até ser traduzido na fonte.
String textoLiturgiaIdioma(String texto) {
  if (!emEspanhol) return texto;
  const mapa = <String, String>{
    'Aquele que vem chegará sem demora.':
        'El que ha de venir llegará sin tardanza.',
    'Vinde, Senhor Jesus.': 'Ven, Señor Jesús.',
    'Um menino nasceu para nós.': 'Un niño nos ha nacido.',
    'Voltai para mim de todo o coração.': 'Volved a mí de todo corazón.',
    'Ressuscitei e estou convosco.': 'Resucité y estoy con vosotros.',
    'O Senhor é a luz e a salvação do seu povo.':
        'El Señor es la luz y la salvación de su pueblo.',
    'o Sol nascente guia nossos passos no caminho da paz.':
        'el Sol naciente guía nuestros pasos por el camino de la paz.',
    'O Senhor virá e não tardará.': 'El Señor vendrá y no tardará.',
    'Vimos a sua glória, cheio de graça e verdade.':
        'Hemos visto su gloria, lleno de gracia y de verdad.',
    'Quem me segue não andará nas trevas.':
        'Quien me sigue no andará en tinieblas.',
    'Cristo, nossa Páscoa, foi imolado. Aleluia.':
        'Cristo, nuestra Pascua, ha sido inmolado. Aleluya.',
    'Provai e vede como o Senhor é bom.': 'Gustad y ved qué bueno es el Señor.',
    'Aleluia, aleluia, aleluia.': 'Aleluya, aleluya, aleluya.',
    'Sem Aleluia na Quaresma: aclamamos a Palavra com o coração contrito.': 'Sin Aleluya en Cuaresma: aclamamos la Palabra con el corazón contrito.',
    'Ó Sabedoria': 'Oh Sabiduría',
    'Ó Adonai, Senhor e guia de Israel': 'Oh Adonai, Señor y guía de Israel',
    'Ó Raiz de Jessé, sinal das nações':
        'Oh Raíz de Jesé, señal de las naciones',
    'Ó Chave de Davi': 'Oh Llave de David',
    'Ó Sol nascente': 'Oh Sol naciente',
    'Ó Rei das nações': 'Oh Rey de las naciones',
    'Ó Emanuel, Deus conosco': 'Oh Emanuel, Dios con nosotros',
    'Um dia santo amanheceu para nós':
        'Un día santo ha amanecido para nosotros',
    'Este é o dia que o Senhor fez para nós':
        'Este es el día que hizo el Señor para nosotros',
  };
  return mapa[texto] ?? texto;
}

/// Título descritivo da leitura: \"Livro dos Juízes\" vira
/// \"Libro de los Jueces\"; título próprio do dia fica como está
/// até ser traduzido na fonte.
String tituloLeituraIdioma(String titulo) {
  if (!emEspanhol) return titulo;
  final m = RegExp(r'^Livro d(?:o|a|os|as) (.+)$').firstMatch(titulo);
  if (m != null) {
    final livro = nomeLivroIdioma(m.group(1)!);
    return 'Libro de $livro';
  }
  return titulo;
}

/// Corpo da antífona sem o prefixo \"Entrada:\"/\"Comunhão:\",
/// traduzido; a referência \"(cf. Hb 10,37)\" acompanha.
String antifonaCorpoIdioma(String antifona) {
  final m = RegExp(r'^(?:Entrada|Comunhão)( \(cf\. ([^)]+)\))?: (.*)$')
      .firstMatch(antifona);
  if (m == null) return textoLiturgiaIdioma(antifona);
  final corpo = textoLiturgiaIdioma(m.group(3)!);
  if (m.group(2) == null) return corpo;
  return '(cf. ${referenciaIdioma(m.group(2)!)}) $corpo';
}

/// Título curto e frase do tempo litúrgico e frase do santo:
/// conjuntos finitos de textos-modelo, traduzidos inteiros.
String textoTempoIdioma(String texto) {
  if (!emEspanhol) return texto;
  const mapa = <String, String>{
    'Mãe de Deus': 'Madre de Dios',
    'O ano começa no colo de Maria.': 'El año comienza en el regazo de María.',
    'A estrela parou': 'La estrella se detuvo',
    'Quem procura de verdade, encontra.': 'Quien busca de verdad, encuentra.',
    'Águas abertas': 'Aguas abiertas',
    'O céu se abre sobre o Filho amado.':
        'El cielo se abre sobre el Hijo amado.',
    'Pó e sopro': 'Polvo y soplo',
    'Somos pó, mas pó amado por Deus.':
        'Somos polvo, pero polvo amado por Dios.',
    'Hosana': 'Hosanna',
    'Ramos nas mãos, cruz no horizonte.':
        'Ramos en las manos, cruz en el horizonte.',
    'Pão partido': 'Pan partido',
    'Amar é lavar os pés uns dos outros.':
        'Amar es lavarse los pies unos a otros.',
    'A cruz': 'La cruz',
    'Hoje o céu guarda silêncio.': 'Hoy el cielo guarda silencio.',
    'Espera': 'Espera',
    'A pedra ainda está no lugar.': 'La piedra aún está en su lugar.',
    'Luz na noite': 'Luz en la noche',
    'Uma chama acende todas as outras.': 'Una llama enciende todas las demás.',
    'Ele vive': 'Él vive',
    'O túmulo ficou vazio.': 'El sepulcro quedó vacío.',
    'Céu aberto': 'Cielo abierto',
    'Ele sobe e nos leva com Ele.': 'Él sube y nos lleva con Él.',
    'Fogo e vento': 'Fuego y viento',
    'O Espírito desce e a Igreja nasce.':
        'El Espíritu desciende y nace la Iglesia.',
    'Deus é comunhão': 'Dios es comunión',
    'O amor não vive sozinho.': 'El amor no vive solo.',
    'Pão do caminho': 'Pan del camino',
    'Ele se faz comida para a viagem.': 'Él se hace comida para el viaje.',
    'Coração aberto': 'Corazón abierto',
    'Um coração que não se fecha para ninguém.':
        'Un corazón que no se cierra a nadie.',
    'Voz no deserto': 'Voz en el desierto',
    'Ele apontou para o Cordeiro e saiu de cena.':
        'Él señaló al Cordero y salió de escena.',
    'Colunas da Igreja': 'Columnas de la Iglesia',
    'Dois homens frágeis, uma fé firme.': 'Dos hombres frágiles, una fe firme.',
    'Maria sobe ao céu': 'María sube al cielo',
    'A Mãe chega em casa, de corpo e alma.':
        'La Madre llega a casa, en cuerpo y alma.',
    'Mãe Aparecida': 'Madre Aparecida',
    'Das águas do rio, uma Mãe para o Brasil.':
        'De las aguas del río, una Madre para Brasil.',
    'Multidão de luz': 'Multitud de luz',
    'O céu está cheio de gente como a gente.':
        'El cielo está lleno de gente como nosotros.',
    'Saudade e esperança': 'Nostalgia y esperanza',
    'Quem amamos não se perdeu: foi na frente.':
        'Quien amamos no se perdió: fue delante.',
    'Rei do Universo': 'Rey del Universo',
    'O trono dele é a cruz, a coroa é de espinhos.':
        'Su trono es la cruz, la corona es de espinas.',
    'Cheia de graça': 'Llena de gracia',
    'Deus preparou a casa antes de morar nela.':
        'Dios preparó la casa antes de habitar en ella.',
    'O justo silencioso': 'El justo silencioso',
    'Ele cuidou de Deus sem dizer palavra.':
        'Él cuidó de Dios sin decir palabra.',
    'Faça-se': 'Hágase',
    'Um sim mudou a história.': 'Un sí cambió la historia.',
    'Vigia': 'Vela',
    'A noite é longa, mas já tem luz no caminho.':
        'La noche es larga, pero ya hay luz en el camino.',
    'Prepara o caminho': 'Prepara el camino',
    'Endireita por dentro o que está torto por fora.':
        'Endereza por dentro lo que está torcido por fuera.',
    'Alegra-te': 'Alégrate',
    'A espera já tem gosto de festa.': 'La espera ya tiene sabor a fiesta.',
    'Ele está perto': 'Él está cerca',
    'A casa se arruma porque o hóspede vem.':
        'La casa se arregla porque viene el huésped.',
    'Oito dias de festa': 'Ocho días de fiesta',
    'Cada dia, o Natal de novo.': 'Cada día, la Navidad de nuevo.',
    'Deserto': 'Desierto',
    'No silêncio, a gente se escuta.': 'En el silencio, uno se escucha.',
    'Monte': 'Monte',
    'Sobe para ver mais longe.': 'Sube para ver más lejos.',
    'Água viva': 'Agua viva',
    'Quem tem sede, venha beber.': 'Quien tenga sed, venga a beber.',
    'Alegra-te no caminho': 'Alégrate en el camino',
    'A Páscoa já se enxerga daqui.': 'La Pascua ya se divisa desde aquí.',
    'Vida nova': 'Vida nueva',
    'O grão que morre dá muito fruto.': 'El grano que muere da mucho fruto.',
    'Com Ele': 'Con Él',
    'Fica perto, sem pressa de entender.':
        'Quédate cerca, sin prisa por entender.',
    'Oito dias de aleluia': 'Ocho días de aleluya',
    'A alegria não cabe num dia só.': 'La alegría no cabe en un solo día.',
    'Paz a vós': 'Paz a vosotros',
    'As feridas viraram sinal de amor.':
        'Las heridas se volvieron señal de amor.',
    'Caminho de Emaús': 'Camino de Emaús',
    'Ele caminha com quem vai triste.': 'Él camina con quien va triste.',
    'Bom Pastor': 'Buen Pastor',
    'Ele conhece cada um pelo nome.': 'Él conoce a cada uno por su nombre.',
    'Videira': 'Vid',
    'Ligado a Ele, o ramo dá fruto.': 'Unido a Él, el sarmiento da fruto.',
    'Amigos': 'Amigos',
    'Já não vos chamo servos, mas amigos.':
        'Ya no os llamo siervos, sino amigos.',
    'Vem, Espírito': 'Ven, Espíritu',
    'Coração aberto, à espera do fogo.':
        'Corazón abierto, a la espera del fuego.',
    'Segue-me': 'Sígueme',
    'O chamado acontece no meio do trabalho.':
        'La llamada sucede en medio del trabajo.',
    'Palavra semeada': 'Palabra sembrada',
    'A semente cresce sem a gente ver.': 'La semilla crece sin que la veamos.',
    'Reino escondido': 'Reino escondido',
    'O Reino começa pequeno, como fermento.':
        'El Reino comienza pequeño, como la levadura.',
    'Pão para todos': 'Pan para todos',
    'Quem partilha, nunca fica sem.':
        'Quien comparte, nunca se queda sin nada.',
    'Vigia e espera': 'Vela y espera',
    'O fim do ano pede coração acordado.':
        'El fin del año pide un corazón despierto.',
    'Deu a vida sem perder a fé.': 'Dio la vida sin perder la fe.',
    'Não trocou Cristo por nada deste mundo.':
        'No cambió a Cristo por nada de este mundo.',
    'Guardou tudo no coração.': 'Guardó todo en su corazón.',
    'Cuidou em silêncio, com mãos de pai.':
        'Cuidó en silencio, con manos de padre.',
    'Pobre de coisas, rico de Deus.': 'Pobre de cosas, rico de Dios.',
    'Floresceu no escondimento.': 'Floreció en lo escondido.',
    'A verdade, dita com amor, liberta.': 'La verdad, dicha con amor, libera.',
    'Deixou tudo para seguir o Tudo.': 'Dejó todo para seguir al Todo.',
    'Uma vida que aponta para o céu.': 'Una vida que apunta al cielo.',
    'Hoje o céu celebra um dos seus.':
        'Hoy el cielo celebra a uno de los suyos.',
  };
  return mapa[texto] ?? texto;
}

/// Título do perfil pela escada de pontos.
String tituloPerfilIdioma(String titulo) {
  if (!emEspanhol) return titulo;
  return switch (titulo) {
    'Chegando agora' => 'Recién llegado',
    'Amigo da casa' => 'Amigo de la casa',
    'Cantor de chuveiro' => 'Cantor de ducha',
    'Salmista em formação' => 'Salmista en formación',
    'Guardião do álbum' => 'Guardián del álbum',
    'Voz da comunidade' => 'Voz de la comunidad',
    'Peregrino fiel' => 'Peregrino fiel',
    'Filho da manhã de Páscoa' => 'Hijo de la mañana de Pascua',
    _ => titulo,
  };
}

/// Títulos dos destaques/posts do perfil do santo.
String tituloDestaqueIdioma(String titulo) {
  if (!emEspanhol) return titulo;
  return switch (titulo) {
    'História' => 'Historia',
    'Oração' => 'Oración',
    'Frase' => 'Frase',
    'Padroeiro' => 'Patrono',
    'Para guardar' => 'Para guardar',
    'Momento' => 'Momento',
    'Conversão' => 'Conversión',
    'Pobres' => 'Pobres',
    'Paz' => 'Paz',
    'Criaturas' => 'Criaturas',
    'Chagas' => 'Llagas',
    'Pregação' => 'Predicación',
    'Missões' => 'Misiones',
    'Sonho' => 'Sueño',
    'Eucaristia' => 'Eucaristía',
    'Bom dia' => 'Buenos días',
    'Aula' => 'Clase',
    'Rua' => 'Calle',
    'Noite' => 'Noche',
    _ => titulo,
  };
}

/// Nome da área do roteiro da sala.
String nomeAreaIdioma(String id) {
  if (!emEspanhol) {
    return switch (id) {
      'festival' => 'Festival de cantos',
      'desafio' => 'Desafio de foto',
      'preparacao' => 'Preparação',
      'mural' => 'Mural da sala',
      'cantos' => 'Cantos',
      'liturgia' => 'Liturgia',
      _ => id,
    };
  }
  return switch (id) {
    'festival' => 'Festival de cantos',
    'desafio' => 'Desafío de foto',
    'preparacao' => 'Preparación',
    'mural' => 'Mural de la sala',
    'cantos' => 'Cantos',
    'liturgia' => 'Liturgia',
    _ => id,
  };
}

/// Categoria do mural.
String categoriaMuralIdioma(String categoria) {
  if (!emEspanhol) return categoria;
  return switch (categoria) {
    'Tudo' => 'Todo',
    'Celebração' => 'Celebración',
    'Preparação' => 'Preparación',
    'Convivência' => 'Convivencia',
    'Missão' => 'Misión',
    'Família' => 'Familia',
    'Liturgia' => 'Liturgia',
    _ => categoria,
  };
}

/// Temas do desafio de foto.
String temaDesafioIdioma(String tema) {
  if (!emEspanhol) return tema;
  return switch (tema) {
    'O detalhe mais bonito do altar preparado' =>
      'El detalle más bonito del altar preparado',
    'A cruz de um ângulo que ninguém repara' =>
      'La cruz desde un ángulo en el que nadie se fija',
    'A luz mais bonita do ambiente' => 'La luz más bonita del ambiente',
    'Um irmão sorrindo, com a permissão dele' =>
      'Un hermano sonriendo, con su permiso',
    'O canto do ambiente que mais te diz algo hoje' =>
      'El rincón del ambiente que más te dice algo hoy',
    'Antes da festa: mãos preparando' => 'Antes de la fiesta: manos preparando',
    'A flor, a vela ou o tecido mais bonito' =>
      'La flor, la vela o la tela más bonita',
    'O céu de hoje, visto da porta' => 'El cielo de hoy, visto desde la puerta',
    _ => tema,
  };
}

/// Nome da área na capa de entrada, pelo id.
String nomeCapaAreaIdioma(String id, String nomePortugues) {
  if (!emEspanhol) return nomePortugues;
  return switch (id) {
    'liturgia' => 'Liturgia',
    'mural' => 'Mural',
    'preparacao' => 'Preparación',
    'festival' => 'Festival',
    'desafio' => 'Desafío',
    'album' => 'Álbum',
    'oracoes' => 'Oraciones',
    _ => nomePortugues,
  };
}
