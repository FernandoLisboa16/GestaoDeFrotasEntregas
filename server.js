const express = require('express');
const routes = require('./src/routes/routes');

const app = express();
app.use(express.json());

app.use('/api', routes);

const PORT = 3012;
app.listen(PORT, () => {
    console.log(`Servidor rodando na porta ${PORT}`);
});
