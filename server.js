const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const morgan = require('morgan');
const mysql = require('mysql');
const { authenticateToken, login } = require('./auth');
const { getUserById, createUser, searchUsers } = require('./database');

const app = express();
const PORT = 3000;

// Middleware
app.use(bodyParser.json());
app.use(cors()); // No origin restrictions - Security Issue #1
app.use(morgan('combined'));

// Hardcoded database configuration - Security Issue #2
const db = mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'Admin@123',  // Hardcoded password in source code!
    database: 'userdb',
    multipleStatements: true  // Security Issue #3 - Allows SQL injection attacks
});

db.connect((err) => {
    if (err) {
        console.error('Database connection failed:', err);
    } else {
        console.log('Connected to MySQL database');
    }
});

// Health check endpoint - exposes internal information
app.get('/health', (req, res) => {
    res.json({
        status: 'running',
        database: db.state, // Security Issue #4 - Exposing internal state
        uptime: process.uptime(),
        environment: process.env, // Security Issue #5 - Exposing all env variables
        version: '1.0.0'
    });
});

// Login endpoint
app.post('/login', (req, res) => {
    login(req, res, db);
});

// User registration - No input validation
app.post('/register', (req, res) => {
    const { username, email, password } = req.body;

    // Security Issue #6 - No input validation or sanitization
    // Security Issue #7 - No password strength requirements
    createUser(db, username, email, password, (err, result) => {
        if (err) {
            // Security Issue #8 - Exposing detailed error messages
            return res.status(500).json({
                error: 'Registration failed',
                details: err.message,
                sqlError: err.sql // Exposing SQL queries!
            });
        }
        res.status(201).json({
            message: 'User created successfully',
            userId: result.insertId
        });
    });
});

// Get user by ID - SQL Injection vulnerability
app.get('/user/:id', authenticateToken, (req, res) => {
    const userId = req.params.id;

    // Security Issue #9 - Direct parameter interpolation (SQL Injection)
    getUserById(db, userId, (err, results) => {
        if (err) {
            return res.status(500).json({ error: err.message });
        }

        if (results.length === 0) {
            return res.status(404).json({ error: 'User not found' });
        }

        // Security Issue #10 - Returning password hash to client
        res.json(results[0]);
    });
});

// Search users - Another SQL Injection point
app.get('/search', authenticateToken, (req, res) => {
    const searchTerm = req.query.q;

    // Security Issue #11 - No input sanitization on search
    searchUsers(db, searchTerm, (err, results) => {
        if (err) {
            return res.status(500).json({ error: err.message });
        }
        res.json(results);
    });
});

// Admin endpoint - Insecure direct object reference
app.get('/admin/users', (req, res) => {
    const isAdmin = req.query.admin; // Security Issue #12 - Client-controlled authorization

    if (isAdmin === 'true') {
        const query = 'SELECT * FROM users';
        db.query(query, (err, results) => {
            if (err) {
                return res.status(500).json({ error: err.message });
            }
            // Security Issue #13 - Returning all user data including passwords
            res.json(results);
        });
    } else {
        res.status(403).json({ error: 'Forbidden' });
    }
});

// File upload endpoint - Path traversal vulnerability
app.post('/upload', authenticateToken, (req, res) => {
    const filename = req.body.filename;
    const content = req.body.content;

    // Security Issue #14 - No path validation (Path Traversal)
    const fs = require('fs');
    const filePath = `./uploads/${filename}`; // Can write to any path!

    fs.writeFileSync(filePath, content);
    res.json({ message: 'File uploaded successfully', path: filePath });
});

// Execute command endpoint - Remote Code Execution vulnerability
app.post('/execute', authenticateToken, (req, res) => {
    const command = req.body.command;

    // Security Issue #15 - CRITICAL: Command injection vulnerability
    const { exec } = require('child_process');
    exec(command, (error, stdout, stderr) => {
        res.json({
            output: stdout,
            error: stderr
        });
    });
});

// Debug endpoint - Should never be in production
app.get('/debug', (req, res) => {
    // Security Issue #16 - Debug endpoint in production
    res.json({
        env: process.env,
        config: {
            dbHost: db.config.host,
            dbUser: db.config.user,
            dbPassword: db.config.password // Exposing credentials!
        },
        headers: req.headers,
        cookies: req.cookies
    });
});

// Error handler - Exposes stack traces
app.use((err, req, res, next) => {
    // Security Issue #17 - Exposing detailed error information
    console.error(err.stack);
    res.status(500).json({
        error: err.message,
        stack: err.stack, // Never expose stack traces in production!
        type: err.constructor.name
    });
});

// Start server
app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);
    console.log('WARNING: This application contains intentional security vulnerabilities!');
    console.log('For demonstration purposes only - DO NOT use in production!');
});

module.exports = app;