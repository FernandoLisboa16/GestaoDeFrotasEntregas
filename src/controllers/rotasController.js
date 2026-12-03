const authController = require('./authcontroller');

let rotas = [];
let idRotaCounter = 1;

const statusPermitidos = ['PENDENTE', 'EM ROTA', 'ENTREGUE', 'CANCELADA'];

function validarDatas(dataInicio, dataFim) {
    const inicio = new Date(dataInicio);
    const fim = new Date(dataFim);
    if (isNaN(inicio.getTime()) || isNaN(fim.getTime())) {
        return 'Formato de data inválido. Use o padrão YYYY-MM-DD.';
    }
    if (fim < inicio) {
        return 'A dataFim não pode ser anterior à dataInicio.';
    }
    return null;
}

module.exports = {
    // POST /api/rotas
    criarRota(req, res) {
        const { idMotorista, idVeiculo, origem, destino, dataInicio, dataFim, status } = req.body || {};

        if (!idMotorista || !idVeiculo || !origem || !String(origem).trim() || !destino || !String(destino).trim() || !dataInicio || !dataFim) {
            return res.status(400).json({ erro: 'Os campos idMotorista, idVeiculo, origem, destino, dataInicio e dataFim são obrigatórios.' });
        }

        const idMot = Number(idMotorista);
        const idVei = Number(idVeiculo);
        if (!Number.isInteger(idMot) || idMot <= 0 || !Number.isInteger(idVei) || idVei <= 0) {
            return res.status(400).json({ erro: 'idMotorista e idVeiculo devem ser números inteiros positivos.' });
        }

        const motExiste = authController.motorista.find(m => m.idMotorista === idMot);
        if (!motExiste) {
            return res.status(404).json({ erro: 'Motorista não encontrado para vincular à rota.' });
        }

        const veiExiste = authController.veiculos.find(v => v.idVeiculo === idVei);
        if (!veiExiste) {
            return res.status(404).json({ erro: 'Veículo não encontrado para vincular à rota.' });
        }

        const erroData = validarDatas(dataInicio, dataFim);
        if (erroData) {
            return res.status(400).json({ erro: erroData });
        }

        let statusFormatado = 'PENDENTE';
        if (status !== undefined && String(status).trim() !== '') {
            const st = String(status).trim().toUpperCase();
            if (!statusPermitidos.includes(st)) {
                return res.status(400).json({ erro: 'Status inválido. Use: PENDENTE, EM ROTA, ENTREGUE ou CANCELADA.' });
            }
            statusFormatado = st;
        }

        const novaRota = {
            idRota: idRotaCounter++,
            idMotorista: idMot,
            idVeiculo: idVei,
            origem: String(origem).trim(),
            destino: String(destino).trim(),
            dataInicio: String(dataInicio).trim(),
            dataFim: String(dataFim).trim(),
            status: statusFormatado
        };

        rotas.push(novaRota);
        return res.status(201).json(novaRota);
    },

    // GET /api/rotas
    listarRotas(req, res) {
        const { status } = req.query;
        if (status) {
            const filtro = String(status).trim().toUpperCase();
            return res.status(200).json(rotas.filter(r => r.status === filtro));
        }
        return res.status(200).json(rotas);
    },

    // GET /api/rotas/:id
    buscarRotaPorId(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const item = rotas.find(r => r.idRota === id);
        if (!item) return res.status(404).json({ erro: 'Rota não encontrada.' });

        return res.status(200).json(item);
    },

    // PUT /api/rotas/:id (Substituição completa)
    substituirRota(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const { idMotorista, idVeiculo, origem, destino, dataInicio, dataFim, status } = req.body || {};
        if (!idMotorista || !idVeiculo || !origem || !String(origem).trim() || !destino || !String(destino).trim() || !dataInicio || !dataFim || !status || !String(status).trim()) {
            return res.status(400).json({ erro: 'No PUT, todos os campos (idMotorista, idVeiculo, origem, destino, dataInicio, dataFim e status) são obrigatórios.' });
        }

        const index = rotas.findIndex(r => r.idRota === id);
        if (index === -1) return res.status(404).json({ erro: 'Rota não encontrada.' });

        const idMot = Number(idMotorista);
        const idVei = Number(idVeiculo);
        if (!authController.motorista.find(m => m.idMotorista === idMot)) {
            return res.status(404).json({ erro: 'Motorista não encontrado.' });
        }
        if (!authController.veiculos.find(v => v.idVeiculo === idVei)) {
            return res.status(404).json({ erro: 'Veículo não encontrado.' });
        }

        const erroData = validarDatas(dataInicio, dataFim);
        if (erroData) return res.status(400).json({ erro: erroData });

        const st = String(status).trim().toUpperCase();
        if (!statusPermitidos.includes(st)) {
            return res.status(400).json({ erro: 'Status inválido. Use: PENDENTE, EM ROTA, ENTREGUE ou CANCELADA.' });
        }

        rotas[index] = {
            idRota: id,
            idMotorista: idMot,
            idVeiculo: idVei,
            origem: String(origem).trim(),
            destino: String(destino).trim(),
            dataInicio: String(dataInicio).trim(),
            dataFim: String(dataFim).trim(),
            status: st
        };

        return res.status(200).json(rotas[index]);
    },

    // PATCH /api/rotas/:id (Atualização parcial)
    atualizarRota(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const index = rotas.findIndex(r => r.idRota === id);
        if (index === -1) return res.status(404).json({ erro: 'Rota não encontrada.' });

        const { idMotorista, idVeiculo, origem, destino, dataInicio, dataFim, status } = req.body || {};

        if (idMotorista !== undefined) {
            const idMot = Number(idMotorista);
            if (!authController.motorista.find(m => m.idMotorista === idMot)) {
                return res.status(404).json({ erro: 'Motorista não encontrado.' });
            }
            rotas[index].idMotorista = idMot;
        }
        if (idVeiculo !== undefined) {
            const idVei = Number(idVeiculo);
            if (!authController.veiculos.find(v => v.idVeiculo === idVei)) {
                return res.status(404).json({ erro: 'Veículo não encontrado.' });
            }
            rotas[index].idVeiculo = idVei;
        }
        if (origem !== undefined) {
            if (!String(origem).trim()) return res.status(400).json({ erro: 'Origem não pode ser vazia.' });
            rotas[index].origem = String(origem).trim();
        }
        if (destino !== undefined) {
            if (!String(destino).trim()) return res.status(400).json({ erro: 'Destino não pode ser vazio.' });
            rotas[index].destino = String(destino).trim();
        }

        const novaDataInicio = dataInicio !== undefined ? String(dataInicio).trim() : rotas[index].dataInicio;
        const novaDataFim = dataFim !== undefined ? String(dataFim).trim() : rotas[index].dataFim;
        const erroData = validarDatas(novaDataInicio, novaDataFim);
        if (erroData) return res.status(400).json({ erro: erroData });

        rotas[index].dataInicio = novaDataInicio;
        rotas[index].dataFim = novaDataFim;

        if (status !== undefined) {
            const st = String(status).trim().toUpperCase();
            if (!statusPermitidos.includes(st)) {
                return res.status(400).json({ erro: 'Status inválido. Use: PENDENTE, EM ROTA, ENTREGUE ou CANCELADA.' });
            }
            rotas[index].status = st;
        }

        return res.status(200).json(rotas[index]);
    },

    // DELETE /api/rotas/:id
    deletarRota(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const index = rotas.findIndex(r => r.idRota === id);
        if (index === -1) return res.status(404).json({ erro: 'Rota não encontrada.' });

        const [removido] = rotas.splice(index, 1);
        return res.status(200).json({ mensagem: 'Rota removida com sucesso.', rota: removido });
    },

    rotas
};

