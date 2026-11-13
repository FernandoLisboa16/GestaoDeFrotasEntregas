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

    // CRUD VEÍCULOS
    criarVeiculo(req, res) {
        const { marca, placa, modelo, status } = req.body;

        if (!marca || !placa || !modelo) {
            return res.status(400).json({ erro: 'Marca, placa e modelo são obrigatórios.' });
        }
	if (/\d/.test(String(marca))) {
    	    return res.status(400).json({ erro: 'A marca do veículo não pode conter números.' });
        }

        if (placa.length !== 7) {
            return res.status(400).json({ erro: 'A placa deve conter exatamente 7 caracteres.' });
        }

	const statusPermitidos = ['ATIVO', 'INATIVO', 'MANUTENÇÃO', 'MANUTENCAO'];
	if (status && !statusPermitidos.includes(String(status).trim().toUpperCase())) {
    	   return res.status(400).json({ erro: 'Status inválido. Use apenas: ATIVO, MANUTENÇÃO ou INATIVO.' });
	}

        const novoVeiculo = {
            idVeiculo: idVeiculoCounter++,
            marca,
            placa,
            modelo,
            status: status ? status.toUpperCase() : 'ATIVO'
        };

        veiculos.push(novoVeiculo);
        return res.status(201).json(novoVeiculo);
    },

    listarVeiculos(req, res) {
        const { status } = req.query;
        if (status) {
            const filtrados = veiculos.filter(v => v.status === status.toUpperCase());
            return res.status(200).json(filtrados);
        }
        return res.status(200).json(veiculos);
    },

    buscarVeiculoPorId(req, res) {
        const id = parseInt(req.params.id, 10);
        const veiculo = veiculos.find(v => v.idVeiculo === id);

        if (!veiculo) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

        return res.status(200).json(veiculo);
    },

    atualizarVeiculo(req, res) {
        const id = parseInt(req.params.id, 10);
        const { marca, placa, modelo, status } = req.body;

        const index = veiculos.findIndex(v => v.idVeiculo === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

	if (marca) {
    	   if (/\d/.test(String(marca))) {
              return res.status(400).json({ erro: 'A marca do veículo não pode conter números.' });
           }
           veiculos[index].marca = marca;
        }


        if (placa) {
            if (placa.length !== 7) {
                return res.status(400).json({ erro: 'A placa deve conter exatamente 7 caracteres.' });
            }
            veiculos[index].placa = placa;
        }
        if (modelo) veiculos[index].modelo = modelo;
	   if (status) {
    		const statusPermitidos = ['ATIVO', 'INATIVO', 'MANUTENÇÃO', 'MANUTENCAO'];
    		if (!statusPermitidos.includes(String(status).trim().toUpperCase())) {
        		return res.status(400).json({ erro: 'Status inválido. Use apenas: ATIVO, MANUTENÇÃO ou INATIVO.' });
    		}
    		veiculos[index].status = status.toUpperCase();
	}


    deletarVeiculo(req, res) {
        const id = parseInt(req.params.id, 10);
        const index = veiculos.findIndex(v => v.idVeiculo === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

        const veiculoRemovido = veiculos.splice(index, 1);
        return res.status(200).json({ mensagem: 'Veículo removido com sucesso.', veiculo: veiculoRemovido });
    },


    // CRUD MOTORISTAS
    criarMotorista(req, res) {
        const { nome, cnh, classe } = req.body;

        if (!nome || !cnh || !classe) {
            return res.status(400).json({ erro: 'Nome, CNH e classe são obrigatórios.' });
        }
        // BLOQUEIO DE NÚMEROS NO CAMPO NOME
        if (/\d/.test(String(nome))) {
            return res.status(400).json({ erro: 'O nome do motorista não pode conter números.' });
        }
        // BLOQUEIO DE LETRAS E VALIDAÇÃO DE 11 DÍGITOS NUMÉRICOS NA CNH
        if (!/^\d{11}$/.test(String(cnh).trim())) {
            return res.status(400).json({ erro: 'A CNH deve conter exatamente 11 dígitos numéricos (sem letras).' });
        }
        // BLOQUEIO DE NÚMEROS NO CAMPO CLASSE
        if (!/^[A-E]$/i.test(String(classe).trim())) {
            return res.status(400).json({ erro: 'A classe deve ser apenas uma letra válida (A, B, C, D ou E).' });
        }

        const novoMotorista = {
            idMotorista: idMotoristaCounter++,
            nome,
            cnh: String(cnh).trim(),
            classe: classe ? classe.toUpperCase() : 'A'
        };

        motorista.push(novoMotorista);
        return res.status(201).json(novoMotorista);
    },

    listarMotorista(req, res) {
        const { classe } = req.query;
        if (classe) {
            const filtrados = motorista.filter(m => m.classe === classe.toUpperCase());
            return res.status(200).json(filtrados);
        }
        return res.status(200).json(motorista);
    },

    buscarMotoristaPorId(req, res) {
        const id = parseInt(req.params.id, 10);
        const mot = motorista.find(m => m.idMotorista === id);

        if (!mot) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }

        return res.status(200).json(mot);
    },

    atualizarMotorista(req, res) {
        const id = parseInt(req.params.id, 10);
        const { nome, cnh, classe } = req.body;

        const index = motorista.findIndex(m => m.idMotorista === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }

        if (nome) {
	    //Bloqueia números no nome
            if (/\d/.test(String(nome))) {
                return res.status(400).json({ erro: 'O nome do motorista não pode conter números.' });
            }
            motorista[index].nome = nome;
        }
        
        if (cnh) {
	    //Bloqueia letras no cnh
            if (!/^\d{11}$/.test(String(cnh).trim())) {
                return res.status(400).json({ erro: 'A CNH deve conter exatamente 11 dígitos numéricos (sem letras).' });
            }
            motorista[index].cnh = String(cnh).trim();
        }
   
        if (classe) {
	    //Bloqueia números na classe
            if (!/^[A-E]$/i.test(String(classe).trim())) {
                return res.status(400).json({ erro: 'A classe deve ser apenas uma letra válida (A, B, C, D ou E).' });
            }
            motorista[index].classe = classe.toUpperCase();
        }

        return res.status(200).json(motorista[index]);
    },

    deletarMotorista(req, res) {
        const id = parseInt(req.params.id, 10);
        const index = motorista.findIndex(m => m.idMotorista === id);

        if (index === -1) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }

        const motoristaRemovido = motorista.splice(index, 1);
        return res.status(200).json({ mensagem: 'Motorista removido com sucesso.', motorista: motoristaRemovido });
    }
};
