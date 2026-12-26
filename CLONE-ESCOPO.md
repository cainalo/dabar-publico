# Clone do Dabar pessoal sem Cantos — 26/12/2026

Decisão dele: clone literalmente igual ao Dabar pessoal, página
inicial igual (Liturgia Diária direta, não a do print composto),
mas "a parte dos cantos não vai entrar no app novo".

Removido: página/área Cantos e catálogo, fichas escaneadas
embutidas (assets/fichas_b64 apagado), ponte de fichas,
reconstrução por IA, conta/login (só existia para a ponte/IA),
notificação "Ficha pronta", ligação canto↔versículo na Bíblia e
dependências de OCR/câmera da ficha. Na Preparação, o nome do
canto da celebração é escrito à mão.

Mantido igual ao pessoal: Liturgia (página inicial), Preparação,
Orações/terço, Bíblia, santos, avatar, Studio, sala/QR,
notificações e barras/casca originais. Mantido do público: nome
Verbum Logos Dabar, logo VLD rosácea, applicationId
br.com.dabarcatolico.dabar e rota de atualização do repo público.
Versão local 1.5.0+6, SEM publicar, aguardando aprovação.

Tags são informação interna (filtro/pesquisa), nunca aparecem
nos cards — decisão dele em 26/12/2026 ao ver "Palavra /
Oração / Manhã" no card do feed da versão anterior. No clone
atual não há card com tag visível; os chips restantes são
filtros/seletores de tela, não tags de card. Se o feed de
publicações voltar, as tags ficam só no dado interno.

Risco restante de anonimato: repo público na conta pessoal e
comentários/identificadores do app pessoal no código. Sem fichas
nem backend pessoal no app.
