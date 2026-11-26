[FLUXO] const express = require('express');
const routes = require('./src/routes/routes');
const cors = require('cors');
const app = express();

app.use(express.json());
app.use(cors());

app.use('/api', routes);

const PORT = 3012;
app.listen(PORT, () => {
    console.log(`Servidor rodando na porta ${PORT}`);
});
