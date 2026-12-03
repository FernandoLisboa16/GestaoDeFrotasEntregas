#!/bin/bash

# ==============================================================================
# EXPORTADOR CONSOLIDADO TOTAL EM PASTA DEDICADA (PORTA 3012 + JWT)
# ==============================================================================

BASE_DIR="$HOME/GestaoDeFrotasEntregas"
EXPORT_DIR="$BASE_DIR/Exportacoes_Dataset"
API_URL="http://localhost:3012"
DATA_TAG=$(date +"%Y%m%d_%H%M%S")

mkdir -p "$EXPORT_DIR"

OUT_CSV="$EXPORT_DIR/dataset_total_consolidado.csv"
OUT_JSON="$EXPORT_DIR/dataset_total_consolidado.json"
OUT_BACKUP_CSV="$EXPORT_DIR/backup_consolidado_${DATA_TAG}.csv"

CYAN="\e[38;5;51m"
GREEN="\e[38;5;46m"
YELLOW="\e[38;5;226m"
BOLD="\e[1m"
RST="\e[0m"

echo -e "${BOLD}${CYAN}=================================================================${RST}"
echo -e "${BOLD}${CYAN}      EXPORTACAO TOTAL DE DATASETS -> Exportacoes_Dataset/       ${RST}"
echo -e "${BOLD}${CYAN}=================================================================${RST}"

# 1. Obter Token JWT na porta 3012
TOKEN=$(curl -s -X POST "$API_URL/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@frotas.com","senha":"123456"}' | node -e '
  let d="";
  process.stdin.on("data", c => d += c);
  process.stdin.on("end", () => {
    try { console.log(JSON.parse(d).token || ""); } catch { console.log(""); }
  });
')

if [ -n "$TOKEN" ]; then
  echo -e "${GREEN}✔ Autenticado via JWT na API (Porta 3012)${RST}"
else
  echo -e "${YELLOW}⚠ API offline ou sem resposta JWT — consolidando a partir dos CSVs.${RST}"
fi

# 2. Consolidar dados da API + CSVs e salvar na pasta Exportacoes_Dataset
TOKEN="$TOKEN" BASE_DIR="$BASE_DIR" EXPORT_DIR="$EXPORT_DIR" API_URL="$API_URL" OUT_CSV="$OUT_CSV" OUT_JSON="$OUT_JSON" node -e '
const fs = require("fs");
const path = require("path");
const http = require("http");

const baseDir = process.env.BASE_DIR;
const exportDir = process.env.EXPORT_DIR;
const apiUrl = process.env.API_URL;
const token = process.env.TOKEN;
const outCsv = process.env.OUT_CSV;
const outJson = process.env.OUT_JSON;

function fetchApi(endpoint) {
  return new Promise((resolve) => {
    if (!token) return resolve(null);
    const url = new URL(endpoint, apiUrl);
    http.get({
      hostname: url.hostname,
      port: url.port,
      path: url.pathname,
      headers: { "Authorization": "Bearer " + token }
    }, (res) => {
      let data = "";
      res.on("data", c => data += c);
      res.on("end", () => {
        try {
          const parsed = JSON.parse(data);
          resolve(Array.isArray(parsed) ? parsed : null);
        } catch {
          resolve(null);
        }
      });
    }).on("error", () => resolve(null));
  });
}

function readCsvFile(filename) {
  // Procura primeiro dentro de Exportacoes_Dataset e depois na raiz
  const p1 = path.join(exportDir, filename);
  const p2 = path.join(baseDir, filename);
  const fullPath = fs.existsSync(p1) ? p1 : (fs.existsSync(p2) ? p2 : null);
  if (!fullPath) return [];

  const lines = fs.readFileSync(fullPath, "utf8").trim().split(/\r?\n/);
  if (lines.length < 2) return [];
  const headers = lines[0].split(",").map(h => h.trim());
  return lines.slice(1).map(line => {
    const vals = line.split(",");
    const obj = {};
    headers.forEach((h, idx) => {
      obj[h] = (vals[idx] || "").trim();
    });
    return obj;
  });
}

(async () => {
  const veiculosApi = await fetchApi("/veiculos") || await fetchApi("/api/veiculos");
  const motoristasApi = await fetchApi("/motoristas") || await fetchApi("/api/motoristas");
  const manutencoesApi = await fetchApi("/manutencoes") || await fetchApi("/api/manutencoes");
  const entregasApi = await fetchApi("/entregas") || await fetchApi("/api/entregas");

  const veiculos = (veiculosApi && veiculosApi.length) ? veiculosApi : readCsvFile("dataset_veiculos.csv");
  const motoristas = (motoristasApi && motoristasApi.length) ? motoristasApi : readCsvFile("dataset_motoristas.csv");
  const manutencoes = (manutencoesApi && manutencoesApi.length) ? manutencoesApi : readCsvFile("dataset_manutencao.csv");
  const analitico = (entregasApi && entregasApi.length) ? entregasApi : readCsvFile("dataset_analitico.csv");

  const consolidadoRows = [];

  veiculos.forEach(v => {
    consolidadoRows.push({
      entidade: "VEICULO",
      identificador: v.placa || v.id || "N/A",
      nome_descricao: v.modelo || "Veiculo",
      categoria_tipo: v.categoria || "Frota",
      status: v.status || "ATIVO",
      metrica_principal: `${v.km || 0} km`,
      valor_financeiro: Number(v.custoManutencao || v.custo_manutencao || 0).toFixed(2)
    });
  });

  motoristas.forEach(m => {
    consolidadoRows.push({
      entidade: "MOTORISTA",
      identificador: m.cnh || m.id || "N/A",
      nome_descricao: m.nome || "Motorista",
      categoria_tipo: `CNH ${m.categoriaCnh || m.categoria_cnh || "E"}`,
      status: m.status || "ATIVO",
      metrica_principal: `${m.viagens || 0} viagens`,
      valor_financeiro: "0.00"
    });
  });

  manutencoes.forEach(mn => {
    consolidadoRows.push({
      entidade: "MANUTENCAO",
      identificador: mn.placa || "N/A",
      nome_descricao: mn.tipoServico || mn.tipo_servico || "Servico",
      categoria_tipo: mn.prioridade || "MEDIA",
      status: mn.status || "PENDENTE",
      metrica_principal: mn.data || mn.data_registro || "2026-12-03",
      valor_financeiro: Number(mn.custo || mn.custo_estimado || 0).toFixed(2)
    });
  });

  analitico.forEach((a, i) => {
    consolidadoRows.push({
      entidade: "ENTREGA_ANALITICO",
      identificador: a.id || `ENT-${i + 1}`,
      nome_descricao: a.destino || a.rota || Object.values(a)[0] || "Operacao",
      categoria_tipo: a.categoria || "Logistica",
      status: a.status || "CONCLUIDO",
      metrica_principal: `${a.peso || 0} kg`,
      valor_financeiro: Number(a.valor || 0).toFixed(2)
    });
  });

  const header = "entidade,identificador,nome_descricao,categoria_tipo,status,metrica_principal,valor_financeiro";
  const csvLines = [header, ...consolidadoRows.map(r =>
    [r.entidade, r.identificador, r.nome_descricao, r.categoria_tipo, r.status, r.metrica_principal, r.valor_financeiro]
      .map(val => `"${String(val).replace(/"/g, "\"\"")}"`)
      .join(",")
  )];
  fs.writeFileSync(outCsv, csvLines.join("\n") + "\n", "utf8");

  const jsonPayload = {
    geradoEm: new Date().toISOString(),
    pastaDestino: exportDir,
    resumo: {
      totalRegistros: consolidadoRows.length,
      veiculos: veiculos.length,
      motoristas: motoristas.length,
      manutencoes: manutencoes.length,
      entregasAnalitico: analitico.length
    },
    dados: { veiculos, motoristas, manutencoes, analitico }
  };
  fs.writeFileSync(outJson, JSON.stringify(jsonPayload, null, 2), "utf8");

  console.log(`✔ Veiculos:          ${veiculos.length}`);
  console.log(`✔ Motoristas:        ${motoristas.length}`);
  console.log(`✔ Manutencoes:       ${manutencoes.length}`);
  console.log(`✔ Analitico:         ${analitico.length}`);
  console.log(`-----------------------------------------------------------------`);
  console.log(`✔ TOTAL EXPORTADO:   ${consolidadoRows.length} registros`);
})();
'

# 3. Cria tambem uma copia com data/hora e move CSVs soltos antigos para a pasta
cp "$OUT_CSV" "$OUT_BACKUP_CSV"
mv "$BASE_DIR"/dataset_*.csv "$EXPORT_DIR"/ 2>/dev/null

echo -e "${GREEN}✔ Todos os arquivos foram salvos na pasta:${RST}"
echo -e "  ${BOLD}$EXPORT_DIR/${RST}"
ls -lh "$EXPORT_DIR"
echo -e "${BOLD}${CYAN}=================================================================${RST}"
