const express = require('express');
const router = express.Router();
const controller = require('../controllers/authcontroller');
const validarJWT = require('../middlewares/validarJWT');

// Rotas de Veículos
router.post('/veiculos', controller.criarVeiculo); // Em produção, adicione validarJWT
router.get('/veiculos', controller.listarVeiculos);
router.post('/motorista', controller.criarMotorista); // Em produção, adicione validarJWT
router.get('/motorista', controller.listarMotorista);

module.exports = router;
