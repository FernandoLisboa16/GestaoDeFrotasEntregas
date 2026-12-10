const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const { verificarToken, JWT_SECRET } = require('./jwtMiddleware');

const router = express.Router();

const usuarios = [
  {
    id: 1,
    nome: 'Admin Frotas',
    email: 'admin@frotas.com',
    senhaHash: bcrypt.hashSync('123456', 10),
    perfil: 'GESTOR'
  }
];

router.post('/register', async (req, res) => {
  const { nome, email, senha, perfil } = req.body;
  if (!nome || !email || !senha) {
    return res.status(400).json({ erro: 'Nome, email e senha sao obrigatorios.' });
  }

  if (usuarios.find(u => u.email === email)) {
    return res.status(409).json({ erro: 'Email ja cadastrado.' });
  }

  const senhaHash = await bcrypt.hash(senha, 10);
  const novoUsuario = {
    id: usuarios.length + 1,
    nome,
    email,
    senhaHash,
    perfil: perfil || 'OPERADOR'
  };
  usuarios.push(novoUsuario);

  return res.status(201).json({
    mensagem: 'Usuario registrado com sucesso!',
    usuario: { id: novoUsuario.id, nome: novoUsuario.nome, email: novoUsuario.email, perfil: novoUsuario.perfil }
  });
});

router.post('/login', async (req, res) => {
  const { email, senha } = req.body;
  const usuario = usuarios.find(u => u.email === email);

  if (!usuario || !(await bcrypt.compare(senha, usuario.senhaHash))) {
    return res.status(401).json({ erro: 'Credenciais invalidas.' });
  }

  const payload = { id: usuario.id, nome: usuario.nome, email: usuario.email, perfil: usuario.perfil };
  const token = jwt.sign(payload, JWT_SECRET, { expiresIn: '2h' });

  return res.json({
    mensagem: 'Autenticacao JWT realizada com sucesso!',
    token,
    expiraEm: '2h',
    usuario: payload
  });
});

router.get('/perfil', verificarToken, (req, res) => {
  return res.json({ autenticado: true, dadosToken: req.usuario });
});

module.exports = router;
