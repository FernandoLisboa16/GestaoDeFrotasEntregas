// Bancos de dados em memória
let veiculos = [];
let motorista = [];
let manutencoes = [];
let rotas = [];

let idVeiculoCounter = 1;
let idMotoristaCounter = 1;

let cnh = [];
let nome = [];

module.exports = {

    // ==========================================
    // CRUD VEÍCULOS
    // ==========================================

    // CREATE: Cadastro de Veículo (POST) com validação de payload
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
            status: status ? status.toUpperCase() : 'ATIVO' // Default em maiúsculo
        };

        veiculos.push(novoVeiculo);
        return res.status(201).json(novoVeiculo);
    },

    // READ: Consulta de Veículos (GET) com Query Parameters
    listarVeiculos(req, res) {
        const { status } = req.query;
        if (status) {
            const filtrados = veiculos.filter(v => v.status === status.toUpperCase());
            return res.status(200).json(filtrados);
        }
        return res.status(200).json(veiculos);
    },

    // READ: Consulta de um Veículo específico por ID (GET)
    buscarVeiculoPorId(req, res) {
        const id = parseInt(req.params.id, 10);
        const veiculo = veiculos.find(v => v.idVeiculo === id);

        if (!veiculo) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

        return res.status(200).json(veiculo);
    },

    // UPDATE: Atualização de Veículo (PUT)
    atualizarVeiculo(req, res) {
        const id = parseInt(req.params.id, 10);
        const { marca, placa, modelo, status } = req.body;

        const index = veiculos.findIndex(v => v.idVeiculo === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

        // Atualiza apenas os campos fornecidos no payload
        if (marca) veiculos[index].marca = marca;
        if (placa) {
            if (placa.length !== 7) {
                return res.status(400).json({ erro: 'A placa deve conter exatamente 7 caracteres.' });
            }
            veiculos[index].placa = placa;
        }
        if (modelo) veiculos[index].modelo = modelo;
        if (status) veiculos[index].status = status.toUpperCase();

        return res.status(200).json(veiculos[index]);
    },

    // DELETE: Exclusão de Veículo (DELETE)
    deletarVeiculo(req, res) {
        const id = parseInt(req.params.id, 10);
        const index = veiculos.findIndex(v => v.idVeiculo === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

        const veiculoRemovido = veiculos.splice(index, 1);
        return res.status(200).json({ mensagem: 'Veículo removido com sucesso.', veiculo: veiculoRemovido[0] });
    },


    // ==========================================
    // CRUD MOTORISTAS
    // ==========================================

    // CREATE: Cadastro de Motorista (POST) com validação de payload
    criarMotorista(req, res) {
        const { nome, cnh, classe } = req.body;

        if (!nome || !cnh || !classe) {
            return res.status(400).json({ erro: 'Nome, CNH e classe são obrigatórios.' });
        }
        if (cnh.length !== 11) {
            return res.status(400).json({ erro: 'A CNH deve conter exatamente 11 números.' }); // Ajustado texto para 11
        }

        const novoMotorista = {
            idMotorista: idMotoristaCounter++,
            nome,
            cnh,
            classe: classe ? classe.toUpperCase() : 'A' // Default em maiúsculo
        };

        motorista.push(novoMotorista);
        return res.status(201).json(novoMotorista);
    },

    // READ: Consulta de Motoristas (GET) com Query Parameters
    listarMotorista(req, res) {
        const { classe } = req.query; // Corrigido de 'status' para 'classe' para corresponder ao filtro abaixo
        if (classe) {
            const filtrados = motorista.filter(m => m.classe === classe.toUpperCase());
            return res.status(200).json(filtrados);
        }
        return res.status(200).json(motorista);
    },

    // READ: Consulta de um Motorista específico por ID (GET)
    buscarMotoristaPorId(req, res) {
        const id = parseInt(req.params.id, 10);
        const mot = motorista.find(m => m.idMotorista === id);

        if (!mot) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }

        return res.status(200).json(mot);
    },

    // UPDATE: Atualização de Motorista (PUT)
    atualizarMotorista(req, res) {
        const id = parseInt(req.params.id, 10);
        const { nome, cnh, classe } = req.body;

        const index = motorista.findIndex(m => m.idMotorista === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }

        // Atualiza apenas os campos fornecidos no payload
        if (nome) motorista[index].nome = nome;
        if (cnh) {
            if (cnh.length !== 11) {
                return res.status(400).json({ erro: 'A CNH deve conter exatamente 11 números.' });
            }
            motorista[index].cnh = cnh;
        }
        if (classe) motorista[index].classe = classe.toUpperCase();

        return res.status(200).json(motorista[index]);
    },

    // DELETE: Exclusão de Motorista (DELETE)
    deletarMotorista(req, res) {
        const id = parseInt(req.params.id, 10);
        const index = motorista.findIndex(m => m.idMotorista === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }

        const motoristaRemovido = motorista.splice(index, 1);
        return res.status(200).json({ mensagem: 'Motorista removido com sucesso.', motorista: motoristaRemovido[0] });
    }
};
