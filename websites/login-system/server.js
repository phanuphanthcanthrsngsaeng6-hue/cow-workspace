const express = require('express');
const fs = require('fs');
const bodyParser = require('body-parser');
const cors = require('cors');

const app = express();
const PORT = 8081;

app.use(bodyParser.json());
app.use(cors());

// Read user database
const usersPath = __dirname + '/users.json';

// Login endpoint
app.post('/login', (req, res) => {
  const { username, password } = req.body;
  fs.readFile(usersPath, 'utf8', (err, data) => {
    if (err) {
      return res.status(500).json({ message: 'Error reading user database' });
    }

    const users = JSON.parse(data).users;
    const user = users.find(
      (u) => u.username === username && u.password === password
    );

    if (user) {
      return res.json({ message: 'Login successful' });
    } else {
      return res.status(401).json({ message: 'Invalid credentials' });
    }
  });
});

app.listen(PORT, () => {
  console.log(`Login server is running on http://localhost:${PORT}`);
});