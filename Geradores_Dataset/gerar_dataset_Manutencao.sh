#!/bin/bash
source "$(dirname "$0")/_jwt_helper.sh"

CSV_OUT="$HOME/GestaoDeFrotasEntregas/Exportacoes_Dataset/dataset_manutencao.csv"
echo "=========================================================="
echo " GERADOR DE DATASET: MANUTENCOES (PORTA 3012 + JWT AUTH)"
echo "=========================================================="

TOKEN=$(obter_token_jwt)
if [ -n "$TOKEN" ]; then
  echo "✔ Autenticado via JWT com sucesso!"
else
  echo "⚠ API offline ou sem JWT ativo — gerando apenas CSV local."
fi

echo "placa,tipo_servico,prioridade,status,custo_estimado,data_registro" > "$CSV_OUT"

MANUTENCOES=(
  "GHI-9012|Retifica de Motor e Turbina|CRITICA|EM_ANDAMENTO|34200.00|2026-12-01"
  "PQR-1122|Troca de Embreagem e Cambio|ALTA|AGUARDANDO_PECA|19800.00|2026-12-02"
  "ABC-1234|Revisao Preventiva 140k km|MEDIA|CONCLUIDA|18500.00|2026-11-28"
  "STU-3344|Sistema de Freios ABS e Suspensao|CRITICA|EM_ANDAMENTO|15400.00|2026-12-03"
  "DEF-5678|Alinhamento Balanceamento e Pneus|BAIXA|CONCLUIDA|12300.00|2026-11-25"
  "JKL-3456|Injecao Eletronica e Filtros|MEDIA|PENDENTE|8900.00|2026-12-03"
  "YZA-7788|Alternador e Chicote Eletrico|ALTA|PENDENTE|7100.00|2026-12-02"
)

for item in "${MANUTENCOES[@]}"; do
  IFS="|" read -r placa servico prio status custo data <<< "$item"
  echo "$placa,$servico,$prio,$status,$custo,$data" >> "$CSV_OUT"

  if [ -n "$TOKEN" ]; then
    curl -s -o /dev/null -X POST "$API_BASE/manutencoes" \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $TOKEN" \
      -d "{\"placa\":\"$placa\",\"tipoServico\":\"$servico\",\"prioridade\":\"$prio\",\"status\":\"$status\",\"custo\":$custo,\"data\":\"$data\"}"
  fi
done

echo "✔ Dataset gerado em: $CSV_OUT (${#MANUTENCOES[@]} registros)"
