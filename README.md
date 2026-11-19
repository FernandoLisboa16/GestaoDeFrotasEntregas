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
