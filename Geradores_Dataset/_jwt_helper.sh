#!/bin/bash
API_BASE="http://localhost:3012"

obter_token_jwt() {
  LOGIN_RESP=$(curl -s -X POST "$API_BASE/api/auth/login" \
    -H "Content-Type: application/json" \
    -d '{"email":"admin@frotas.com","senha":"123456"}')

  TOKEN=$(echo "$LOGIN_RESP" | node -e '
    let d="";
    process.stdin.on("data", c => d += c);
    process.stdin.on("end", () => {
      try { console.log(JSON.parse(d).token || ""); } catch { console.log(""); }
    });
  ')
  echo "$TOKEN"
}
