// Bancos de dados em memória
let veiculos = [];
let motorista = [];
let manutencoes = [];
let rotas = [];

let idVeiculoCounter = 1;
let idMotoristaCounter = 1;

module.exports = {

    // ==========================================
    // CRUD VEÍCULOS
    // ==========================================
    criarVeiculo(req, res) {
        const { marca, placa, modelo, status } = req.body || {};

        if (!marca || !String(marca).trim() || !placa || !String(placa).trim() || !modelo || !String(modelo).trim()) {
            return res.status(400).json({ erro: 'Marca, placa e modelo são obrigatórios.' });
        }
        if (/\d/.test(String(marca))) {
            return res.status(400).json({ erro: 'A marca do veículo não pode conter números.' });
        }

        const placaFormatada = String(placa).trim().toUpperCase();
        const regexPlaca = /^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$/;
        if (!regexPlaca.test(placaFormatada)) {
            return res.status(400).json({ erro: 'Formato de placa inválido. Use ABC1234 ou ABC1D23.' });
        }
        if (veiculos.some(v => v.placa === placaFormatada)) {
            return res.status(400).json({ erro: 'Já existe um veículo cadastrado com esta placa.' });
        }

        const statusPermitidos = ['ATIVO', 'INATIVO', 'MANUTENÇÃO', 'MANUTENCAO'];
        let statusFormatado = 'ATIVO';
        if (status !== undefined && status !== '') {
            const statusUpper = String(status).trim().toUpperCase();
            if (!statusPermitidos.includes(statusUpper)) {
                return res.status(400).json({ erro: 'Status inválido. Use: ATIVO, MANUTENÇÃO ou INATIVO.' });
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
            return res.status(200).json(veiculos.filter(v => v.status === statusFiltro));
        }
        return res.status(200).json(veiculos);
    },

    buscarVeiculoPorId(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const veiculo = veiculos.find(v => v.idVeiculo === id);
        if (!veiculo) return res.status(404).json({ erro: 'Veículo não encontrado.' });

        return res.status(200).json(veiculo);
    },

    substituirVeiculo(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const { marca, placa, modelo, status } = req.body || {};
        if (!marca || !String(marca).trim() || !placa || !String(placa).trim() || !modelo || !String(modelo).trim() || !status || !String(status).trim()) {
            return res.status(400).json({ erro: 'No PUT, marca, placa, modelo e status são obrigatórios.' });
        }

        const index = veiculos.findIndex(v => v.idVeiculo === id);
        if (index === -1) return res.status(404).json({ erro: 'Veículo não encontrado.' });

        if (/\d/.test(String(marca))) return res.status(400).json({ erro: 'A marca não pode conter números.' });

        const placaFormatada = String(placa).trim().toUpperCase();
        if (!/^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$/.test(placaFormatada)) {
            return res.status(400).json({ erro: 'Placa inválida. Use ABC1234 ou ABC1D23.' });
        }
        if (veiculos.some(v => v.placa === placaFormatada && v.idVeiculo !== id)) {
            return res.status(400).json({ erro: 'Placa já cadastrada em outro veículo.' });
        }

        const statusPermitidos = ['ATIVO', 'INATIVO', 'MANUTENÇÃO', 'MANUTENCAO'];
        const statusUpper = String(status).trim().toUpperCase();
        if (!statusPermitidos.includes(statusUpper)) {
            return res.status(400).json({ erro: 'Status inválido. Use: ATIVO, MANUTENÇÃO ou INATIVO.' });
        }

        veiculos[index] = {
            idVeiculo: id,
            marca: String(marca).trim(),
            placa: placaFormatada,
            modelo: String(modelo).trim(),
            status: statusUpper === 'MANUTENCAO' ? 'MANUTENÇÃO' : statusUpper
        };
        return res.status(200).json(veiculos[index]);
    },

    atualizarVeiculo(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const index = veiculos.findIndex(v => v.idVeiculo === id);
        if (index === -1) return res.status(404).json({ erro: 'Veículo não encontrado.' });

        const { marca, placa, modelo, status } = req.body || {};
        if (marca !== undefined) {
            if (!String(marca).trim() || /\d/.test(String(marca))) return res.status(400).json({ erro: 'Marca inválida.' });
            veiculos[index].marca = String(marca).trim();
        }
        if (placa !== undefined) {
            const placaFormatada = String(placa).trim().toUpperCase();
            if (!/^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$/.test(placaFormatada)) return res.status(400).json({ erro: 'Placa inválida.' });
            if (veiculos.some(v => v.placa === placaFormatada && v.idVeiculo !== id)) return res.status(400).json({ erro: 'Placa duplicada.' });
            veiculos[index].placa = placaFormatada;
        }
        if (modelo !== undefined) {
            if (!String(modelo).trim()) return res.status(400).json({ erro: 'Modelo vazio.' });
            veiculos[index].modelo = String(modelo).trim();
        }
        if (status !== undefined) {
            const statusUpper = String(status).trim().toUpperCase();
            if (!['ATIVO', 'INATIVO', 'MANUTENÇÃO', 'MANUTENCAO'].includes(statusUpper)) return res.status(400).json({ erro: 'Status inválido.' });
            veiculos[index].status = statusUpper === 'MANUTENCAO' ? 'MANUTENÇÃO' : statusUpper;
        }

        return res.status(200).json(veiculos[index]);
    },

    deletarVeiculo(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const index = veiculos.findIndex(v => v.idVeiculo === id);
        if (index === -1) return res.status(404).json({ erro: 'Veículo não encontrado.' });

        const [removido] = veiculos.splice(index, 1);
        return res.status(200).json({ mensagem: 'Veículo removido com sucesso.', veiculo: removido });
    },
    // ==========================================
    // CRUD MOTORISTAS
    // ==========================================
    criarMotorista(req, res) {
        const { nome, cnh, classe } = req.body || {};

        if (!nome || !String(nome).trim() || !cnh || !String(cnh).trim() || !classe || !String(classe).trim()) {
            return res.status(400).json({ erro: 'Nome, CNH e classe são obrigatórios.' });
        }
        if (/\d/.test(String(nome))) {
            return res.status(400).json({ erro: 'O nome não pode conter números.' });
        }

        const cnhFormatada = String(cnh).trim();
        if (!/^\d{11}$/.test(cnhFormatada)) {
            return res.status(400).json({ erro: 'A CNH deve conter exatamente 11 dígitos numéricos.' });
        }
        if (motorista.some(m => m.cnh === cnhFormatada)) {
            return res.status(400).json({ erro: 'CNH já cadastrada.' });
        }

        const classeFormatada = String(classe).trim().toUpperCase();
        if (!/^[A-E]$/.test(classeFormatada)) {
            return res.status(400).json({ erro: 'A classe deve ser uma letra válida (A, B, C, D ou E).' });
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
            return res.status(200).json(motorista.filter(m => m.classe === classeFiltro));
        }
        return res.status(200).json(motorista);
    },

    buscarMotoristaPorId(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const mot = motorista.find(m => m.idMotorista === id);
        if (!mot) return res.status(404).json({ erro: 'Motorista não encontrado.' });

        return res.status(200).json(mot);
    },

    substituirMotorista(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const { nome, cnh, classe } = req.body || {};
        if (!nome || !String(nome).trim() || !cnh || !String(cnh).trim() || !classe || !String(classe).trim()) {
            return res.status(400).json({ erro: 'No PUT, nome, CNH e classe são obrigatórios.' });
        }

        const index = motorista.findIndex(m => m.idMotorista === id);
        if (index === -1) return res.status(404).json({ erro: 'Motorista não encontrado.' });

        if (/\d/.test(String(nome))) return res.status(400).json({ erro: 'O nome não pode conter números.' });

        const cnhFormatada = String(cnh).trim();
        if (!/^\d{11}$/.test(cnhFormatada)) return res.status(400).json({ erro: 'A CNH deve ter 11 números.' });
        if (motorista.some(m => m.cnh === cnhFormatada && m.idMotorista !== id)) {
            return res.status(400).json({ erro: 'CNH já vinculada a outro motorista.' });
        }

        const classeFormatada = String(classe).trim().toUpperCase();
        if (!/^[A-E]$/.test(classeFormatada)) return res.status(400).json({ erro: 'Classe inválida (use A a E).' });

        motorista[index] = {
            idMotorista: id,
            nome: String(nome).trim(),
            cnh: cnhFormatada,
            classe: classeFormatada
        };
        return res.status(200).json(motorista[index]);
    },

    atualizarMotorista(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const index = motorista.findIndex(m => m.idMotorista === id);
        if (index === -1) return res.status(404).json({ erro: 'Motorista não encontrado.' });

        const { nome, cnh, classe } = req.body || {};
        if (nome !== undefined) {
            if (!String(nome).trim() || /\d/.test(String(nome))) return res.status(400).json({ erro: 'Nome inválido.' });
            motorista[index].nome = String(nome).trim();
        }
        if (cnh !== undefined) {
            const cnhFormatada = String(cnh).trim();
            if (!/^\d{11}$/.test(cnhFormatada)) return res.status(400).json({ erro: 'CNH inválida.' });
            if (motorista.some(m => m.cnh === cnhFormatada && m.idMotorista !== id)) return res.status(400).json({ erro: 'CNH duplicada.' });
            motorista[index].cnh = cnhFormatada;
        }
        if (classe !== undefined) {
            const classeFormatada = String(classe).trim().toUpperCase();
            if (!/^[A-E]$/.test(classeFormatada)) return res.status(400).json({ erro: 'Classe inválida.' });
            motorista[index].classe = classeFormatada;
        }

        return res.status(200).json(motorista[index]);
    },

    deletarMotorista(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const index = motorista.findIndex(m => m.idMotorista === id);
        if (index === -1) return res.status(404).json({ erro: 'Motorista não encontrado.' });

        const [removido] = motorista.splice(index, 1);
        return res.status(200).json({ mensagem: 'Motorista removido com sucesso.', motorista: removido });
    },

    veiculos,
    motorista
};
