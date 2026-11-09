// Bancos de dados em memória
let veiculos = [];
let motorista = [];
let manutencoes = [];
let rotas = [];
let idVeiculoCounter = 1;
let cnpj = [];
let idMotoristaCounter = 1;
let nome = [];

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
    // Cadastro de Motorista (POST) com validação de payloac
    criarMotorista(req, res) {
        const { nome, cnpj, classe } = req.body;

        if (!nome || !cnpj || !classe) {
            return res.status(400).json({ erro: 'Nome, CNPJ e classe são obrigatórios.' });
        }
        if (cnpj.length !== 12) {
            return res.status(400).json({ erro: 'O CNPJ deve conter exatamente 12 numeros.' });
        }

        const novoMotorista = {
            idMotorista: idMotoristaCounter++,
            nome,
            cnpj,
            classe: classe || 'A' // Default
        };

        motorista.push(novoMotorista);
        return res.status(201).json(novoMotorista);
    },
    // Consulta de Veículos (GET) com Query Parameters[cite: 1]
    listarVeiculos(req, res) {
        const { status } = req.query;
        if (status) {
            const filtrados = veiculos.filter(v => v.status === status.toUpperCase());
            return res.status(200).json(filtrados);
        }
        return res.status(200).json(veiculos);
    },
   // Consulta de Motoristas (GET) com Query Parameters[cite: 1]
   listarMotorista(req, res) {
        const { status } = req.query;
        if (status) {
            const filtrados = motorista.filter(v => v.classe === classe.toUpperCase());
            return res.status(200).json(filtrados);
        }
        return res.status(200).json(motorista);
    }
};
