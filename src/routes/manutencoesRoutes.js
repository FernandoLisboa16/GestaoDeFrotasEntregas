const express = require('express');
const router = express.Router();
const controller = require('../controllers/manutencoesController');

router.post('/', controller.criarManutencao);
router.get('/', controller.listarManutencoes);
router.get('/:id', controller.buscarManutencaoPorId);
router.put('/:id', controller.substituirManutencao);
router.patch('/:id', controller.atualizarManutencao);
router.delete('/:id', controller.deletarManutencao);

module.exports = router;

