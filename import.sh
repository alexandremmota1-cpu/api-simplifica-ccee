#!/usr/bin/env bash
# Script para importar um workflow sanitizado para uma instância n8n via API.
# Uso:
#   N8N_API_KEY=seu_token ./import.sh workflow.sanitized.json
#
# Não commit este arquivo com N8N_API_KEY setado. Guarde tokens em variáveis/Secrets.

if [ -z "$1" ]; then
  echo "Usage: $0 workflow-file.json"
  exit 1
fi

WORKFLOW_FILE="$1"

if [ -z "$N8N_API_KEY" ]; then
  echo "ERROR: Set N8N_API_KEY environment variable first."
  echo "Example: export N8N_API_KEY=\"seu_token_aqui\""
  exit 2
fi

N8N_BASE_URL="${N8N_BASE_URL:-https://your-n8n-instance.com}"

echo "Importando $WORKFLOW_FILE para $N8N_BASE_URL ..."

curl -sS -X POST "$N8N_BASE_URL/api/v1/workflows" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $N8N_API_KEY" \
  --data-binary @"$WORKFLOW_FILE"

echo
echo "Se ocorreram erros, verifique o output acima e o log da instância n8n."