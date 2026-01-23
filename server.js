const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');
const path = require('path');
// Load .env from specific path to avoid CWD issues
require('dotenv').config({ path: path.resolve(__dirname, '.env') });

const app = express();
const port = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname))); // Serve static files (HTML, CSS, JS)

// CRITICAL: Validation
if (!process.env.DB_HOST) {
    console.error('❌ FATAL ERROR: DB_HOST is not defined.');
    console.error('💡 If you are running locally: Ensure .env file exists in:', path.resolve(__dirname, '.env'));
    console.error('💡 If you are running in Coolify/Docker: You MUST add the environment variables in the project settings (DB_HOST, DB_USER, etc).');
    process.exit(1);
}

// Database Configuration
// If DB_HOST is a full connection string (starts with postgres://), pass it directly
// Otherwise, construct connection config.
const isConnectionString = process.env.DB_HOST.startsWith('postgres://');

const poolConfig = isConnectionString ? {
    connectionString: process.env.DB_HOST,
    ssl: { rejectUnauthorized: false } // Required for some remote DBs like Supabase/Neon/Easypanel if implied
} : {
    user: process.env.DB_USER,
    host: process.env.DB_HOST,
    database: process.env.DB_NAME,
    password: process.env.DB_PASSWORD,
    port: process.env.DB_PORT,
};

const pool = new Pool(poolConfig);

// Test DB Connection
pool.connect((err, client, release) => {
    if (err) {
        return console.error('Error acquiring client', err.stack);
    }
    client.query('SELECT NOW()', (err, result) => {
        release();
        if (err) {
            return console.error('Error executing query', err.stack);
        }
        console.log('Connected to Database:', result.rows[0]);
    });
});

// Routes
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

// API Endpoint: Register Employee
app.post('/api/register', async (req, res) => {
    const { nombre, apellidos, correo, empleado_no, cargo, fecha_contrato } = req.body;

    // Basic validation
    if (!nombre || !apellidos || !correo || !empleado_no || !cargo || !fecha_contrato) {
        return res.status(400).json({ success: false, message: 'Todos los campos son obligatorios.' });
    }

    try {
        const queryText = `
            INSERT INTO empleados (nombre, apellidos, correo, numero_empleado, cargo, fecha_contrato)
            VALUES ($1, $2, $3, $4, $5, $6)
            RETURNING id;
        `;
        const values = [nombre, apellidos, correo, empleado_no, cargo, fecha_contrato];

        const result = await pool.query(queryText, values);

        res.status(201).json({
            success: true,
            message: `Empleado registrado exitosamente con ID: ${result.rows[0].id}`,
            data: { id: result.rows[0].id, ...req.body }
        });

    } catch (err) {
        console.error('Error executing insert', err);

        if (err.code === '23505') { // Unique constraint violation
            let errorMessage = 'El registro ya existe.';
            if (err.constraint.includes('correo')) errorMessage = 'El correo electrónico ya está registrado.';
            if (err.constraint.includes('numero_empleado')) errorMessage = 'El número de empleado ya está registrado.';
            return res.status(409).json({ success: false, message: errorMessage });
        }

        res.status(500).json({ success: false, message: `Error interno: ${err.message}` });
    }
});

app.listen(port, () => {
    console.log(`Server running at http://localhost:${port}`);
});
