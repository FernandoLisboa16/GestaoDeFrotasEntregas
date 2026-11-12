// Módulo centralizado de armazenamento em memória para o Sistema de Gestão de Frotas e Entregas
// Mantém o estado das 4 entidades modeladas na documentação técnica do projeto

const database = {
    // Tabela: Veiculos (Campos: IDVeiculo, Marca, Placa, Modelo, Status)
    veiculos: [],
    idVeiculoCounter: 1,

    // Tabela: Motoristas (Campos: IDMotorista, NomeMotorista, CNPJ, Classe)
    motoristas: [],
    idMotoristaCounter: 1,

    // Tabela: Manutenções (Campos: IDManutencao, IDVeiculo, Manutencao, custo, status)
    manutencoes: [],
    idManutencaoCounter: 1,

    // Tabela: Rotas / Entregas (Campos: IDRota, IDMotorista, IDVeiculo, Status, DataInicio, DataFim)
    rotas: [],
    idRotaCounter: 1
};

// Exporta o objeto database para ser compartilhado entre todos os controladores e middlewares
module.exports = database;

