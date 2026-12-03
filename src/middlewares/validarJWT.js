const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'frotas_genesis_secret_key_2026';

function validarJWT(req, res, next) {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({
      erro: 'Acesso negado. Token JWT nao fornecido no cabecalho Authorization.'
    });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.usuario = decoded;
    next();
  } catch (err) {
    return res.status(403).json({
      erro: 'Token JWT invalido ou expirado.',
      detalhe: err.message
    });
  }
}

validarJWT.validarJWT = validarJWT;
validarJWT.verificarToken = validarJWT;
validarJWT.validarJWT = validarJWT;
validarJWT.verificarToken = validarJWT;
validarJWT.validarJWT = validarJWT;
validarJWT.verificarToken = validarJWT;
module.exports = validarJWT;
