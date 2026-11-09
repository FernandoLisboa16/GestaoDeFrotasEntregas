// Bancos de dados em memória
let veiculos = [];
let motoristas = [];
let manutencoes = [];
let rotas = [];
let idVeiculoCounter = 1;

module.exports = {
    // Cadastro de Veículo (POST) com validação de payload
    criarVeiculo(req, res) {
        const { marca, placa, modelo, status } = req.body;
        
        if (!marca || !placa || !modelo) {
            return res.status(400).json({ erro: 'Marca, placa e modelo são obrigatórios.' });
        }
        if (placa.length !== 7) {
            return res.status(400).json({ erro: 'A placa deve conter exatamente 7 caracteres.' });
        }

        const novoVeiculo = {
            idVeiculo: idVeiculoCounter++,
            marca,
            placa,
            modelo,
            status: status || 'ATIVO' // Default
        };

        veiculos.push(novoVeiculo);
        return res.status(201).json(novoVeiculo);
    },
    // Consulta de Veículos (GET) com Query Parameters[cite: 1]
    listarVeiculos(req, res) {
        const { status } = req.query;
        if (status) {
            const filtrados = veiculos.filter(v => v.status === status.toUpperCase());
            return res.status(200).json(filtrados);
        }
        return res.status(200).json(veiculos);
    }
};
