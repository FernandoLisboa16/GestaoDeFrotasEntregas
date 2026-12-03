const express = require('express');
const router = express.Router();
const controller = require('../controllers/authcontroller');
const validarJWT = require('../middlewares/validarJWT');
const manutencoesRoutes = require('./manutencoesRoutes');
const rotasRoutes = require('./rotasRoutes');

// Rotas de veículos
router.post('/veiculos', controller.criarVeiculo);
router.get('/veiculos', controller.listarVeiculos);
router.get('/veiculos/:id', controller.buscarVeiculoPorId);
router.put('/veiculos/:id', controller.substituirVeiculo);
router.patch('/veiculos/:id', controller.atualizarVeiculo);
router.delete('/veiculos/:id', controller.deletarVeiculo);

// Rotas de motorista
router.post('/motorista', controller.criarMotorista);
router.get('/motorista', controller.listarMotorista);
router.get('/motorista/:id', controller.buscarMotoristaPorId);
router.put('/motorista/:id', controller.substituirMotorista);
router.patch('/motorista/:id', controller.atualizarMotorista);
router.delete('/motorista/:id', controller.deletarMotorista);

// Rotas de manutenções e entregas
router.use('/manutencoes', manutencoesRoutes);
router.use('/rotas', rotasRoutes);

module.exports = router;

