// Database helper functions with SQL Injection vulnerabilities

// Get user by ID - SQL Injection vulnerability
function getUserById(db, userId, callback) {
    // Security Issue #1 - Direct string interpolation (SQL Injection)
    const query = `SELECT * FROM users WHERE id = ${userId}`;

    db.query(query, (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
}

// Create user - Multiple vulnerabilities
function createUser(db, username, email, password, callback) {
    // Security Issue #2 - No input validation
    // Security Issue #3 - Storing passwords in plain text
    // Security Issue #4 - SQL Injection through string concatenation

    const query = `INSERT INTO users (username, email, password, created_at) 
                 VALUES ('${username}', '${email}', '${password}', NOW())`;

    db.query(query, (err, result) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, result);
    });
}

// Update user - SQL Injection vulnerability
function updateUser(db, userId, updates, callback) {
    // Security Issue #5 - Building SQL from user input
    const setClauses = [];
    for (const [key, value] of Object.entries(updates)) {
        setClauses.push(`${key} = '${value}'`); // SQL Injection!
    }

    const query = `UPDATE users SET ${setClauses.join(', ')} WHERE id = ${userId}`;

    db.query(query, (err, result) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, result);
    });
}

// Delete user - SQL Injection vulnerability
function deleteUser(db, userId, callback) {
    // Security Issue #6 - No authorization check before deletion
    // Security Issue #7 - SQL Injection
    const query = `DELETE FROM users WHERE id = ${userId}`;

    db.query(query, (err, result) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, result);
    });
}

// Search users - SQL Injection and information disclosure
function searchUsers(db, searchTerm, callback) {
    // Security Issue #8 - No input sanitization
    // Security Issue #9 - Using LIKE with wildcards from user input
    const query = `SELECT * FROM users WHERE username LIKE '%${searchTerm}%' 
                 OR email LIKE '%${searchTerm}%'`;

    db.query(query, (err, results) => {
        if (err) {
            return callback(err, null);
        }
        // Security Issue #10 - Returning all columns including passwords
        callback(null, results);
    });
}

// Get all users with filters - SQL Injection through ORDER BY
function getAllUsers(db, orderBy, orderDirection, callback) {
    // Security Issue #11 - Dynamic ORDER BY clause from user input
    // This is a common overlooked SQL Injection vector!
    const query = `SELECT * FROM users ORDER BY ${orderBy} ${orderDirection}`;

    db.query(query, (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
}

// Get user statistics - Union-based SQL Injection
function getUserStats(db, userId, callback) {
    // Security Issue #12 - Vulnerable to UNION-based SQL Injection
    const query = `SELECT COUNT(*) as post_count, MAX(created_at) as last_post 
                 FROM posts WHERE user_id = ${userId}`;

    db.query(query, (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results[0]);
    });
}

// Batch user creation - Multiple vulnerabilities
function createBatchUsers(db, users, callback) {
    // Security Issue #13 - No transaction handling
    // Security Issue #14 - SQL Injection in batch operations

    const values = users.map(user =>
        `('${user.username}', '${user.email}', '${user.password}')`
    ).join(',');

    const query = `INSERT INTO users (username, email, password) VALUES ${values}`;

    db.query(query, (err, result) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, result);
    });
}

// Execute raw query - Extremely dangerous
function executeRawQuery(db, sqlQuery, callback) {
    // Security Issue #15 - Allowing arbitrary SQL execution
    // This is essentially giving direct database access!

    db.query(sqlQuery, (err, results) => {
        if (err) {
            // Security Issue #16 - Exposing detailed SQL errors
            return callback({
                message: err.message,
                sql: err.sql,
                sqlMessage: err.sqlMessage
            }, null);
        }
        callback(null, results);
    });
}

// Get user with posts - Nested SQL Injection
function getUserWithPosts(db, userId, callback) {
    // Security Issue #17 - Multiple injection points
    const userQuery = `SELECT * FROM users WHERE id = ${userId}`;

    db.query(userQuery, (err, userResults) => {
        if (err) return callback(err, null);

        if (userResults.length === 0) {
            return callback(null, null);
        }

        const user = userResults[0];
        const postsQuery = `SELECT * FROM posts WHERE user_id = ${userId}`;

        db.query(postsQuery, (err, postResults) => {
            if (err) return callback(err, null);

            user.posts = postResults;
            callback(null, user);
        });
    });
}

// Advanced search with multiple parameters
function advancedSearch(db, filters, callback) {
    // Security Issue #18 - Building WHERE clauses from user input
    const conditions = [];

    if (filters.username) {
        conditions.push(`username LIKE '%${filters.username}%'`);
    }
    if (filters.email) {
        conditions.push(`email LIKE '%${filters.email}%'`);
    }
    if (filters.role) {
        conditions.push(`role = '${filters.role}'`);
    }
    if (filters.dateFrom) {
        conditions.push(`created_at >= '${filters.dateFrom}'`);
    }
    if (filters.dateTo) {
        conditions.push(`created_at <= '${filters.dateTo}'`);
    }

    const whereClause = conditions.length > 0 ?
        'WHERE ' + conditions.join(' AND ') : '';

    const query = `SELECT * FROM users ${whereClause}`;

    db.query(query, (err, results) => {
        if (err) return callback(err, null);
        callback(null, results);
    });
}

// Database initialization with weak security
function initializeDatabase(db, callback) {
    // Security Issue #19 - Creating tables with no constraints
    const createUsersTable = `
    CREATE TABLE IF NOT EXISTS users (
      id INT AUTO_INCREMENT PRIMARY KEY,
      username VARCHAR(255),
      email VARCHAR(255),
      password VARCHAR(255),
      role VARCHAR(50) DEFAULT 'user',
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    )
  `;

    // Security Issue #20 - No unique constraints on username/email
    // Security Issue #21 - No email format validation
    // Security Issue #22 - Storing passwords as VARCHAR (should be hashed)

    db.query(createUsersTable, (err) => {
        if (err) return callback(err);

        // Insert default admin user with weak password
        const insertAdmin = `
      INSERT INTO users (username, email, password, role) 
      VALUES ('admin', 'admin@example.com', 'admin123', 'admin')
      ON DUPLICATE KEY UPDATE id=id
    `;

        db.query(insertAdmin, (err) => {
            if (err) return callback(err);
            callback(null);
        });
    });
}

module.exports = {
    getUserById,
    createUser,
    updateUser,
    deleteUser,
    searchUsers,
    getAllUsers,
    getUserStats,
    createBatchUsers,
    executeRawQuery,
    getUserWithPosts,
    advancedSearch,
    initializeDatabase
};