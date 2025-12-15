# API CCEE - 7 dx (versão pública, sanitizada)

Este repositório contém uma versão sanitizada do workflow n8n **"API CCEE - 7 dx"**. O fluxo consulta a API da CCEE para obter migrações e medições por Unidade Consumidora (UC) e exporta resultados para Google Sheets.

AVISO IMPORTANTE
- Este repositório é público. O arquivo `workflow.sanitized.json` NÃO contém credenciais nem IDs sensíveis — estes foram substituídos por placeholders.
- Antes de executar, configure credenciais e IDs no seu ambiente n8n. Nunca comite segredos (service account JSON, client_secret, ENCRYPTION_KEY, `.env`, etc.).

Conteúdo
- `workflow.sanitized.json` — workflow n8n (credenciais removidas; placeholders usados).
- `import.sh` — script de exemplo para importar o workflow via API (usa variável de ambiente `N8N_API_KEY`).
- `chaves_api_template.csv` — modelo da sheet com chaves/parametros (exemplo).
- `.gitignore`
- `README.md` — este arquivo.

Resumo do que o workflow faz
- Lê parâmetros e credenciais (client_id / client_secret / códigos) de uma Google Sheet (node "Lê DB Credenciais").
- Gera token OAuth na API da CCEE.
- Recupera lista de migrações; para cada UC consulta medições (com paginação) e agrega consumo.
- Exporta resultados para Google Sheets (abas `Consumo_mensal` e `Lista_migrados`).
- Agendado por Cron (nós Cron do workflow).

Modelos de Sheets (obrigatórios)

1) Sheet de chaves / parâmetros (sheet "chaves api")
- Nome sugerido do arquivo/planilha: livre, mas o node do workflow deve apontar para o `documentId` correto.
- Colunas (header obrigatório, ordem não importa):
  - UF
  - client_id
  - client_secret
  - codigoAgente
  - codigoPerfil
  - codigoAgenteConcessionaria
  - id_sheets

Observação: o workflow atual espera ler essas colunas (por expressão como `$json.client_id`) — mantenha exatamente esses nomes de coluna. Veja o arquivo `chaves_api_template.csv` neste repositório com um exemplo.

2) Sheets de dados de medição (destination)
- O workflow grava/cria/limpa abas chamadas:
  - Consumo_mensal
  - Lista_migrados
- Cada aba deve existir no document indicado por `id_sheets` (ou o workflow criará as abas quando configurado corretamente), e a service account usada no n8n deve ter permissão de edição.

Placeholders no `workflow.sanitized.json`
- `REPLACE_GOOGLE_SHEET_ID` — substitua pelo ID da planilha que contém a sheet de chaves.
- `REPLACE_SHEET_NAME_OR_GID` — substitua pelo nome da aba ou pelo `gid=...` correspondente.
- Outros blocos `credentials` foram removidos: você deve criar as credentials no n8n (Google Service Account) e selecioná-las nos nodes Google Sheets após a importação.

Importação e configuração (resumo rápido)

1) Importar workflow
- Via UI n8n: Workflows → Import → carregar `workflow.sanitized.json`.
- Via CLI (no servidor/container):
  n8n import:workflow --input=workflow.sanitized.json
- Via API (usar `import.sh`):
  export N8N_API_KEY="seu_token"
  export N8N_BASE_URL="https://seu-n8n.example.com"   # opcional
  ./import.sh workflow.sanitized.json

2) Após importar
- Criar no n8n a credential "Google Service Account" (upload do JSON da service account).
- Nas nodes Google Sheets do workflow, selecionar a credential criada.
- Substituir `REPLACE_GOOGLE_SHEET_ID` e `REPLACE_SHEET_NAME_OR_GID` pelos valores reais (ou selecionar via lista se o n8n mostrar).
- Verificar que a planilha de chaves possui as colunas do modelo e que a service account tem acesso.
- Testar nodes individualmente (Execute Node) antes de ativar o workflow agendado.

Boas práticas de segurança
- Nunca comite: JSON da service account, client_secret, ENCRYPTION_KEY, `.env`, ou qualquer arquivo com segredos.
- Para deploys automatizados com GitHub Actions, use GitHub Secrets (ex.: `N8N_API_KEY`, `GOOGLE_SERVICE_ACCOUNT_JSON`) e não escreva esses valores no repositório.
- Revise `MAX_CONCURRENT` e limites da API CCEE para evitar throttling.