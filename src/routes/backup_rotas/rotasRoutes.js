const express = require('express');
const router = express.Router();
const controller = require('../controllers/rotasController');

router.post('/', controller.criarRota);
router.get('/', controller.listarRotas);
router.get('/:id', controller.buscarRotaPorId);
router.put('/:id', controller.substituirRota);
router.patch('/:id', controller.atualizarRota);
router.delete('/:id', controller.deletarRota);

module.exports = router;

