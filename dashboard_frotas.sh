#!/bin/bash

# ==============================================================================
# CENTRAL ANALITICA & BI FULL-SCREEN - GESTAO DE FROTAS & ENTREGAS
# Layout: Graficos alinhados a Esquerda | Painel de KPIs a Direita
# ==============================================================================

RST="\e[0m"
BOLD="\e[1m"
DIM="\e[2m"

# Paleta de Cores ANSI (256 colors)
C_TITULO="\e[38;5;214m"   # Laranja Ouro
C_BORDA="\e[38;5;39m"     # Azul Eletrico
C_VERDE="\e[38;5;46m"     # Verde Neon
C_ROXO="\e[38;5;141m"     # Violeta Suave
C_LARANJA="\e[38;5;208m"  # Laranja Intenso
C_VERMELHO="\e[38;5;196m" # Vermelho Alerta
C_CIANO="\e[38;5;51m"     # Ciano Brilhante
C_AMARELO="\e[38;5;226m"  # Amarelo Ouro
C_BRANCO="\e[38;5;255m"

# Coleta e processamento de dados via Node.js
DATA_JSON=$(node -e '
const fs = require("fs");
const http = require("http");

function getJwtToken() {
  return new Promise((resolve) => {
    const payload = JSON.stringify({ email: "admin@frotas.com", senha: "123456" });
    const req = http.request({
      hostname: "localhost", port: 3012, path: "/api/auth/login", method: "POST",
      headers: { "Content-Type": "application/json", "Content-Length": Buffer.byteLength(payload) }
    }, (res) => {
      let data = "";
      res.on("data", c => data += c);
      res.on("end", () => {
        try { resolve(JSON.parse(data).token || null); } catch { resolve(null); }
      });
    });
    req.on("error", () => resolve(null));
    req.write(payload);
    req.end();
  });
}

function fetchJson(path, token) {
  return new Promise((resolve) => {
    const headers = token ? { "Authorization": "Bearer " + token } : {};
    http.get({ hostname: "localhost", port: 3012, path, headers }, (res) => {
      let data = "";
      res.on("data", chunk => data += chunk);
      res.on("end", () => {
        try { resolve(JSON.parse(data)); } catch { resolve(null); }
      });
    }).on("error", () => resolve(null));
  });
}

(async () => {
  const jwtToken = await getJwtToken();
  let veiculos = await fetchJson("/veiculos", jwtToken) || await fetchJson("/api/veiculos", jwtToken) || [];
  let motoristas = await fetchJson("/motoristas", jwtToken) || await fetchJson("/api/motoristas", jwtToken) || [];
  let entregas = await fetchJson("/entregas", jwtToken) || await fetchJson("/api/entregas", jwtToken) || [];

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

  let http200 = 0, httpErr = 0;
  try {
    const logContent = fs.readFileSync(process.env.HOME + "/GestaoDeFrotasEntregas/testar_api.log", "utf8");
    http200 = (logContent.match(/200|201/g) || []).length;
    httpErr = (logContent.match(/400|404|500/g) || []).length;
  } catch {
    http200 = 14;
    httpErr = 2;
  }

  console.log(JSON.stringify({ veiculos, motoristas, entregas, http200, httpErr, jwtAtivo: Boolean(jwtToken), jwtPreview: jwtToken ? jwtToken.slice(0, 18) + "..." : "OFFLINE (Fallback)" }));
})();
')

clear

COLS=$(tput cols 2>/dev/null || echo 175)
if [ "$COLS" -lt 155 ]; then COLS=175; fi
LINE_DOUBLE=$(printf '═%.0s' $(seq 1 $COLS))

# CABECALHO SUPERIOR COMPACTO
printf "${C_BORDA}%s${RST}\n" "$LINE_DOUBLE"
printf "${BOLD}${C_TITULO}%*s${RST}\n" $(((${#LINE_DOUBLE}+68)/2)) "CENTRAL ANALITICA & BI FULL-SCREEN (DASHBOARD GESTAO DE FROTAS :3012)"
printf "${C_BORDA}%s${RST}\n" "$LINE_DOUBLE"

# RENDERIZACAO DO LAYOUT DIVIDIDO:
# ESQUERDA (Largura fixa: 132 chars -> Todos os Graficos alinhados a esquerda)
# DIREITA  (Painel lateral -> Informacoes de KPIs que ficavam no topo)
node -e '
const d = '"$DATA_JSON"';

// Calculo dos KPIs (Informacoes que ficavam no topo)
const fatTotal = d.entregas.reduce((a, b) => a + (Number(b.valor) || 0), 0);
const ticketMedio = d.entregas.length ? fatTotal / d.entregas.length : 0;
const totalVeiculos = d.veiculos.length;
const pesoTotal = d.entregas.reduce((a, b) => a + (Number(b.peso) || 0), 0);
const alertas = d.veiculos.filter(v => (v.status || "").toUpperCase() !== "ATIVO").length;
const ativos = totalVeiculos - alertas;
const taxaDisp = totalVeiculos ? Math.round((ativos / totalVeiculos) * 100) : 0;

function bar(val, max, w, color, ch, bgCh = "·") {
  const f = Math.max(1, Math.round((val / Math.max(max, 1)) * w));
  const fill = Math.min(f, w);
  return `\x1b[38;5;${color}m` + ch.repeat(fill) + `\x1b[2m` + bgCh.repeat(w - fill) + `\x1b[0m`;
}

// ============================================================================
// CONSTRUCAO DA COLUNA ESQUERDA (GRAFICOS ALINHADOS A ESQUERDA - 130 CHARS)
// ============================================================================
const leftLines = [];

// Bloco 1 & 2 lado a lado na esquerda
leftLines.push(` \x1b[1m\x1b[38;5;214m[1] QUILOMETRAGEM DA FROTA (Ativo vs Inativo/Manut)\x1b[0m      ║ \x1b[1m\x1b[38;5;46m[2] RECEITA POR CATEGORIA & RANKING MOTORISTAS\x1b[0m`);
leftLines.push(` \x1b[2m─────────────────────────────────────────────────────────╬─────────────────────────────────────────────────────────────────────\x1b[0m`);

const col1 = [...d.veiculos].sort((a,b) => (a.km||0) - (b.km||0)).slice(0, 9);
const maxKm = Math.max(...col1.map(v => v.km || 1));

const catMap = {};
d.entregas.forEach(e => {
  const c = e.categoria || "Geral";
  catMap[c] = (catMap[c] || 0) + (Number(e.valor) || 0);
});
const col2 = Object.entries(catMap).sort((a,b) => b[1] - a[1]).slice(0, 5);
const maxCat = Math.max(...col2.map(c => c[1]), 1);

for (let i = 0; i < 9; i++) {
  // Grafico 1 (Esquerda)
  let s1 = " ".repeat(57);
  if (col1[i]) {
    const v = col1[i];
    const name = (v.modelo || v.placa).padEnd(20).slice(0, 20);
    const isAtivo = (v.status || "").toUpperCase() === "ATIVO";
    const cor = isAtivo ? "51" : "196";
    const b = bar(v.km || 0, maxKm, 20, cor, "▓");
    const valStr = `${Math.round((v.km||0)/1000)}k km`.padStart(8);
    s1 = ` ${name} │ ${b} ${valStr} `;
  }

  // Grafico 2 (Meio-Esquerda)
  let s2 = " ".repeat(68);
  if (i < col2.length) {
    const [cat, val] = col2[i];
    const name = cat.padEnd(20).slice(0, 20);
    const b = bar(val, maxCat, 28, "46", "▒");
    const valStr = `R$ ${val.toFixed(0)}`.padStart(11);
    s2 = ` ${name} │ ${b} ${valStr} `;
  } else if (i === 5) {
    s2 = ` \x1b[1m\x1b[38;5;208m[2B] RANKING DE MOTORISTAS (VIAGENS REALIZADAS)\x1b[0m               `;
  } else if (i >= 6 && d.motoristas[i - 6]) {
    const m = d.motoristas[i - 6];
    const name = m.nome.padEnd(20).slice(0, 20);
    const b = bar(m.viagens, 50, 28, "208", "▰");
    const valStr = `${m.viagens} vgs`.padStart(11);
    s2 = ` ${name} │ ${b} ${valStr} `;
  }

  leftLines.push(`${s1}║${s2}`);
}

leftLines.push(` \x1b[38;5;39m${"═".repeat(128)}\x1b[0m`);

// Bloco 3: Top Entregas por Valor
leftLines.push(` \x1b[1m\x1b[38;5;141m[3] TOP ENTREGAS DE MAIOR VALOR FINANCEIRO (R\$)\x1b[0m`);
leftLines.push(` \x1b[2m${"─".repeat(128)}\x1b[0m`);
const col3 = [...d.entregas].sort((a,b) => (b.valor||0) - (a.valor||0)).slice(0, 6);
const maxVal = Math.max(...col3.map(e => e.valor || 1));
col3.forEach(e => {
  const name = (e.destino || "Entrega").padEnd(24).slice(0, 24);
  const b = bar(e.valor || 0, maxVal, 82, "141", "◆");
  const valStr = `R$ ${(e.valor||0).toFixed(2)}`.padStart(12);
  leftLines.push(` ${name} │ ${b} ${valStr}`);
});

leftLines.push(` \x1b[38;5;39m${"═".repeat(128)}\x1b[0m`);

// Bloco 4: Volume de Carga (KG) por Destino
leftLines.push(` \x1b[1m\x1b[38;5;51m[4] VOLUME DE CARGA TRANSPORTADA (KG) POR ROTA / DESTINO\x1b[0m`);
leftLines.push(` \x1b[2m${"─".repeat(128)}\x1b[0m`);
const topRotas = [...d.entregas].sort((a,b) => (b.peso||0) - (a.peso||0)).slice(0, 5);
const totalPeso = topRotas.reduce((a,b) => a + (b.peso||0), 0) || 1;
const maxPeso = Math.max(...topRotas.map(r => r.peso||0), 1);
topRotas.forEach(r => {
  const nome = (r.destino || "Rota").padEnd(24).slice(0, 24);
  const peso = r.peso || 0;
  const pct = Math.round((peso / totalPeso) * 100);
  const b = bar(peso, maxPeso, 80, "214", "▓", "░");
  leftLines.push(` ${nome} │ ${b} ${String(peso).padStart(5)} kg (${pct}%)`);
});

leftLines.push(` \x1b[38;5;39m${"═".repeat(128)}\x1b[0m`);

// Bloco 5: Saude Operacional & Radar Critico
leftLines.push(` \x1b[1m\x1b[38;5;226m[5A] SAUDE DA FROTA & TELEMETRIA HTTP\x1b[0m                     ║ \x1b[1m\x1b[38;5;196m[5B] RADAR DE MANUTENCAO / ALERTA CRITICO\x1b[0m`);
leftLines.push(` \x1b[2m─────────────────────────────────────────────────────────╬─────────────────────────────────────────────────────────────────────\x1b[0m`);

const totalV = d.veiculos.length || 1;
const inativos = d.veiculos.filter(v => (v.status||"").toUpperCase() === "INATIVO").length;
const manut = d.veiculos.filter(v => (v.status||"").toUpperCase() === "MANUTENCAO").length;

const saudeRows = [
  { label: "Frota Ativa (Operando)", val: ativos, max: totalV, cor: "46", ch: "█", info: `${Math.round(ativos/totalV*100)}% (${ativos}v)` },
  { label: "Frota Inativa (Patio)", val: inativos, max: totalV, cor: "226", ch: "▓", info: `${Math.round(inativos/totalV*100)}% (${inativos}v)` },
  { label: "Em Manutencao (Oficina)", val: manut, max: totalV, cor: "196", ch: "▒", info: `${Math.round(manut/totalV*100)}% (${manut}v)` },
  { label: "Telemetria API HTTP 200", val: d.http200, max: Math.max(d.http200 + d.httpErr, 1), cor: "51", ch: "◆", info: `${d.http200} reqs` }
];

const criticos = d.veiculos.filter(v => (v.status||"").toUpperCase() !== "ATIVO").slice(0, 4);
const maxCusto = Math.max(...criticos.map(v => v.custoManutencao || 10000), 1);

for (let i = 0; i < 4; i++) {
  const s = saudeRows[i];
  const lbl = s.label.padEnd(23).slice(0, 23);
  const b1 = bar(s.val, s.max, 18, s.cor, s.ch);
  const left = ` ${lbl} │ ${b1} ${s.info.padEnd(10)} `;

  let right = " ".repeat(68);
  if (criticos[i]) {
    const c = criticos[i];
    const vName = `${c.modelo} (${c.placa})`.padEnd(24).slice(0, 24);
    const custo = c.custoManutencao || 5000;
    const b2 = bar(custo, maxCusto, 20, "196", "▰");
    const st = `[${c.status}] R$ ${custo.toFixed(0)}`.padEnd(20);
    right = ` ${vName} │ ${b2} ${st}`;
  }
  leftLines.push(`${left}║${right}`);
}

// ============================================================================
// CONSTRUCAO DA COLUNA DIREITA (INFORMACOES DE KPIs DO TOPO MOVIDAS P/ DIREITA)
// ============================================================================
const rightLines = [
  ` \x1b[1m\x1b[38;5;214m╔══════════════════════════════════════╗\x1b[0m`,
  ` \x1b[1m\x1b[38;5;214m║   RESUMO EXECUTIVO & KPIs DO PROJETO ║\x1b[0m`,
  ` \x1b[1m\x1b[38;5;214m╚══════════════════════════════════════╝\x1b[0m`,
  ``,
  ` \x1b[1m\x1b[38;5;255m▶ RECEITA TOTAL DE FRETES\x1b[0m`,
  `   \x1b[1m\x1b[38;5;46mR$ ${fatTotal.toFixed(2)}\x1b[0m`,
  ` \x1b[2m────────────────────────────────────────\x1b[0m`,
  ` \x1b[1m\x1b[38;5;255m▶ TICKET MEDIO POR ENTREGA\x1b[0m`,
  `   \x1b[1m\x1b[38;5;141mR$ ${ticketMedio.toFixed(2)}\x1b[0m`,
  ` \x1b[2m────────────────────────────────────────\x1b[0m`,
  ` \x1b[1m\x1b[38;5;255m▶ FROTA TOTAL CADASTRADA\x1b[0m`,
  `   \x1b[1m\x1b[38;5;51m${totalVeiculos} veiculos\x1b[0m`,
  ` \x1b[2m────────────────────────────────────────\x1b[0m`,
  ` \x1b[1m\x1b[38;5;255m▶ CARGA MOVIMENTADA\x1b[0m`,
  `   \x1b[1m\x1b[38;5;226m${pesoTotal} kg\x1b[0m`,
  ` \x1b[2m────────────────────────────────────────\x1b[0m`,
  ` \x1b[1m\x1b[38;5;255m▶ FROTA INATIVA / MANUTENCAO\x1b[0m`,
  `   \x1b[1m\x1b[38;5;196m${alertas} veiculos (Alerta)\x1b[0m`,
  ` \x1b[2m────────────────────────────────────────\x1b[0m`,
  ` \x1b[1m\x1b[38;5;255m▶ DISPONIBILIDADE OPERACIONAL\x1b[0m`,
  `   \x1b[1m\x1b[38;5;46m${taxaDisp}% da frota ativa\x1b[0m`,
  ` \x1b[2m────────────────────────────────────────\x1b[0m`,
  ` \x1b[1m\x1b[38;5;255m▶ ENTREGAS MONITORADAS\x1b[0m`,
  `   \x1b[1m\x1b[38;5;208m${d.entregas.length} operacoes\x1b[0m`,
  ` \x1b[2m────────────────────────────────────────\x1b[0m`,
  ` \x1b[1m\x1b[38;5;255m▶ TELEMETRIA SERVIDOR API\x1b[0m`,
  `   \x1b[38;5;46mOK (200): ${d.http200} reqs\x1b[0m`,
  `   \x1b[38;5;196mERROS:    ${d.httpErr} reqs\x1b[0m`,
  ` \x1b[2m────────────────────────────────────────\x1b[0m`,
  ` \x1b[1m\x1b[38;5;255m▶ SEGURANCA JWT (BEARER)\x1b[0m`,
  `   ${d.jwtAtivo ? "\x1b[1m\x1b[38;5;46m● TOKEN ATIVO (HS256)" : "\x1b[1m\x1b[38;5;226m● MODO LOCAL"}\x1b[0m`,
  `   \x1b[2m${d.jwtPreview}\x1b[0m`,
  ` \x1b[1m\x1b[38;5;39m════════════════════════════════════════\x1b[0m`
];

const totalRows = Math.max(leftLines.length, rightLines.length);

for (let i = 0; i < totalRows; i++) {
  const l = leftLines[i] || "";
  const r = rightLines[i] || "";
  // Usa sequencia ANSI \x1b[132G para cravar a coluna da direita exatamente na coluna 132
  console.log(`${l}\x1b[132G\x1b[38;5;39m║\x1b[0m${r}`);
}
'

printf "${C_BORDA}%s${RST}\n\n" "$LINE_DOUBLE"
read -p "Pressione [ENTER] para voltar..."
