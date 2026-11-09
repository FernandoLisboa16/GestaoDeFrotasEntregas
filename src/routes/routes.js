const express = require('express');
const router = express.Router();
const controller = require('../controllers/authcontroller');
const validarJWT = require('../middleware/validarJWT');

// Rotas de Veículos
router.post('/veiculos', controller.criarVeiculo); // Em produção, adicione validarJWT
router.get('/veiculos', controller.listarVeiculos);

module.exports = router;
