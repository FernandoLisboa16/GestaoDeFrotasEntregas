//Para validar cadastro e atualização de Veículos
function validarVeiculo(req, res, next) {
    const { marca, placa, modelo, status } = req.body || {};

    // Verifica se os campos obrigatórios foram enviados
    if (!marca || !placa || !modelo) {
        return res.status(400).json({ erro: 'Os campos marca, placa e modelo são obrigatórios.' });
    }

    // Valida o tamanho exato de 7 caracteres exigido na modelagem da tabela Veiculos
    if (String(placa).trim().length !== 7) {
        return res.status(400).json({ erro: 'A placa deve conter exatamente 7 caracteres.' });
    }

    // Valida o ENUM de status permitido na tabela caso seja informado
    const statusPermitidos = ['ATIVO', 'INATIVO', 'EM MANUTENÇÃO'];
    if (status && !statusPermitidos.includes(status.toUpperCase())) {
        return res.status(400).json({ erro: 'Status inválido. Use: ATIVO, INATIVO ou EM MANUTENÇÃO.' });
    }

    next();
}

//Para validar cadastro e atualização de Motoristas
function validarMotorista(req, res, next) {
    const { nome, cnh, classe } = req.body || {};

    // Verifica se nome e CNH obrigatórios constam no payload
    if (!nome || !cnh) {
        return res.status(400).json({ erro: 'Os campos nome e cnh são obrigatórios.' });
    }

    // Valida o tamanho exato de 11 dígitos numéricos definido na tabela Motoristas
    const cnhLimpo = String(cnh).replace(/\D/g, '');
    if (cnhLimpo.length !== 11) {
        return res.status(400).json({ erro: 'O CNH deve conter exatamente 11 números.' });
    }

    // Valida o ENUM de classe de habilitação caso seja informado
    const classesPermitidas = ['A', 'B', 'C', 'D', 'E'];
    if (classe && !classesPermitidas.includes(classe.toUpperCase())) {
        return res.status(400).json({ erro: 'Classe inválida. Use: A, B, C, D ou E.' });
    }

    next();
}

// Para validar o cadastro de Rotas / Entregas
function validarRota(req, res, next) {
    const { idMotorista, idVeiculo, dataInicio, dataFim, status } = req.body || {};

    // Verifica a presença das chaves estrangeiras e datas obrigatórias
    if (!idMotorista || !idVeiculo || !dataInicio || !dataFim) {
        return res.status(400).json({ 
            erro: 'Os campos idMotorista, idVeiculo, dataInicio e dataFim são obrigatórios.' 
        });
    }

    // Valida a regra de negócio cronológica: DataFim não pode ser menor que DataInicio (formato DD/MM/AAAA)
    const [diaIni, mesIni, anoIni] = dataInicio.split('/').map(Number);
    const [diaFim, mesFim, anoFim] = dataFim.split('/').map(Number);
    
    const objDataIni = new Date(anoIni, mesIni - 1, diaIni);
    const objDataFim = new Date(anoFim, mesFim - 1, diaFim);

    if (isNaN(objDataIni.getTime()) || isNaN(objDataFim.getTime())) {
        return res.status(400).json({ erro: 'Formato de data inválido. Utilize DD/MM/AAAA.' });
    }

    if (objDataFim < objDataIni) {
        return res.status(400).json({ erro: 'A dataFim não pode ser anterior à dataInicio.' });
    }

    // Valida o ENUM de status permitido na tabela Rotas caso seja informado
    const statusPermitidos = ['EM ROTA', 'INATIVO', 'DISPONIVEL'];
    if (status && !statusPermitidos.includes(status.toUpperCase())) {
        return res.status(400).json({ erro: 'Status inválido. Use: EM ROTA, INATIVO ou DISPONIVEL.' });
    }

    next();
}

module.exports = {
    validarVeiculo,
    validarMotorista,
    validarRota
};

