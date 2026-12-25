# Dabar — app público do @dabar.catolico

App Android para qualquer pessoa baixar e usar, ligado ao perfil
@dabar.catolico. Separado do Dabar pessoal do Cainã, que continua
pessoal e não é divulgado no perfil.

## O que tem

- Início editorial no estilo das capas do perfil: imagem gerada em
  pintura com textura, título em serifada elegante, citação,
  alternando claro e escuro.
- Liturgia diária completa e direta, com o texto da Bíblia do app.
- Santo do dia em perfil social (nome sempre traduzido, stories do
  dia a dia, feed e história, sem repetir conteúdo entre as partes).
- Bíblia de 73 livros com comentários por versículo, marcações,
  notas, favoritos, busca e histórico — tudo no aparelho.
- Orações em português e latim, terço guiado com mistérios e
  pinturas clássicas, vozes profundas configuráveis.
- Conteúdo: TODAS as publicações do @dabar.catolico em versão mais
  completa que o carrossel (texto inteiro, fontes e citações
  conferidas, capa alternando clara/escura, leitura corrida sem
  card). O acervo cresce a cada pacote aprovado e publicado:
  ver `lib/conteudo_perfil.dart`.
- Atualização dentro do próprio app, sem cair no GitHub: tela
  inteira opaca e bloqueante com as novidades enquanto baixa,
  instalação pelo canal `instalarApk` e tour em stories só da
  última atualização, com pular (`lib/update.dart`, rota nas
  releases de cainalo/dabar-publico, novidades do `NOVIDADES.md`).

## O que não tem

Studio de cartões, fichas, preparação do Caminho, cantos do
Ressuscitou, intenções pessoais, conta/login, avatar, sala/QR de
comunidade e qualquer dado pessoal ou de família. Sem loja nem
moedas. Sem imagens do Kiko nem símbolos do Caminho como imagem.

## Publicação (preparado em 25/12/2026; falta executar, com o Cainã)

Código pronto para a primeira publicação (1.0.0+1): CI em
`.github/workflows/flutter.yml` (Java 21, test+analyze, APK
arm64, release `dabar-<run_number>` com `Dabar.apk` e corpo do
`NOVIDADES.md`), assinatura fixa em `android/app/signing/` e
rota de atualização preenchida. Falta, nesta ordem:

1. Criar a keystore fixa própria do app público e guardá-la no
   segredo `DABAR_PUBLICO_DEBUG_KEYSTORE_BASE64` (sem ele o CI
   falha fechado, de propósito) e preencher `DABAR_CERT_SHA256`
   no workflow com a impressão do certificado.
2. Criar o repositório público cainalo/dabar-publico e subir o
   código (o `.gitignore` já barra keystore, binários
   materializados e conteúdo segurado). O envio só aceita UTF-8:
   todo binário vai em `.b64` (`assets/*_b64/`,
   `android/app/icon-b64/`, `gradle-wrapper.jar.b64`) e o CI
   materializa com `tool/materializar_binarios.sh` antes do
   `pub get` — localmente, rode o mesmo script após clonar.
3. Conferir a primeira release e o download/atualização no aparelho.
4. Link de download na bio do @dabar.catolico.

## Regras do Cainã — não esquecer (cobrado em 25/12/2026)

Valem para este app as regras vivas do Dabar, adaptadas ao público:

- **Sem letrinha miúda**: só elementos principais, título e ação.
  Nenhum texto de interface abaixo de 14,5; créditos só na página
  Créditos.
- **Sem texto explicativo de página**: nada de subtítulo dizendo o
  que a página é ou faz. Título e conteúdo, direto. Sem título de
  seção desnecessário (ex.: "Do perfil, mais completo" no Início,
  removido em 25/12/2026). A citação com referência no card do
  artigo **fica**: é conteúdo aprovado por ele ("Os cards dos
  conteúdos estavam bons", 25/12/2026 15:35), não parágrafo
  explicativo de página — card é capa, kicker, título e citação.
  Página principal também **sem título com o nome da página** no
  topo ("O título que estou dizendo é o 'conteúdo' no topo da
  página", 25/12/2026 15:37): Conteúdo, Bíblia e Orações abrem
  direto no conteúdo. Título de conteúdo fica (celebração na
  Liturgia, nome do santo, artigo, livro/oração aberto) e página
  de detalhe mantém o seu (Configurações, Créditos, Vozes).
- **Sem ícone genérico**: ícone de identidade é desenhado no
  código (`lib/icones_principais.dart`: Dalet da caverna, lecionário
  com chama, capas empilhadas, Bíblia com fita, terço, auréola,
  engrenagem com cruz, busca, fita, ampulheta, sino, chama).
  Ícone de biblioteca só em controle universal pequeno (fechar,
  chevron, play/stop, check).
- **Barra inferior fina e minimalista**: só ícones próprios,
  **sem legenda**, casca de vidro flutuante sempre visível.
- Fundo de **caverna fixo** em todas as páginas; arrastar troca de
  página com som; casca sempre visível (santo · logo · configurações
  no topo, barra fina embaixo), conteúdo rolando por baixo.
- Simétrico, centralizado, texto corrido **justificado**.
- Cards transparentes de vidro com sombra; conteúdo de card
  arredondado acompanha o canto, sem corte.
- Bíblia, Liturgia, orações e artigo **sem card atrás**, texto
  corrido sobre a caverna. Liturgia completa e direta, texto da
  Bíblia do app, tocar na leitura abre a Bíblia.
- Filtros atrás de **botão redondo só com ícone** junto à barra
  inferior (seções do Conteúdo), não em fileira solta.
- Cor do tempo litúrgico nos acentos; festas cristãs (Páscoa sem
  coelho); capa editorial do perfil alternando clara/escura, imagem
  gerada com textura, título em serifada e citação conferida.
- Santo como perfil social, nome sempre traduzido, cada parte com
  conteúdo diferente (bio/destaques/publicações/história), stories
  do dia a dia.
- Sem loja, moedas ou dinheiro; sem imagens do Kiko nem símbolos
  do Caminho como imagem; documentos só completos, senão nada;
  frase de santo só real com fonte.
- Vozes: duas profundas, um narrador só, configuradas fora do
  terço (Configurações); música para enquanto ele lê.
- Atualização dentro do app, sem cair no GitHub, tela inteira com
  novidades e tour só da última atualização, com pular.
- Vertical travado; português brasileiro em tudo.
- Prints conferidos um por um antes de mostrar mudança visual;
  nada publicado sem aprovação dele.

Não se aplicam aqui, por decisão dele: Studio de cartões, fichas e
ponte, preparação teminha/temão/Eucaristia, cantos do Ressuscitou,
intenções pessoais, avatar, conta/login, QR de comunidade e dados
da família — o app público é o perfil para todos, separado do
Dabar pessoal.

## Assinatura do app (sem segredo colado no GitHub)

A chave que assina o APK precisa ser sempre a mesma, senão a
atualização não instala por cima. Ela não fica neste repositório
nem num segredo colado à mão: vive guardada num serviço no
Netlify do Cainã (`dabar-assinatura`, no site da ponte das
fichas), que só entrega a chave para a automação deste
repositório, na branch main, provando identidade com token OIDC
do GitHub Actions. Na primeira publicação a automação gerou a
chave e guardou no serviço; o serviço só aceita a primeira e
nunca troca. Se qualquer passo falhar, a publicação para em vez
de sair com assinatura trocada.

Risco residual, em linguagem simples: quem conseguir rodar a
automação da branch main deste repo recebe a chave. É o mesmo
nível de confiança de um segredo comum do GitHub Actions, com a
diferença de a chave morar no Netlify. Por isso, só o Cainã (e o
Muse autorizado por ele) deve ter acesso de escrita à main.
