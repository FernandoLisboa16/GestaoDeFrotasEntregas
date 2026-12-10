# 🚚 API de Gestão de Frotas e Entregas

API RESTful desenvolvida em **Node.js** e **Express** para gerenciamento operacional de frotas, permitindo o controle completo (CRUD) de veículos, motoristas, manutenções e rotas de entrega com armazenamento em memória, autenticação **JWT**, validações de payload e pipeline **ETL** para exportação analítica.

---

## 📋 Funcionalidades

- **Veículos:** Cadastro, listagem completa, filtro por status (`ATIVO`, `MANUTENÇÃO`, `INATIVO`), busca por ID, atualização total/parcial e remoção.
- **Motoristas:** Cadastro, listagem completa, filtro por classe de habilitação (`A`, `B`, `C`, `D`, `E`), busca por ID, atualização total/parcial e remoção.
- **Manutenções:** Registro de serviços vinculados a veículos (`idVeiculo`), filtro por status (`EM ESPERA`, `EM PROCESSO`, `CONCLUIDO`) e atualização automática do status do veículo.
- **Rotas / Entregas:** Planejamento de rotas vinculando motoristas e veículos (`idMotorista` e `idVeiculo`), validação de datas e controle de status (`PENDENTE`, `EM ROTA`, `ENTREGUE`, `CANCELADA`).
- **Autenticação JWT:** Geração de token e proteção de rotas via cabeçalho `Authorization: Bearer <token>`.
- **Validações:** Verificação de campos obrigatórios, formatos de placa (padrão antigo ou Mercosul), CNH com 11 dígitos, valores financeiros positivos e regras cronológicas.

---

## 🛠️ Tecnologias Utilizadas

- **Node.js**
- **Express**
- **JSON Web Token (`jsonwebtoken`)**
- **Bash / cURL / jq** (para automação de testes, ETL e dashboard analítico no terminal)

---

## 🚀 Como Executar o Projeto

### Pré-requisitos
- [Node.js](https://nodejs.org) instalado (v18+ recomendado)
- `curl` e `jq` instalados (para execução dos scripts de automação e funções no terminal)

### Instalação e Execução

1. Clone o repositório:
   ```bash
   git clone https://github.com
   cd GestaoDeFrotasEntregas
   ```

2. Instale as dependências:
   ```bash
   npm install
   ```

3. Inicie o servidor (porta padrão `3012`):
   ```bash
   node server.js
   ```
   > **Nota:** Como o banco de dados funciona em memória (`arrays`), reiniciar o servidor limpa todos os registros cadastrados.

---

## 📌 Endpoints da API

**URL Base:** `http://localhost:3012/api`

### 🔐 Autenticação JWT

| Método | Rota | Descrição | Payload / Header Exemplo |
| :--- | :--- | :--- | :--- |
| `POST` | `/auth/login` | Autentica usuário e retorna Token JWT | `{"email": "admin@frotas.com", "senha": "123456"}` |
| `GET` | `/auth/perfil` | Retorna dados do perfil autenticado (rota protegida) | Header: `Authorization: Bearer <seu_token>` |

### 🚗 Veículos

| Método | Rota | Descrição | Payload / Query Exemplo |
| :--- | :--- | :--- | :--- |
| `POST` | `/veiculos` | Cadastra um novo veículo | `{"marca": "Ford", "placa": "ABC1234", "modelo": "Transit", "status": "ATIVO"}` |
| `GET` | `/veiculos` | Lista todos os veículos (aceita filtro `?status=`) | `/veiculos?status=ATIVO` |
| `GET` | `/veiculos/:id` | Busca um veículo pelo ID | `/veiculos/1` |
| `PUT` | `/veiculos/:id` | Substitui todos os dados de um veículo | `{"marca": "Volvo", "placa": "ABC1D23", "modelo": "FH540", "status": "MANUTENÇÃO"}` |
| `PATCH` | `/veiculos/:id` | Atualiza parcialmente um veículo | `{"status": "MANUTENÇÃO"}` |
| `DELETE` | `/veiculos/:id` | Remove um veículo pelo ID | `/veiculos/1` |

### 🧑‍✈️ Motoristas

| Método | Rota | Descrição | Payload / Query Exemplo |
| :--- | :--- | :--- | :--- |
| `POST` | `/motorista` | Cadastra um novo motorista | `{"nome": "Carlos Silva", "cnh": "12345678901", "classe": "D"}` |
| `GET` | `/motorista` | Lista todos os motoristas (aceita filtro `?classe=`) | `/motorista?classe=D` |
| `GET` | `/motorista/:id` | Busca um motorista pelo ID | `/motorista/1` |
| `PUT` | `/motorista/:id` | Substitui todos os dados de um motorista | `{"nome": "Carlos A. Silva", "cnh": "12345678901", "classe": "E"}` |
| `PATCH` | `/motorista/:id` | Atualiza parcialmente um motorista | `{"classe": "C"}` |
| `DELETE` | `/motorista/:id` | Remove um motorista pelo ID | `/motorista/1` |

### 🔧 Manutenções

| Método | Rota | Descrição | Payload / Query Exemplo |
| :--- | :--- | :--- | :--- |
| `POST` | `/manutencoes` | Cadastra manutenção e altera veículo para `MANUTENÇÃO` | `{"idVeiculo": 1, "manutencao": "Troca de óleo", "custo": 450.50}` |
| `GET` | `/manutencoes` | Lista manutenções (aceita filtro `?status=`) | `/manutencoes?status=EM%20ESPERA` |
| `GET` | `/manutencoes/:id` | Busca uma manutenção pelo ID | `/manutencoes/1` |
| `PUT` | `/manutencoes/:id` | Substitui todos os dados de uma manutenção | `{"idVeiculo": 1, "manutencao": "Revisão geral", "custo": 980.00, "status": "CONCLUIDO"}` |
| `PATCH` | `/manutencoes/:id` | Atualiza parcialmente (se `CONCLUIDO`, libera veículo para `ATIVO`) | `{"status": "CONCLUIDO"}` |
| `DELETE` | `/manutencoes/:id` | Remove uma manutenção pelo ID | `/manutencoes/1` |

### 🗺️ Rotas / Entregas

| Método | Rota | Descrição | Payload / Query Exemplo |
| :--- | :--- | :--- | :--- |
| `POST` | `/rotas` | Cadastra uma nova rota de entrega | `{"idMotorista": 1, "idVeiculo": 1, "origem": "Mauá - SP", "destino": "Santos - SP", "dataInicio": "2026-12-10", "dataFim": "2026-12-11"}` |
| `GET` | `/rotas` | Lista todas as rotas (aceita filtro `?status=`) | `/rotas?status=PENDENTE` |
| `GET` | `/rotas/:id` | Busca uma rota pelo ID | `/rotas/1` |
| `PUT` | `/rotas/:id` | Substitui todos os dados de uma rota | `{"idMotorista": 1, "idVeiculo": 1, "origem": "Mauá - SP", "destino": "Porto de Santos", "dataInicio": "2026-12-10", "dataFim": "2026-12-11", "status": "ENTREGUE"}` |
| `PATCH` | `/rotas/:id` | Atualiza parcialmente uma rota | `{"status": "EM ROTA"}` |
| `DELETE` | `/rotas/:id` | Remove uma rota pelo ID | `/rotas/1` |

---

## ⚠️ Regras de Validação e Status HTTP

* **`200 OK` / `201 Created`:** Operação realizada com sucesso.
* **`400 Bad Request`:**
  * Campos obrigatórios ausentes (`marca`, `placa`, `modelo`, `nome`, `cnh`, `classe`, `idVeiculo`, `idMotorista`, `manutencao`, `custo`, `origem`, `destino`, `dataInicio`, `dataFim`).
  * `placa` fora do padrão de **7 caracteres** (`ABC1234` ou `ABC1D23`) ou duplicada.
  * `cnh` com tamanho diferente de **11 dígitos numéricos** ou duplicada.
  * `custo` menor ou igual a zero.
  * `dataFim` anterior à `dataInicio`.
* **`401 Unauthorized` / `403 Forbidden`:** Token JWT ausente, inválido ou expirado nas rotas protegidas.
* **`404 Not Found`:** ID de veículo, motorista, manutenção ou rota não encontrado na memória.

---

## 🧪 Testando via Terminal (Bash / `.bashrc`)

Você pode instalar os atalhos automaticamente rodando `./instalar_atalhos.sh` ou adicionar as funções auxiliares abaixo ao seu `~/.bashrc` para testar os endpoints diretamente pelo terminal:

```bash
export FROTAS_API_URL="http://localhost:3012/api"

buscar() {
    local rota=\$1
    echo ">> GET \({FROTAS_API_URL}\){rota}"
    curl -s -X GET "\({FROTAS_API_URL}\){rota}" | jq .
    echo ""
}

cadastrar() {
    local rota=\$1
    local payload=\$2
    echo ">> POST \({FROTAS_API_URL}\){rota}"
    curl -s -X POST "\({FROTAS_API_URL}\){rota}" \
         -H "Content-Type: application/json" \
         -d "\$payload" | jq .
    echo ""
}

atualizar() {
    local rota=\$1
    local payload=\$2
    echo ">> PATCH \({FROTAS_API_URL}\){rota}"
    curl -s -X PATCH "\({FROTAS_API_URL}\){rota}" \
         -H "Content-Type: application/json" \
         -d "\$payload" | jq .
    echo ""
}

substituir() {
    local rota=\$1
    local payload=\$2
    echo ">> PUT \({FROTAS_API_URL}\){rota}"
    curl -s -X PUT "\({FROTAS_API_URL}\){rota}" \
         -H "Content-Type: application/json" \
         -d "\$payload" | jq .
    echo ""
}

remover() {
    local rota=\$1
    echo ">> DELETE \({FROTAS_API_URL}\){rota}"
    curl -s -X DELETE "\({FROTAS_API_URL}\){rota}" | jq .
    echo ""
}
```

### Exemplos de uso após carregar (`source ~/.bashrc`):

```bash
cadastrar "/veiculos" '{"marca": "Fiat", "placa": "XYZ9876", "modelo": "Fiorino"}'
buscar "/veiculos?status=ATIVO"
atualizar "/veiculos/1" '{"status": "MANUTENÇÃO"}'
remover "/veiculos/1"
```

### Scripts de Automação, ETL e Logs Inclusos:
- `./testar_api.sh`, `./testar_consultaDeManutencoes.sh`, `./testar_consultaDeRotas.sh` e `./testar_jwt.sh` (baterias automatizadas gravadas em `resultado_execucao.log`).
- `./Geradores_Dataset/*.sh` e `./exportar_dataset_total.sh` (pipeline ETL que exporta CSVs e JSON consolidado para `Exportacoes_Dataset/`).
- `./dashboard_frotas.sh` (painel analítico BI no terminal).

---

## 🗺️ Roadmap (Sprint 2 Concluída)

* [x] Implementar CRUD de **Manutenções** vinculadas aos veículos
* [x] Implementar CRUD de **Rotas** vinculando veículos e motoristas
* [x] Implementar autenticação e proteção de rotas com **JWT**
* [x] Criar scripts de automação Bash, logs de execução (`resultado_execucao.log`) e pipeline **ETL**
---

## 📂 Estrutura do Projeto

```text
GestaoDeFrotasEntregas/
├── server.js                          # Inicialização do servidor Express (porta 3012)
├── src/
│   ├── auth/                          # Rotas e lógica de login JWT
│   ├── controllers/                   # Regras de negócio (Veículos, Motoristas, Manutenções, Rotas)
│   ├── middlewares/                   # Validações de payload e verificação de Token JWT
│   └── routes/                        # Mapeamento de endpoints RESTful (/api)
├── Geradores_Dataset/                 # Scripts Bash ETL para geração de CSVs por entidade
├── Exportacoes_Dataset/               # Saída tabular (.csv) e consolidado analítico (.json)
├── testar_api.sh                      # Bateria principal de testes CRUD via cURL + jq
├── testar_consultaDeManutencoes.sh    # Testes dedicados de Manutenções e automação de status
├── testar_consultaDeRotas.sh          # Testes dedicados de Rotas e validação de datas
├── testar_jwt.sh                      # Testes de autenticação e bloqueio sem token (401/403)
├── exportar_dataset_total.sh          # Consolidador geral de dados da API e CSVs
├── dashboard_frotas.sh                # Painel analítico BI interativo no terminal
└── resultado_execucao.log             # Log oficial da execução completa dos testes
```

### 🔍 Observabilidade e Padrão de Logs
Os códigos-fonte e scripts de automação estão instrumentados com tags semânticas para leitura rápida e auditoria no Vim (`~/.vimrc`):
- **`[FLUXO]`**: Entradas de dados, rotas e requisições HTTP.
- **`[TRANSF]`**: Regras de negócio, filtros (`query params`), normalizações e conversões ETL (`jq`).
- **`[ERRO]`**: Validações críticas e tratamentos de exceções (`400`, `401`, `403`, `404`).
