const jwt = require('jsonwebtoken');
require('dotenv').config();

// Recupera a chave secreta do ambiente ou utiliza um valor padrão de segurança
const SECRET = process.env.JWT_SECRET || 'chave_secreta_projeto_frotas';

function validarJWT(req, res, next) {
    // Captura o cabeçalho 'authorization' enviado na requisição HTTP
    const authHeader = req.headers['authorization'];

    // Bloqueia o acesso caso nenhum cabeçalho de token seja enviado
    if (!authHeader) {
        return res.status(401).json({ erro: 'Token de autenticação não fornecido.' });
    }

    // Suporta tanto o envio direto do token quanto o padrão 'Bearer <token>'
    const token = authHeader.startsWith('Bearer ') ? authHeader.slice(7) : authHeader;

    // Verifica a assinatura e a validade do token junto à chave secreta
    jwt.verify(token, SECRET, (err, decoded) => {
        // Retorna 403 (Forbidden) se o token estiver expirado ou adulterado
        if (err) {
            return res.status(403).json({ erro: 'Token inválido ou expirado.' });
        }

        // Injeta os dados do usuário autenticado na requisição e libera o fluxo para a rota
        req.usuarioId = decoded.id;
        next();
    });
}

module.exports = validarJWT;

