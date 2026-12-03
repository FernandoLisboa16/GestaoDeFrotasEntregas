// [FLUXO] Importação das dependências e roteadores da API
const express = require('express');
const routes = require('./src/routes/routes');
const cors = require('cors');
const app = express();

// [TRANSF] Middlewares de parsing JSON e controle de origem (CORS)
app.use(express.json());
app.use(cors());

// [FLUXO] Direcionamento das requisições para o barramento principal /api
app.use('/api', routes);

// [ERRO] Tratamento global para rotas não encontradas (HTTP 404)
app.use((req, res) => {
    res.status(404).json({ erro: 'Rota não encontrada na API.' });
});

// [FLUXO] Inicialização do servidor HTTP na porta 3012
const PORT = 3012;
app.listen(PORT, () => {
    console.log(`Servidor rodando na porta ${PORT}`);
});

