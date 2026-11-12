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
    const { nome, cnpj, classe } = req.body || {};

    // Verifica se nome e CNPJ obrigatórios constam no payload
    if (!nome || !cnpj) {
        return res.status(400).json({ erro: 'Os campos nome e cnpj são obrigatórios.' });
    }

    // Valida o tamanho exato de 12 dígitos numéricos definido na tabela Motoristas
    const cnpjLimpo = String(cnpj).replace(/\D/g, '');
    if (cnpjLimpo.length !== 12) {
        return res.status(400).json({ erro: 'O CNPJ deve conter exatamente 12 números.' });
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

