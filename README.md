Aqui está um modelo completo e estruturado de `README.md` pronto para colar no repositório do seu projeto no GitHub. Ele documenta a API REST de gerenciamento de frotas, os endpoints, as regras de validação e as funções auxiliares em Bash para testes via terminal.

```markdown
# 🚚 API de Gestão de Frotas

API RESTful desenvolvida em **Node.js** e **Express** para gerenciamento de frotas, permitindo o controle completo (CRUD) de veículos e motoristas com armazenamento em memória e validações de payload.

---

## 📋 Funcionalidades

- **Veículos:** Cadastro, listagem completa, filtro por status (`ATIVO`, `MANUTENCAO`, etc.), busca por ID, atualização de dados e remoção.
- **Motoristas:** Cadastro, listagem completa, filtro por classe de habilitação (`A`, `B`, `C`, `D`, `E`), busca por ID, atualização de dados e remoção.
- **Validações:** Verificação de campos obrigatórios e regras de formato (7 caracteres para placa de veículo e 11 dígitos para CNH).

---

## 🛠️ Tecnologias Utilizadas

- **Node.js**
- **Express**
- **Bash / cURL / jq** (para automação de testes via linha de comando)

---

## 🚀 Como Executar o Projeto

### Pré-requisitos
- [Node.js](https://nodejs.org/) instalado (v18+ recomendado)
- `curl` e `jq` instalados (opcional, para uso das funções de teste no terminal)

### Instalação e Execução

1. Clone o repositório:
   ```bash
   git clone [https://github.com/seu-usuario/nome-do-repositorio.git](https://github.com/seu-usuario/nome-do-repositorio.git)
   cd nome-do-repositorio

```

2. Instale as dependências:
```bash
npm install

```


3. Inicie o servidor (porta padrão `3012`):
```bash
node index.js

```


> **Nota:** Como o banco de dados funciona em memória (`arrays`), reiniciar o servidor limpa todos os registros cadastrados.



---

## 📌 Endpoints da API

**URL Base:** `http://localhost:3012/api`

### 🚗 Veículos

| Método | Rota | Descrição | Payload / Query Exemplo |
| --- | --- | --- | --- |
| `POST` | `/veiculos` | Cadastra um novo veículo | `{"marca": "Ford", "placa": "ABC1234", "modelo": "Transit", "status": "ATIVO"}` |
| `GET` | `/veiculos` | Lista todos os veículos (aceita filtro `?status=`) | `/veiculos?status=ATIVO` |
| `GET` | `/veiculos/:id` | Busca um veículo pelo ID | `/veiculos/1` |
| `PUT` | `/veiculos/:id` | Atualiza dados de um veículo | `{"status": "MANUTENCAO"}` |
| `DELETE` | `/veiculos/:id` | Remove um veículo pelo ID | `/veiculos/1` |

### 🧑‍✈️ Motoristas

| Método | Rota | Descrição | Payload / Query Exemplo |
| --- | --- | --- | --- |
| `POST` | `/motoristas` | Cadastra um novo motorista | `{"nome": "Carlos Silva", "cnh": "12345678901", "classe": "D"}` |
| `GET` | `/motoristas` | Lista todos os motoristas (aceita filtro `?classe=`) | `/motoristas?classe=D` |
| `GET` | `/motoristas/:id` | Busca um motorista pelo ID | `/motoristas/1` |
| `PUT` | `/motoristas/:id` | Atualiza dados de um motorista | `{"classe": "C"}` |
| `DELETE` | `/motoristas/:id` | Remove um motorista pelo ID | `/motoristas/1` |

---

## ⚠️ Regras de Validação e Status HTTP

* **`200 OK` / `201 Created`:** Operação realizada com sucesso.
* **`400 Bad Request`:**
* Campos obrigatórios ausentes (`marca`, `placa`, `modelo` ou `nome`, `cnh`, `classe`).
* `placa` com tamanho diferente de **7 caracteres**.
* `cnh` com tamanho diferente de **11 dígitos**.


* **`404 Not Found`:** ID de veículo ou motorista não encontrado na memória.

---

## 🧪 Testando via Terminal (Bash / `.bashrc`)

Você pode adicionar as funções auxiliares abaixo ao seu `~/.bashrc` para testar os endpoints diretamente pelo terminal:

```bash
export FROTAS_API_URL="http://localhost:3012/api"

buscar() {
    local rota=$1
    echo ">> GET ${FROTAS_API_URL}${rota}"
    curl -s -X GET "${FROTAS_API_URL}${rota}" | jq
    echo ""
}

cadastrar() {
    local rota=$1
    local payload=$2
    echo ">> POST ${FROTAS_API_URL}${rota}"
    curl -s -X POST "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq
    echo ""
}

substituir() {
    local rota=$1
    local payload=$2
    echo ">> PUT ${FROTAS_API_URL}${rota}"
    curl -s -X PUT "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq
    echo ""
}

remover() {
    local rota=$1
    echo ">> DELETE ${FROTAS_API_URL}${rota}"
    curl -s -X DELETE "${FROTAS_API_URL}${rota}" | jq
    echo ""
}

```

### Exemplos de uso após carregar (`source ~/.bashrc`):

```bash
cadastrar "/veiculos" '{"marca": "Fiat", "placa": "XYZ9876", "modelo": "Fiorino"}'
buscar "/veiculos?status=ATIVO"
substituir "/veiculos/1" '{"status": "MANUTENCAO"}'
remover "/veiculos/1"

```

---

## 🗺️ Próximos Passos (Roadmap)

* [ ] Implementar CRUD de **Manutenções** vinculadas aos veículos
* [ ] Implementar CRUD de **Rotas** vinculando veículos e motoristas
* [ ] Adicionar persistência de dados com banco relacional ou NoSQL

```

<ElicitationsGroup message="Deseja personalizar mais algum detalhe para o repositório?">
  <Elicitation label="Adicionar estrutura de pastas e arquivo package.json" query="Gere a árvore de diretórios do projeto e um arquivo package.json padrão para incluir no repositório."/>
  <Elicitation label="Implementar os CRUDs de Manutenções e Rotas" query="Escreva os métodos de controller para manutenções e rotas seguindo o mesmo padrão do projeto."/>
</ElicitationsGroup>

```
