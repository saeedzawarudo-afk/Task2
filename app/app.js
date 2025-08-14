const express = require('express');
const app = express();
const port = 3000;
app.get('/', (_, res) => res.type('text/plain').send('Hello from Jenkins on Azure!'));
app.listen(port, () => console.log(`App listening on ${port}`));
