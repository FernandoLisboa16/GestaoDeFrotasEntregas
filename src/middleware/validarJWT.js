const jwt = require('jsonwebtoken');
const SECRET = 'chave_secreta_projeto_frotas';

function validarJWT(req, res, next) {
    const token = req.headers['authorization'];
    if (!token) return res.status(401).json({ erro: 'Token não fornecido.' });

    jwt.verify(token, SECRET, (err, decoded) => {
        if (err) return res.status(403).json({ erro: 'Token inválido.' });
        req.usuarioId = decoded.id;
        next();
    });
}

module.exports = validarJWT;
