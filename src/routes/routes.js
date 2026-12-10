const express = require('express');
const router = express.Router();

// ==========================================
// ROTAS PRINCIPAIS
// ==========================================
const controller = require('../controllers/authcontroller');
const validarJWT = require('../middlewares/validarJWT');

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



// ==========================================
// ROTAS DE MANUTENÇÕES
// ==========================================
const manutencoesController = require('../controllers/manutencoesController');

router.post('/manutencoes', manutencoesController.criarManutencao);
router.get('/manutencoes', manutencoesController.listarManutencoes);
router.get('/manutencoes/:id', manutencoesController.buscarManutencaoPorId);
router.put('/manutencoes/:id', manutencoesController.substituirManutencao);
router.patch('/manutencoes/:id', manutencoesController.atualizarManutencao);
router.delete('/manutencoes/:id', manutencoesController.deletarManutencao);



// ==========================================
// ROTAS DE ROTAS/ENTREGAS
// ==========================================
const rotasController = require('../controllers/rotasController');

router.post('/rotas', rotasController.criarRota);
router.get('/rotas', rotasController.listarRotas);
router.get('/rotas/:id', rotasController.buscarRotaPorId);
router.put('/rotas/:id', rotasController.substituirRota);
router.patch('/rotas/:id', rotasController.atualizarRota);
router.delete('/rotas/:id', rotasController.deletarRota);

// ==========================================
// ROTAS DE AUTENTICAÇÃO JWT
// ==========================================
const jwt = require('jsonwebtoken');
const JWT_SECRET = process.env.JWT_SECRET || 'frotas_genesis_secret_key_2026';

router.post('/auth/login', (req, res) => {
    const { email, senha } = req.body || {};

    if (email === 'admin@frotas.com' && senha === '123456') {
        const token = jwt.sign(
            { email, perfil: 'ADMIN' },
            JWT_SECRET,
            { expiresIn: '2h' }
        );
        return res.status(200).json({ mensagem: 'Login realizado com sucesso.', token });
    }

    return res.status(401).json({ erro: 'Credenciais inválidas.' });
});

router.get('/auth/perfil', validarJWT, (req, res) => {
    return res.status(200).json({
        mensagem: 'Acesso autorizado à rota protegida!',
        usuario: req.usuario
    });
});


module.exports = router;
