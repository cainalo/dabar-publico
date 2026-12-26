# Verbum Logos Dabar — app público do @dabar.catolico

App Android gratuito, ligado ao perfil @dabar.catolico: Palavra,
Liturgia e vida da Igreja para qualquer pessoa baixar e usar.
Sem conta, sem loja, sem moedas, sem rastreamento.

Versão 1.0.0 publicada nas releases deste repositório; o código
atual é a 1.1.0+2, em preparação.

## O que tem

- Início editorial no estilo das capas do perfil: imagem em
  pintura com textura, título em serifada, citação, alternando
  claro e escuro.
- Liturgia diária completa e direta, com o texto da Bíblia do
  app (ver o aviso abaixo).
- Santo do dia em perfil social: nome sempre traduzido, stories
  do dia a dia, feed e história, sem repetir conteúdo entre as
  partes.
- Bíblia de 73 livros com comentários por versículo, marcações,
  notas, favoritos, busca e histórico — tudo no aparelho.
- Orações em português e latim, terço guiado com mistérios e
  pinturas clássicas, duas vozes profundas configuráveis.
- Aprofundamento (1.1.0): Lectio Divina guiada do Evangelho do
  dia, exame de consciência guiado, combate espiritual, rotina
  de acordar e dormir, catequese em stories a partir dos
  artigos do acervo, caminho do santo em passos e lembretes
  locais opcionais (nascem desligados, agendados no aparelho).
- Conteúdo: as publicações do @dabar.catolico em versão mais
  completa que o carrossel, com fontes e citações.
- Atualização dentro do próprio app: tela inteira com as
  novidades enquanto baixa, instalação pelo instalador do
  Android e tour em stories só da última atualização, com
  opção de pular. O APK só baixa da release oficial deste
  repositório, por HTTPS, e o Android só instala por cima se a
  assinatura for a mesma da versão instalada.

## Aviso sobre a Bíblia do app

O texto é a Bíblia Portuguesa Mundial (eBible.org), de domínio
público: **rascunho ainda em revisão, sem aprovação
eclesiástica verificada**, podendo diferir da tradução oficial
da CNBB. Detalhes em [CREDITOS.md](CREDITOS.md).

## Privacidade e rede

- Sem conta/login, sem analytics, sem rastreamento, sem
  anúncios. Marcações, notas, favoritos, histórico e
  preferências ficam só no aparelho (sem backup em nuvem nem
  transferência entre aparelhos).
- A rede só é usada para: conferir/baixar a atualização e as
  imagens de novidade, sempre dos endereços oficiais deste
  repositório no GitHub (`api.github.com`,
  `raw.githubusercontent.com`, `github.com` e o
  redirecionamento do arquivo da release); e abrir o perfil
  @dabar.catolico no Instagram quando a pessoa toca no botão.
  Fontes e conteúdo vão embutidos no app.
- Permissões Android: internet (atualização), notificações e
  reinício do aparelho (lembretes locais opcionais, só se
  ligados) e instalar pacotes (a atualização baixada dentro do
  app). Nada de câmera, microfone, localização, contatos ou
  arquivos.

## O que não tem

Studio de cartões, fichas, preparação de celebrações, cantos,
intenções pessoais, conta/login, avatar, sala/QR de comunidade
e qualquer dado pessoal ou de família. Sem imagens de Kiko
Argüello nem símbolos de movimento eclesial como imagem.

## Estrutura

- `lib/` — o app (telas, Liturgia, Bíblia, orações, santo,
  acervo do perfil, atualização em `lib/update.dart`).
- `assets/` — Bíblia, capas, fontes, áudios e imagens (parte em
  base64, `*_b64/`, decodificada no aparelho).
- `android/` — projeto Android; assinatura fixa fora do repo
  (ver abaixo).
- `test/` — testes; `tool/` — geração de prints fora da suíte.
- `.github/workflows/flutter.yml` — CI: testes, análise, APK
  arm64 e release `dabar-<run_number>` com `Dabar.apk` e as
  novidades do `NOVIDADES.md`.
- `CREDITOS.md` — fontes, licenças e o aviso da Bíblia.

## Assinatura e publicação

A keystore fixa de assinatura **não fica no repositório**: o CI
a materializa do segredo `DABAR_PUBLICO_DEBUG_KEYSTORE_BASE64`
e falha fechado sem ele. A senha da keystore (`android`, alias
`androiddebugkey`) é o padrão público da keystore de debug do
Android — não é segredo; a proteção real é o arquivo nunca sair
do segredo do CI, porque quem tiver o arquivo assina como o
Dabar. Antes de publicar, o CI confere o `applicationId` e
exige a impressão SHA-256 do certificado igual à gravada em
`DABAR_CERT_SHA256` no workflow (a da 1.0.0 publicada; a
impressão é pública, vai dentro de todo APK). Vazio ou
divergente, nada é publicado.

Risco residual, para não esquecer: quem comprometer este
repositório, o segredo do CI ou qualquer serviço externo de
assinatura ligado ao Actions (por exemplo via token OIDC —
o workflow atual não pede `id-token` nem usa serviço externo)
consegue publicar uma release assinada válida, que o app
instalado aceita como atualização. As travas acima (segredo
fora do repo, impressão do certificado conferida, versão sempre
maior que a anterior) reduzem o estrago, mas a conta do GitHub
e as permissões do repositório continuam sendo a raiz da
confiança: proteger a conta, revisar quem tem acesso de escrita
e manter a branch `main` protegida.

## Regras de design e conteúdo

- Sem letrinha miúda: só elementos principais, título e ação;
  créditos só na página Créditos e em `CREDITOS.md`.
- Sem texto explicativo de página: título e conteúdo, direto.
- Ícones de identidade desenhados no código; barra inferior
  fina, só ícones, casca de vidro flutuante sempre visível.
- Estética de vitral VLD sobre a caverna: luz azul, dourada
  e vermelha com chumbo e pinceladas de impasto, combinando
  com a logo e com as capas de pincelada marcada do perfil;
  cards arredondados de borda fina, capa sem borda ornamentada.
- Fundo de caverna fixo em todas as páginas; simétrico,
  centralizado, texto corrido justificado; vertical travado;
  português brasileiro em tudo.
- Bíblia, Liturgia, orações e artigo sem card atrás, texto
  corrido. Cor do tempo litúrgico nos acentos.
- Santo como perfil social, nome sempre traduzido, cada parte
  com conteúdo diferente.
- Documentos da Igreja só completos, senão nada; frase de santo
  só real, com fonte; nada inventado.
- Atualização em tela inteira e opaca, com novidades, sem cair
  no navegador nem no GitHub, e tour só da última atualização.
