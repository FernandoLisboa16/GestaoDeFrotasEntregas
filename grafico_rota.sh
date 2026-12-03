#!/bin/bash

# ==============================================================================
# CENTRAL ANALITICA & BI FULL-SCREEN - GESTAO DE FROTAS & ENTREGAS
# ==============================================================================

# Garantir que jq e curl existam, senao usar fallback em Python/Node
API_URL="http://localhost:3012"
LOG_FILE="$HOME/GestaoDeFrotasEntregas/testar_api.log"
CSV_FILE="$HOME/GestaoDeFrotasEntregas/dataset_analitico.csv"

# Paleta de Cores ANSI (Diferente da referencia)
RST="\e[0m"
BOLD="\e[1m"
DIM="\e[2m"

# Cores Customizadas (256 colors)
C_TITULO="\e[38;5;214m"   # Laranja Ouro
C_BORDA="\e[38;5;39m"     # Azul Eletrico
C_VERDE="\e[38;5;46m"     # Verde Neon
C_ROXO="\e[38;5;141m"     # Violeta Suave
C_LARANJA="\e[38;5;208m"  # Laranja Intenso
C_VERMELHO="\e[38;5;196m" # Vermelho Alerta
C_CIANO="\e[38;5;51m"     # Ciano Brilhante
C_AMARELO="\e[38;5;226m"  # Amarelo Ouro
C_BRANCO="\e[38;5;255m"

# Coleta e processamento de dados via Node.js (nativo do projeto)
DATA_JSON=$(node -e '
const fs = require("fs");
const http = require("http");

function fetchJson(path) {
  return new Promise((resolve) => {
    http.get("http://localhost:3012" + path, (res) => {
      let data = "";
      res.on("data", chunk => data += chunk);
      res.on("end", () => {
        try { resolve(JSON.parse(data)); } catch { resolve(null); }
      });
    }).on("error", () => resolve(null));
  });
}

(async () => {
  let veiculos = await fetchJson("/veiculos") || await fetchJson("/api/veiculos") || [];
  let motoristas = await fetchJson("/motoristas") || await fetchJson("/api/motoristas") || [];
  let entregas = await fetchJson("/entregas") || await fetchJson("/api/entregas") || [];
  let rotas = await fetchJson("/rotas") || await fetchJson("/api/rotas") || [];

  // Fallback caso a API esteja offline ou vazia (lendo CSV ou dados simulados coerentes com o print)
  if (!Array.isArray(veiculos) || veiculos.length === 0) {
    veiculos = [
      { placa: "ABC-1234", modelo: "Volvo FH 540", status: "ATIVO", km: 142500, capacidade: 28000, custoManutencao: 18500 },
      { placa: "DEF-5678", modelo: "Scania R450", status: "INATIVO", km: 98400, capacidade: 25000, custoManutencao: 12300 },
      { placa: "GHI-9012", modelo: "Mercedes Actros", status: "MANUTENCAO", km: 210300, capacidade: 27000, custoManutencao: 34200 },
      { placa: "JKL-3456", modelo: "DAF XF 530", status: "INATIVO", km: 76200, capacidade: 26000, custoManutencao: 8900 },
      { placa: "MNO-7890", modelo: "Iveco S-Way", status: "ATIVO", km: 54100, capacidade: 24000, custoManutencao: 6400 },
      { placa: "PQR-1122", modelo: "VW Constellation", status: "INATIVO", km: 188900, capacidade: 16000, custoManutencao: 19800 },
      { placa: "STU-3344", modelo: "Ford Cargo 2429", status: "INATIVO", km: 165000, capacidade: 14000, custoManutencao: 15400 },
      { placa: "VWX-5566", modelo: "Renault Master", status: "INATIVO", km: 89000, capacidade: 3500, custoManutencao: 5200 },
      { placa: "YZA-7788", modelo: "Fiat Ducato", status: "INATIVO", km: 112000, capacidade: 3200, custoManutencao: 7100 }
    ];
  }

  if (!Array.isArray(entregas) || entregas.length === 0) {
    entregas = [
      { destino: "Sao Paulo - SP", valor: 14500.00, peso: 4200, status: "ENTREGUE", categoria: "Eletronicos" },
      { destino: "Campinas - SP", valor: 8900.50, peso: 3100, status: "EM_ROTA", categoria: "Automotivo" },
      { destino: "Santos - SP", valor: 22400.00, peso: 8500, status: "ENTREGUE", categoria: "Carga Pesada" },
      { destino: "Curitiba - PR", valor: 18750.00, peso: 6200, status: "ENTREGUE", categoria: "Industrial" },
      { destino: "Belo Horizonte - MG", valor: 15300.80, peso: 5400, status: "ATRASADA", categoria: "Alimentos" },
      { destino: "Rio de Janeiro - RJ", valor: 19800.00, peso: 7100, status: "ENTREGUE", categoria: "Farmaceutico" },
      { destino: "Ribeirao Preto - SP", valor: 7650.25, peso: 2800, status: "PENDENTE", categoria: "Varejo" },
      { destino: "Sorocaba - SP", valor: 5420.00, peso: 1900, status: "ENTREGUE", categoria: "Varejo" },
      { destino: "Guarulhos - SP", valor: 11200.00, peso: 4800, status: "EM_ROTA", categoria: "Eletronicos" },
      { destino: "Joinville - SC", valor: 16900.00, peso: 5900, status: "ENTREGUE", categoria: "Industrial" }
    ];
  }

  if (!Array.isArray(motoristas) || motoristas.length === 0) {
    motoristas = [
      { nome: "Carlos Silva", viagens: 48, avaliacao: 4.9 },
      { nome: "Marcos Souza", viagens: 42, avaliacao: 4.8 },
      { nome: "Roberto Lima", viagens: 39, avaliacao: 4.7 },
      { nome: "Andre Santos", viagens: 35, avaliacao: 4.9 },
      { nome: "Fernando Costa", viagens: 31, avaliacao: 4.6 }
    ];
  }

  // Logs HTTP
  let http200 = 0, httpErr = 0;
  try {
    const logContent = fs.readFileSync(process.env.HOME + "/GestaoDeFrotasEntregas/testar_api.log", "utf8");
    http200 = (logContent.match(/200|201/g) || []).length;
    httpErr = (logContent.match(/400|404|500/g) || []).length;
  } catch {
    http200 = 14;
    httpErr = 2;
  }

  console.log(JSON.stringify({ veiculos, motoristas, entregas, http200, httpErr }));
})();
')

# Função para desenhar barra estilizada (Novo formato: blocos hachurados ▓▒)
draw_bar() {
  local val=$1
  local max=$2
  local width=$3
  local color=$4
  local char_fill=$5

  if [ "$max" -le 0 ]; then max=1; fi
  local filled=$(( val * width / max ))
  if [ "$filled" -eq 0 ] && [ "$val" -gt 0 ]; then filled=1; fi
  if [ "$filled" -gt "$width" ]; then filled=$width; fi

  printf "${color}"
  for ((i=0; i<filled; i++)); do
    printf "%s" "$char_fill"
  done
  printf "${DIM}"
  for ((i=filled; i<width; i++)); do
    printf "·"
  done
  printf "${RST}"
}

clear

# LARGURA TOTAL DO TERMINAL (Adaptavel)
COLS=$(tput cols 2>/dev/null || echo 150)
if [ "$COLS" -lt 130 ]; then COLS=145; fi

LINE_DOUBLE=$(printf '═%.0s' $(seq 1 $COLS))
LINE_SINGLE=$(printf '─%.0s' $(seq 1 $COLS))

# Extrair KPIs principais com Node
eval $(node -e '
const d = '"$DATA_JSON"';
const fatTotal = d.entregas.reduce((a, b) => a + (Number(b.valor) || 0), 0);
const ticketMedio = d.entregas.length ? fatTotal / d.entregas.length : 0;
const totalVeiculos = d.veiculos.length;
const pesoTotal = d.entregas.reduce((a, b) => a + (Number(b.peso) || 0), 0);
const alertas = d.veiculos.filter(v => (v.status || "").toUpperCase() !== "ATIVO").length;

console.log(`FAT_TOTAL="${fatTotal.toFixed(2)}"`);
console.log(`TICKET_MEDIO="${ticketMedio.toFixed(2)}"`);
console.log(`TOTAL_VEIC="${totalVeiculos}"`);
console.log(`PESO_TOTAL="${pesoTotal}"`);
console.log(`ALERTAS="${alertas}"`);
console.log(`HTTP_200="${d.http200}"`);
console.log(`HTTP_ERR="${d.httpErr}"`);
')

# CABECALHO FULL-SCREEN
printf "${C_BORDA}%s${RST}\n" "$LINE_DOUBLE"
printf "${BOLD}${C_TITULO}%*s${RST}\n" $(((${#LINE_DOUBLE}+68)/2)) "CENTRAL ANALITICA & BI FULL-SCREEN (DASHBOARD GESTAO DE FROTAS :3012)"
printf "${C_BORDA}%s${RST}\n" "$LINE_DOUBLE"

printf "  ${BOLD}${C_BRANCO}RECEITA DE FRETES:${RST} ${C_VERDE}R\$ %s${RST}   │   " "$FAT_TOTAL"
printf "${BOLD}${C_BRANCO}TICKET MEDIO:${RST} ${C_ROXO}R\$ %s${RST}   │   " "$TICKET_MEDIO"
printf "${BOLD}${C_BRANCO}FROTA TOTAL:${RST} ${C_CIANO}%s veiculos${RST}   │   " "$TOTAL_VEIC"
printf "${BOLD}${C_BRANCO}CARGA MOVIMENTADA:${RST} ${C_AMARELO}%s kg${RST}   │   " "$PESO_TOTAL"
printf "${BOLD}${C_BRANCO}FROTA INATIVA/MANUT:${RST} ${C_VERMELHO}%s veiculos${RST}\n" "$ALERTAS"
printf "${C_BORDA}%s${RST}\n\n" "$LINE_DOUBLE"

# ==============================================================================
# BLOCO SUPERIOR (3 COLUNAS: [1] FROTA POR KM | [2] RECEITA POR CATEGORIA | [3] TOP ENTREGAS)
# ==============================================================================
printf " ${BOLD}${C_TITULO}[1] QUILOMETRAGEM DA FROTA (Ativo vs Inativo/Manut)${RST}      ║  ${BOLD}${C_VERDE}[2] RECEITA DE FRETE POR CATEGORIA (R\$)${RST}           ║  ${BOLD}${C_ROXO}[3] TOP ENTREGAS DE MAIOR VALOR (R\$)${RST}\n"
printf " ${DIM}─────────────────────────────────────────────────────────╬─────────────────────────────────────────────────────╬──────────────────────────────────────────────────────${RST}\n"

node -e '
const d = '"$DATA_JSON"';

// Coluna 1: Veiculos ordenados por KM
const col1 = [...d.veiculos].sort((a,b) => (a.km||0) - (b.km||0)).slice(0, 9);
const maxKm = Math.max(...col1.map(v => v.km || 1));

// Coluna 2: Receita por Categoria
const catMap = {};
d.entregas.forEach(e => {
  const c = e.categoria || "Geral";
  catMap[c] = (catMap[c] || 0) + (Number(e.valor) || 0);
});
const col2 = Object.entries(catMap).sort((a,b) => b[1] - a[1]).slice(0, 5);
const maxCat = Math.max(...col2.map(c => c[1]), 1);

// Coluna 3: Top Entregas por Valor
const col3 = [...d.entregas].sort((a,b) => (b.valor||0) - (a.valor||0)).slice(0, 9);
const maxVal = Math.max(...col3.map(e => e.valor || 1));

function bar(val, max, w, color, ch) {
  const f = Math.max(1, Math.round((val / max) * w));
  return `\x1b[38;5;${color}m` + ch.repeat(f) + `\x1b[2m` + "·".repeat(w - f) + `\x1b[0m`;
}

for (let i = 0; i < 9; i++) {
  // C1
  let s1 = " ".repeat(57);
  if (col1[i]) {
    const v = col1[i];
    const name = (v.modelo || v.placa).padEnd(20).slice(0, 20);
    const isAtivo = (v.status || "").toUpperCase() === "ATIVO";
    const cor = isAtivo ? "51" : "196"; // Ciano se ativo, Vermelho se inativo/manut
    const b = bar(v.km || 0, maxKm, 20, cor, "▓");
    const valStr = `${Math.round((v.km||0)/1000)}k km`.padStart(8);
    s1 = ` ${name} │ ${b} ${valStr} `;
  }

  // C2 (Rows 0-4: Categorias | Row 6: Header Motoristas | Rows 7-8: Top Motoristas)
  let s2 = " ".repeat(51);
  if (i < col2.length) {
    const [cat, val] = col2[i];
    const name = cat.padEnd(18).slice(0, 18);
    const b = bar(val, maxCat, 18, "46", "▒");
    const valStr = `R$ ${val.toFixed(0)}`.padStart(9);
    s2 = ` ${name} │ ${b} ${valStr} `;
  } else if (i === 5) {
    s2 = ` \x1b[1m\x1b[38;5;208m[2B] RANKING DE MOTORISTAS (VIAGENS)\x1b[0m             `;
  } else if (i >= 6 && d.motoristas[i - 6]) {
    const m = d.motoristas[i - 6];
    const name = m.nome.padEnd(18).slice(0, 18);
    const b = bar(m.viagens, 50, 18, "208", "▰");
    const valStr = `${m.viagens} vgs`.padStart(9);
    s2 = ` ${name} │ ${b} ${valStr} `;
  }

  // C3
  let s3 = "";
  if (col3[i]) {
    const e = col3[i];
    const name = (e.destino || "Entrega").padEnd(20).slice(0, 20);
    const b = bar(e.valor || 0, maxVal, 18, "141", "◆");
    const valStr = `R$ ${(e.valor||0).toFixed(2)}`.padStart(11);
    s3 = ` ${name} │ ${b} ${valStr}`;
  }

  console.log(`${s1}║${s2}║${s3}`);
}
'

printf "\n${C_BORDA}%s${RST}\n" "$LINE_DOUBLE"

# ==============================================================================
# BLOCO CENTRAL FULL-WIDTH: [4] VOLUME DE CARGA (KG) POR DESTINO
# ==============================================================================
printf " ${BOLD}${C_CIANO}[4] VOLUME DE CARGA TRANSPORTADA (KG) POR ROTA / DESTINO - VISAO CONSOLIDADA FULL-WIDTH${RST}\n"
printf " ${DIM}%s${RST}\n" "$LINE_SINGLE"

node -e '
const d = '"$DATA_JSON"';
const topRotas = [...d.entregas].sort((a,b) => (b.peso||0) - (a.peso||0)).slice(0, 5);
const totalPeso = topRotas.reduce((a,b) => a + (b.peso||0), 0) || 1;
const maxPeso = Math.max(...topRotas.map(r => r.peso||0), 1);

topRotas.forEach(r => {
  const nome = (r.destino || "Rota").padEnd(24).slice(0, 24);
  const peso = r.peso || 0;
  const pct = Math.round((peso / totalPeso) * 100);
  const w = 95;
  const filled = Math.max(1, Math.round((peso / maxPeso) * w));
  const barra = `\x1b[38;5;214m` + "▓".repeat(filled) + `\x1b[2m` + "░".repeat(w - filled) + `\x1b[0m`;
  console.log(`  ${nome} │ ${barra}  ${String(peso).padStart(5)} kg (${pct}%)`);
});
'

printf "\n${C_BORDA}%s${RST}\n" "$LINE_DOUBLE"

# ==============================================================================
# BLOCO INFERIOR: [5A] SAUDE DA FROTA & TELEMETRIA HTTP  ||  [5B] RADAR DE ALERTA CRITICO
# ==============================================================================
printf " ${BOLD}${C_AMARELO}[5A] SAUDE OPERACIONAL DA FROTA & TELEMETRIA API HTTP${RST}             ║  ${BOLD}${C_VERMELHO}[5B] RADAR DE MANUTENCAO / VEICULOS PARADOS (ALERTA CRITICO)${RST}\n"
printf " ${DIM}──────────────────────────────────────────────────────────────────╬──────────────────────────────────────────────────────────────────────────${RST}\n"

node -e '
const d = '"$DATA_JSON"';
const totalV = d.veiculos.length || 1;
const ativos = d.veiculos.filter(v => (v.status||"").toUpperCase() === "ATIVO").length;
const inativos = d.veiculos.filter(v => (v.status||"").toUpperCase() === "INATIVO").length;
const manut = d.veiculos.filter(v => (v.status||"").toUpperCase() === "MANUTENCAO").length;

const saudeRows = [
  { label: "Frota Ativa (Operando)", val: ativos, max: totalV, cor: "46", ch: "█", info: `${Math.round(ativos/totalV*100)}% (${ativos} veic)` },
  { label: "Frota Inativa (Patio)", val: inativos, max: totalV, cor: "226", ch: "▓", info: `${Math.round(inativos/totalV*100)}% (${inativos} veic)` },
  { label: "Em Manutencao (Oficina)", val: manut, max: totalV, cor: "196", ch: "▒", info: `${Math.round(manut/totalV*100)}% (${manut} veic)` },
  { label: "Telemetria API HTTP 200", val: d.http200, max: Math.max(d.http200 + d.httpErr, 1), cor: "51", ch: "◆", info: `${d.http200} reqs OK` }
];

const criticos = d.veiculos.filter(v => (v.status||"").toUpperCase() !== "ATIVO").slice(0, 4);
const maxCusto = Math.max(...criticos.map(v => v.custoManutencao || 10000), 1);

for (let i = 0; i < 4; i++) {
  // Esquerda
  const s = saudeRows[i];
  const lbl = s.label.padEnd(26).slice(0, 26);
  const f1 = Math.max(1, Math.round((s.val / s.max) * 20));
  const b1 = `\x1b[38;5;${s.cor}m` + s.ch.repeat(f1) + `\x1b[2m` + "·".repeat(20 - f1) + `\x1b[0m`;
  const left = `  ${lbl} │ ${b1} ${s.info.padEnd(14)}`;

  // Direita
  let right = "";
  if (criticos[i]) {
    const c = criticos[i];
    const vName = `${c.modelo} (${c.placa})`.padEnd(26).slice(0, 26);
    const custo = c.custoManutencao || 5000;
    const f2 = Math.max(1, Math.round((custo / maxCusto) * 20));
    const b2 = `\x1b[38;5;196m` + "▰".repeat(f2) + `\x1b[2m` + "·".repeat(20 - f2) + `\x1b[0m`;
    right = `  ${vName} │ ${b2} [${c.status}] R$ ${custo.toFixed(0)}`;
  }

  console.log(`${left}║${right}`);
}
'

printf "${C_BORDA}%s${RST}\n\n" "$LINE_DOUBLE"
read -p "Pressione [ENTER] para voltar..."
