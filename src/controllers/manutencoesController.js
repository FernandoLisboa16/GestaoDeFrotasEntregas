const authController = require('./authcontroller');

let manutencoes = [];
let idManutencaoCounter = 1;

const statusPermitidos = ['EM ESPERA', 'EM PROCESSO', 'CONCLUIDO', 'CONCLUÍDO'];

function normalizarStatus(status) {
    const upper = String(status).trim().toUpperCase();
    return upper === 'CONCLUÍDO' ? 'CONCLUIDO' : upper;
}

module.exports = {
    // POST /api/manutencoes
    criarManutencao(req, res) {
        const { idVeiculo, manutencao, custo, status } = req.body || {};

        if (!idVeiculo || !manutencao || !String(manutencao).trim() || custo === undefined || custo === '') {
            return res.status(400).json({ erro: 'Os campos idVeiculo, manutencao e custo são obrigatórios.' });
        }

        const idVei = Number(idVeiculo);
        if (!Number.isInteger(idVei) || idVei <= 0) {
            return res.status(400).json({ erro: 'idVeiculo inválido.' });
        }

        const veiculo = authController.veiculos.find(v => v.idVeiculo === idVei);
        if (!veiculo) {
            return res.status(404).json({ erro: 'Veículo não encontrado para vincular à manutenção.' });
        }

        const custoNum = Number(custo);
        if (isNaN(custoNum) || custoNum <= 0) {
            return res.status(400).json({ erro: 'O custo deve ser um número positivo.' });
        }

        let statusFormatado = 'EM ESPERA';
        if (status !== undefined && String(status).trim() !== '') {
            const st = normalizarStatus(status);
            if (!statusPermitidos.includes(st)) {
                return res.status(400).json({ erro: 'Status inválido. Use: EM ESPERA, EM PROCESSO ou CONCLUIDO.' });
            }
            statusFormatado = st;
        }

        const novaManutencao = {
            idManutencao: idManutencaoCounter++,
            idVeiculo: idVei,
            manutencao: String(manutencao).trim(),
            custo: custoNum,
            status: statusFormatado
        };

        // Atualiza automaticamente o status do veículo na frota
        if (statusFormatado === 'CONCLUIDO') {
            veiculo.status = 'ATIVO';
        } else {
            veiculo.status = 'MANUTENÇÃO';
        }

        manutencoes.push(novaManutencao);
        return res.status(201).json(novaManutencao);
    },

    // GET /api/manutencoes
    listarManutencoes(req, res) {
        const { status } = req.query;
        if (status) {
            const filtro = normalizarStatus(status);
            return res.status(200).json(manutencoes.filter(m => m.status === filtro));
        }
        return res.status(200).json(manutencoes);
    },

    // GET /api/manutencoes/:id
    buscarManutencaoPorId(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const item = manutencoes.find(m => m.idManutencao === id);
        if (!item) return res.status(404).json({ erro: 'Manutenção não encontrada.' });

        return res.status(200).json(item);
    },

    // PUT /api/manutencoes/:id (Substituição completa)
    substituirManutencao(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const { idVeiculo, manutencao, custo, status } = req.body || {};
        if (!idVeiculo || !manutencao || !String(manutencao).trim() || custo === undefined || !status || !String(status).trim()) {
            return res.status(400).json({ erro: 'No PUT, idVeiculo, manutencao, custo e status são obrigatórios.' });
        }

        const index = manutencoes.findIndex(m => m.idManutencao === id);
        if (index === -1) return res.status(404).json({ erro: 'Manutenção não encontrada.' });

        const idVei = Number(idVeiculo);
        const veiculo = authController.veiculos.find(v => v.idVeiculo === idVei);
        if (!veiculo) return res.status(404).json({ erro: 'Veículo não encontrado.' });

        const custoNum = Number(custo);
        if (isNaN(custoNum) || custoNum <= 0) return res.status(400).json({ erro: 'Custo inválido.' });

        const st = normalizarStatus(status);
        if (!statusPermitidos.includes(st)) {
            return res.status(400).json({ erro: 'Status inválido. Use: EM ESPERA, EM PROCESSO ou CONCLUIDO.' });
        }

        manutencoes[index] = {
            idManutencao: id,
            idVeiculo: idVei,
            manutencao: String(manutencao).trim(),
            custo: custoNum,
            status: st
        };

        veiculo.status = st === 'CONCLUIDO' ? 'ATIVO' : 'MANUTENÇÃO';
        return res.status(200).json(manutencoes[index]);
    },

    // PATCH /api/manutencoes/:id (Atualização parcial)
    atualizarManutencao(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const index = manutencoes.findIndex(m => m.idManutencao === id);
        if (index === -1) return res.status(404).json({ erro: 'Manutenção não encontrada.' });

        const { idVeiculo, manutencao, custo, status } = req.body || {};

        if (idVeiculo !== undefined) {
            const idVei = Number(idVeiculo);
            const veiculo = authController.veiculos.find(v => v.idVeiculo === idVei);
            if (!veiculo) return res.status(404).json({ erro: 'Veículo não encontrado.' });
            manutencoes[index].idVeiculo = idVei;
        }
        if (manutencao !== undefined) {
            if (!String(manutencao).trim()) return res.status(400).json({ erro: 'Descrição vazia.' });
            manutencoes[index].manutencao = String(manutencao).trim();
        }
        if (custo !== undefined) {
            const custoNum = Number(custo);
            if (isNaN(custoNum) || custoNum <= 0) return res.status(400).json({ erro: 'Custo inválido.' });
            manutencoes[index].custo = custoNum;
        }
        if (status !== undefined) {
            const st = normalizarStatus(status);
            if (!statusPermitidos.includes(st)) {
                return res.status(400).json({ erro: 'Status inválido. Use: EM ESPERA, EM PROCESSO ou CONCLUIDO.' });
            }
            manutencoes[index].status = st;
        }

        // Sincroniza o status do veículo vinculado
        const veiculoVinculado = authController.veiculos.find(v => v.idVeiculo === manutencoes[index].idVeiculo);
        if (veiculoVinculado) {
            veiculoVinculado.status = manutencoes[index].status === 'CONCLUIDO' ? 'ATIVO' : 'MANUTENÇÃO';
        }

        return res.status(200).json(manutencoes[index]);
    },

    // DELETE /api/manutencoes/:id
    deletarManutencao(req, res) {
        const id = Number(req.params.id);
        if (!Number.isInteger(id) || id <= 0) return res.status(400).json({ erro: 'ID inválido.' });

        const index = manutencoes.findIndex(m => m.idManutencao === id);
        if (index === -1) return res.status(404).json({ erro: 'Manutenção não encontrada.' });

        const [removido] = manutencoes.splice(index, 1);
        return res.status(200).json({ mensagem: 'Manutenção removida com sucesso.', manutencao: removido });
    },

    manutencoes
};

