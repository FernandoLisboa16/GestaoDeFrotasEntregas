const authRoutes = require("./src/auth/authRoutes");
const { verificarToken } = require("./src/auth/jwtMiddleware");
/*[FLUXO]*/ const express = require('express');
/*[FLUXO]*/ const routes = require('./src/routes/routes');
/*[FLUXO]*/ const cors = require('cors');
/*[FLUXO]*/ const app = express();

/*[TRANSF]*/ app.use(express.json());
app.use("/api/auth", authRoutes);
/*[FLUXO]*/ app.use(cors());

/*[FLUXO]*/ app.use('/api', routes);

/*[FLUXO]*/ const PORT = 3012;
/*[FLUXO]*/ app.listen(PORT, () => {
/*[FLUXO]*/ 	console.log(`Servidor rodando na porta ${PORT}`);
/*[FLUXO]*/ });
