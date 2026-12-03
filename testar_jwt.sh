#!/bin/bash

API="http://localhost:3012/api/auth"
CYAN="\e[38;5;51m"
GREEN="\e[38;5;46m"
RED="\e[38;5;196m"
YELLOW="\e[38;5;226m"
BOLD="\e[1m"
RST="\e[0m"

echo -e "${BOLD}${CYAN}=================================================================${RST}"
echo -e "${BOLD}${CYAN}        TESTE DE AUTENTICACAO & SEGURANCA JWT - FROTAS           ${RST}"
echo -e "${BOLD}${CYAN}=================================================================${RST}\n"

echo -e "${YELLOW}[1] Tentando acessar rota protegida /perfil SEM token...${RST}"
RESP_SEM_TOKEN=$(curl -s -w "\nHTTP_CODE:%{http_code}" "$API/perfil")
echo -e "${RED}$RESP_SEM_TOKEN${RST}\n"

echo -e "${YELLOW}[2] Realizando Login (admin@frotas.com) para gerar Token JWT...${RST}"
LOGIN_RESP=$(curl -s -X POST "$API/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@frotas.com","senha":"123456"}')

echo -e "${GREEN}$LOGIN_RESP${RST}\n"

TOKEN=$(echo "$LOGIN_RESP" | node -e '
  let d = "";
  process.stdin.on("data", c => d += c);
  process.stdin.on("end", () => {
    try { console.log(JSON.parse(d).token || ""); } catch { console.log(""); }
  });
')

if [ -z "$TOKEN" ]; then
  echo -e "${RED}Falha ao obter token. Verifique se o servidor Node (node server.js) esta rodando na porta 3012.${RST}"
  exit 1
fi

echo -e "${BOLD}${CYAN}[3] Token JWT Gerado:${RST}"
echo -e "${YELLOW}${TOKEN:0:65}...${RST}\n"

echo -e "${YELLOW}[4] Acessando rota protegida /perfil COM Header Authorization: Bearer...${RST}"
RESP_COM_TOKEN=$(curl -s -w "\nHTTP_CODE:%{http_code}" "$API/perfil" \
  -H "Authorization: Bearer $TOKEN")
echo -e "${GREEN}$RESP_COM_TOKEN${RST}\n"
