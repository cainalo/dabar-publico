# Créditos e licenças — Dabar

## Bíblia — leia isto

O texto bíblico do app é a **Bíblia Portuguesa Mundial**
(eBible.org, código `porbrbsl`), de **domínio público**. É um
**rascunho ainda em revisão, sem aprovação eclesiástica
verificada**, e pode diferir da tradução oficial da CNBB. Os 73
livros estão completos no aparelho, mas para estudo sério e para
a liturgia confira sempre numa edição aprovada. A Liturgia
Diária do app usa as referências do Lecionário romano no Brasil
e mostra o texto desta mesma Bíblia — não é a tradução oficial
das Edições CNBB.

Os comentários por versículo são redação própria do Dabar, na
tradição da Igreja, assinados como "Comentário do Dabar" na
folha do versículo. Nada é atribuído a santo ou Padre da Igreja
sem fonte.

## Textos

- Orações tradicionais em português e latim: fórmulas antigas de
  domínio público; o latim segue a Vulgata (domínio público).
  Nenhuma tradução editorial moderna é copiada.
- Santo do dia: calendário e fatos conferidos em fontes da
  Igreja (CNBB, Martirológio Romano, Vatican News); a fonte de
  cada santo vai registrada no código (`lib/santos_base.dart`,
  `lib/santos_completos.dart`). Frase de santo só entra real e
  com fonte.
- Publicações do perfil @dabar.catolico em versão completa:
  redação própria do perfil, com as fontes citadas em cada
  artigo.

## Imagens e sons

- Capas editoriais, fundo de caverna, cenas dos stories dos
  santos e demais ilustrações: imagens geradas para o Dabar.
  Nenhuma obra de Kiko Argüello é copiada ou usada.
- Pinturas clássicas de santos (domínio público, via Wikimedia
  Commons), com crédito registrado por imagem no código:
  Ludovico Cigoli, São Francisco em oração (séc. XVI–XVII);
  Bartolomé Esteban Murillo, A visão de Santo Antônio de Pádua
  (séc. XVII); Philippe de Champaigne, Santo Agostinho
  (séc. XVII); Carlo Crivelli, São Tomás de Aquino (séc. XV) e
  Santo Estêvão (1476, National Gallery, Londres); Tadeusz
  Kuntze, O milagre de São João Câncio (c. 1767, Museu Nacional
  de Cracóvia); Domenichino, São João Evangelista (1621–1629,
  National Gallery, Londres).
- Pinturas dos mistérios do terço (`assets/misterios_b64/`):
  pinturas clássicas de domínio público. **Pendência honesta:**
  o crédito individual de cada uma (autor, obra, fonte) ainda
  não está registrado neste arquivo — registrar antes de
  afirmar a proveniência uma a uma.
- Vozes das orações e do terço (Serena e Forte): áudios gerados
  para o Dabar. Trilha e efeitos: sons sintetizados para o
  Dabar. Leitura de texto corrido (Liturgia, página interna)
  só toca gravação na voz do perfil; sem gravação registrada,
  o app declara o limite — a voz padrão do aparelho
  (TextToSpeech) não é usada.

## Fonte

Noto Serif (Bold e Bold Italic), Copyright 2015 Google LLC,
sob a **SIL Open Font License 1.1** (OFL). A fonte pode ser
usada, estudada e redistribuída nos termos da OFL; o nome
"Noto Serif" é marca dos seus autores.

## Bibliotecas (versões no `pubspec.lock`)

Todas de código aberto, baixadas do pub.dev com soma de
verificação registrada no `pubspec.lock`:

| Biblioteca | Versão | Licença |
|---|---|---|
| material_ui | 1.14.0 | BSD-3-Clause (Flutter Authors) |
| cupertino_icons | 1.0.9 | MIT |
| audioplayers | 6.8.1 | MIT (Blue Fire) |
| shared_preferences | 2.5.6 | BSD-3-Clause (Flutter Authors) |
| path_provider | 2.1.7 | BSD-3-Clause (Flutter Authors) |
| package_info_plus | 10.2.2 | BSD-3-Clause |
| url_launcher | 6.3.3 | BSD-3-Clause (Flutter Authors) |
| flutter_local_notifications | 23.2.0 | BSD-3-Clause |
| timezone | 0.11.2 | BSD-2-Clause |

O texto completo de cada licença acompanha o pacote no pub.dev.
O código do próprio Dabar ainda não tem licença declarada neste
repositório.
