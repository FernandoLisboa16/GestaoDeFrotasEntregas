// Bancos de dados em memória
let veiculos = [];
let motorista = [];
let manutencoes = [];
let rotas = [];

let idVeiculoCounter = 1;
let idMotoristaCounter = 1;

module.exports = {

    // CRUD VEÍCULOS
    criarVeiculo(req, res) {
        const { marca, placa, modelo, status } = req.body || {};

        if (!marca || !String(marca).trim() || !placa || !String(placa).trim() || !modelo || !String(modelo).trim()) {
            return res.status(400).json({ erro: 'Marca, placa e modelo são obrigatórios.' });
        }

        if (/\d/.test(String(marca))) {
            return res.status(400).json({ erro: 'A marca do veículo não pode conter números.' });
        }

        const placaFormatada = String(placa).trim().toUpperCase();
        if (placaFormatada.length !== 7) {
            return res.status(400).json({ erro: 'A placa deve conter exatamente 7 caracteres.' });
        }

	const regexPlaca = /^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$/;
        if (!regexPlaca.test(placaFormatada)) {
            return res.status(400).json({ erro: 'Formato de placa inválido. Use o padrão ABC1234 ou ABC1D23.' });
        }

        if (veiculos.some(v => v.placa === placaFormatada)) {
            return res.status(400).json({ erro: 'Já existe um veículo cadastrado com esta placa.' });
        }

        const statusPermitidos = ['ATIVO', 'INATIVO', 'MANUTENÇÃO', 'MANUTENCAO'];
        let statusFormatado = 'ATIVO';

        if (status !== undefined && status !== '') {
            const statusUpper = String(status).trim().toUpperCase();
            if (!statusPermitidos.includes(statusUpper)) {
                return res.status(400).json({ erro: 'Status inválido. Use apenas: ATIVO, MANUTENÇÃO ou INATIVO.' });
            }
            statusFormatado = statusUpper === 'MANUTENCAO' ? 'MANUTENÇÃO' : statusUpper;
        }

        const novoVeiculo = {
            idVeiculo: idVeiculoCounter++,
            marca: String(marca).trim(),
            placa: placaFormatada,
            modelo: String(modelo).trim(),
            status: statusFormatado
        };

        veiculos.push(novoVeiculo);
        return res.status(201).json(novoVeiculo);
    },

    listarVeiculos(req, res) {
        const { status } = req.query;
        if (status) {
            const statusFiltro = String(status).trim().toUpperCase().replace('MANUTENCAO', 'MANUTENÇÃO');
            const filtrados = veiculos.filter(v => v.status === statusFiltro);
            return res.status(200).json(filtrados);
        }
        return res.status(200).json(veiculos);
    },

    buscarVeiculoPorId(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) {
            return res.status(400).json({ erro: 'ID do veículo inválido.' });
        }

        const veiculo = veiculos.find(v => v.idVeiculo === id);

        if (!veiculo) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

        return res.status(200).json(veiculo);
    },

    atualizarVeiculo(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) {
            return res.status(400).json({ erro: 'ID do veículo inválido.' });
        }

        const { marca, placa, modelo, status } = req.body || {};
        const index = veiculos.findIndex(v => v.idVeiculo === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

        if (marca !== undefined) {
            if (!String(marca).trim()) {
                return res.status(400).json({ erro: 'A marca não pode estar vazia.' });
            }
            if (/\d/.test(String(marca))) {
                return res.status(400).json({ erro: 'A marca do veículo não pode conter números.' });
            }
        }

        let placaFormatada;
        if (placa !== undefined) {
            placaFormatada = String(placa).trim().toUpperCase();
            if (placaFormatada.length !== 7) {
                return res.status(400).json({ erro: 'A placa deve conter exatamente 7 caracteres.' });
            }
	    const regexPlaca = /^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$/;
            if (!regexPlaca.test(placaFormatada)) {
                return res.status(400).json({ erro: 'Formato de placa inválido. Use o padrão ABC1234 ou ABC1D23.' });
            }
            if (veiculos.some(v => v.placa === placaFormatada && v.idVeiculo !== id)) {
                return res.status(400).json({ erro: 'Já existe um veículo cadastrado com esta placa.' });
            }
        }

        if (modelo !== undefined && !String(modelo).trim()) {
            return res.status(400).json({ erro: 'O modelo não pode estar vazio.' });
        }

        let statusFormatado;
        if (status !== undefined) {
            const statusPermitidos = ['ATIVO', 'INATIVO', 'MANUTENÇÃO', 'MANUTENCAO'];
            const statusUpper = String(status).trim().toUpperCase();
            if (!statusPermitidos.includes(statusUpper)) {
                return res.status(400).json({ erro: 'Status inválido. Use apenas: ATIVO, MANUTENÇÃO ou INATIVO.' });
            }
            statusFormatado = statusUpper === 'MANUTENCAO' ? 'MANUTENÇÃO' : statusUpper;
        }

        if (marca !== undefined) veiculos[index].marca = String(marca).trim();
        if (placaFormatada !== undefined) veiculos[index].placa = placaFormatada;
        if (modelo !== undefined) veiculos[index].modelo = String(modelo).trim();
        if (statusFormatado !== undefined) veiculos[index].status = statusFormatado;

        return res.status(200).json(veiculos[index]);
    },

    deletarVeiculo(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) {
            return res.status(400).json({ erro: 'ID do veículo inválido.' });
        }

        const index = veiculos.findIndex(v => v.idVeiculo === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

        const [veiculoRemovido] = veiculos.splice(index, 1);
        return res.status(200).json({ mensagem: 'Veículo removido com sucesso.', veiculo: veiculoRemovido });
    },


    // CRUD MOTORISTAS
    criarMotorista(req, res) {
        const { nome, cnh, classe } = req.body || {};

        if (!nome || !String(nome).trim() || !cnh || !String(cnh).trim() || !classe || !String(classe).trim()) {
            return res.status(400).json({ erro: 'Nome, CNH e classe são obrigatórios.' });
        }

        // BLOQUEIO DE NÚMEROS NO CAMPO NOME
        if (/\d/.test(String(nome))) {
            return res.status(400).json({ erro: 'O nome do motorista não pode conter números.' });
        }

        // BLOQUEIO DE LETRAS E VALIDAÇÃO DE 11 DÍGITOS NUMÉRICOS NA CNH
        const cnhFormatada = String(cnh).trim();
        if (!/^\d{11}$/.test(cnhFormatada)) {
            return res.status(400).json({ erro: 'A CNH deve conter exatamente 11 dígitos numéricos (sem letras).' });
        }

        if (motorista.some(m => m.cnh === cnhFormatada)) {
            return res.status(400).json({ erro: 'Já existe um motorista cadastrado com esta CNH.' });
        }

        // BLOQUEIO DE NÚMEROS NO CAMPO CLASSE
        const classeFormatada = String(classe).trim().toUpperCase();
        if (!/^[A-E]$/.test(classeFormatada)) {
            return res.status(400).json({ erro: 'A classe deve ser apenas uma letra válida (A, B, C, D ou E).' });
        }

        const novoMotorista = {
            idMotorista: idMotoristaCounter++,
            nome: String(nome).trim(),
            cnh: cnhFormatada,
            classe: classeFormatada
        };

        motorista.push(novoMotorista);
        return res.status(201).json(novoMotorista);
    },

    listarMotorista(req, res) {
        const { classe } = req.query;
        if (classe) {
            const classeFiltro = String(classe).trim().toUpperCase();
            const filtrados = motorista.filter(m => m.classe === classeFiltro);
            return res.status(200).json(filtrados);
        }
        return res.status(200).json(motorista);
    },

    buscarMotoristaPorId(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) {
            return res.status(400).json({ erro: 'ID do motorista inválido.' });
        }

        const mot = motorista.find(m => m.idMotorista === id);

        if (!mot) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }

        return res.status(200).json(mot);
    },

    atualizarMotorista(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) {
            return res.status(400).json({ erro: 'ID do motorista inválido.' });
        }

        const { nome, cnh, classe } = req.body || {};
        const index = motorista.findIndex(m => m.idMotorista === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }

        if (nome !== undefined) {
            if (!String(nome).trim()) {
                return res.status(400).json({ erro: 'O nome não pode estar vazio.' });
            }
            // Bloqueia números no nome
            if (/\d/.test(String(nome))) {
                return res.status(400).json({ erro: 'O nome do motorista não pode conter números.' });
            }
        }

        let cnhFormatada;
        if (cnh !== undefined) {
            cnhFormatada = String(cnh).trim();
            if (!/^\d{11}$/.test(cnhFormatada)) {
                return res.status(400).json({ erro: 'A CNH deve conter exatamente 11 dígitos numéricos (sem letras).' });
            }
            if (motorista.some(m => m.cnh === cnhFormatada && m.idMotorista !== id)) {
                return res.status(400).json({ erro: 'Já existe um motorista cadastrado com esta CNH.' });
            }
        }

        let classeFormatada;
        if (classe !== undefined) {
            classeFormatada = String(classe).trim().toUpperCase();
            if (!/^[A-E]$/.test(classeFormatada)) {
                return res.status(400).json({ erro: 'A classe deve ser apenas uma letra válida (A, B, C, D ou E).' });
            }
        }

        if (nome !== undefined) motorista[index].nome = String(nome).trim();
        if (cnhFormatada !== undefined) motorista[index].cnh = cnhFormatada;
        if (classeFormatada !== undefined) motorista[index].classe = classeFormatada;

        return res.status(200).json(motorista[index]);
    },

    deletarMotorista(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) {
            return res.status(400).json({ erro: 'ID do motorista inválido.' });
        }

        const index = motorista.findIndex(m => m.idMotorista === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }

        const [motoristaRemovido] = motorista.splice(index, 1);
        return res.status(200).json({ mensagem: 'Motorista removido com sucesso.', motorista: motoristaRemovido });
    }
};
