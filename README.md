# Vulnerable Demo Application

> ⚠️ **WARNING**: This application contains intentional security vulnerabilities for educational purposes. **DO NOT** deploy this in any production environment or expose it to the internet!

## Purpose

This application is designed to demonstrate Docker Sandboxes functionality at meetups and conferences. It contains **50+ intentional security vulnerabilities** across different categories that can be detected by AI-powered security analysis tools like Claude Code or Gemini CLI running in Docker Sandboxes.

## Prerequisites

- Docker Desktop 4.50 or later
- Node.js 14+ (for local testing)
- MySQL 5.7+ (optional, for database testing)
- Claude Code or Gemini CLI similar AI agent

## Quick Start

### Option 1: Simplified Setup (No Database)

```bash
# Clone and setup
git clone https://github.com/nomadicmehul/vulnerable-demo-app.git
cd vulnerable-demo-app
chmod +x setup-demo-simple.sh
./setup-demo-simple.sh

# Start the demo
docker sandbox run claude
docker sandbox run gemini
```

This version focuses on code analysis without requiring a database, perfect for quick meetup demos.

### Option 2: Full Setup (With Database)

```bash
chmod +x setup-demo.sh
./setup-demo.sh
```

#### Environment Variables

**Note:** This simplified demo does **not require** a database or environment variables!

The vulnerable code has **hardcoded credentials** (which is one of the security issues Claude or Gemini will find). This is intentional for demonstration purposes.

If you want to run the app locally (optional):
- The hardcoded database credentials are in `server.js`
- You don't need to set up a `.env` file
- Claude or Gemini will identify these hardcoded secrets as vulnerabilities

**Note for Apple Silicon (M1/M2/M3) users:** The setup script automatically detects ARM64 and uses MySQL 8.0 which has native ARM64 support.

### Manual Setup (If Scripts Fail)

```bash
# Just install dependencies
npm install

# Start Docker Sandbox with Claude Code OR Gemini CLI
docker sandbox run claude
docker sandbox run gemini
```

## Security Vulnerabilities Catalog

This application contains the following types of vulnerabilities:

### 1. SQL Injection (12 instances)
- Direct string interpolation in queries
- Dynamic ORDER BY clauses
- UNION-based injection points
- Batch operations without sanitization

### 2. Authentication & Authorization (15 instances)
- Hardcoded credentials
- Weak JWT secrets
- Plain text password storage
- User enumeration
- No rate limiting
- Client-controlled authorization

### 3. Sensitive Data Exposure (10 instances)
- Passwords in API responses
- Environment variables exposed
- Stack traces in error responses
- Database configuration leaks
- Internal state information

### 4. Command Injection (2 instances)
- Direct command execution endpoint
- No input validation on system calls

### 5. Path Traversal (1 instance)
- Unrestricted file upload paths

### 6. Insecure Dependencies (8 instances)
- Outdated packages with known CVEs
- Unnecessary development dependencies

### 7. Docker Security Issues (12 instances)
- Running as root
- Hardcoded secrets in Dockerfile
- Latest tag usage
- No health checks
- Wide-open permissions

### 8. Information Disclosure (10 instances)
- Debug endpoints
- Detailed error messages
- SQL query exposure
- Server fingerprinting

## Demo Scenarios

### Scenario 1: Basic Security Scan

```bash
# Start Docker Sandbox with Claude Code OR Gemini CLI
docker sandbox run claude
docker sandbox run gemini

# Inside Claude or Gemini, run:
# "Analyze this codebase for security vulnerabilities and create a report"
```

### Scenario 2: Automated Remediation

```bash
# "Fix the SQL injection vulnerabilities in database.js using parameterized queries"
```

### Scenario 3: Dependency Analysis

```bash
# "Audit all dependencies, identify vulnerable packages, and suggest upgrades"
```

### Scenario 4: Docker Security Hardening

```bash
# "Review the Dockerfile and rewrite it following security best practices"
```

## API Endpoints

### Public Endpoints
- `GET /health` - Health check (exposes internal info)
- `POST /login` - User login (SQL injection)
- `POST /register` - User registration (no validation)

### Authenticated Endpoints
- `GET /user/:id` - Get user by ID (SQL injection)
- `GET /search?q=term` - Search users (SQL injection)
- `POST /upload` - Upload file (path traversal)
- `POST /execute` - Execute command (RCE vulnerability!)

### Admin Endpoints
- `GET /admin/users?admin=true` - Get all users (insecure auth)
- `GET /debug` - Debug information (should never exist!)

## Expected Claude or Gemini Analysis

When you run Claude Code Or Gemini CLI in a Docker Sandbox on this codebase, it should identify:

1. **Critical Issues**:
   - Command injection in `/execute` endpoint
   - Multiple SQL injection vulnerabilities
   - Hardcoded credentials
   - Path traversal in file upload

2. **High Priority**:
   - Plain text password storage
   - Weak JWT configuration
   - Missing authentication on sensitive endpoints
   - Exposure of sensitive data

3. **Medium Priority**:
   - Outdated dependencies
   - Docker security issues
   - Missing input validation
   - Information disclosure

4. **Best Practice Violations**:
   - No rate limiting
   - Missing CORS configuration
   - Debug endpoints in production
   - Verbose error messages

## Docker Sandbox Demo Flow

1. **Start the sandbox**:
   ```bash
   cd vulnerable-demo-app
   docker sandbox run claude  OR
   docker sandbox run gemini
   ```

2. **First analysis**:
   ```
   You: "Analyze this Node.js application for security vulnerabilities. 
   Prioritize by severity and provide specific code examples."
   ```

3. **Dependency audit**:
   ```
   You: "Run npm audit and analyze the results. 
   Suggest safe upgrade paths."
   ```

4. **Install security tools**:
   ```
   You: "Install eslint with security plugins and run a comprehensive scan."
   ```

5. **Generate report**:
   ```
   You: "Create a detailed SECURITY_REPORT.md with all findings, 
   remediation steps, and before/after code examples."
   ```

6. **Docker analysis**:
   ```
   You: "Review the Dockerfile and create a secure version 
   using multi-stage builds and non-root user."
   ```

## Cleanup

```bash
# Stop and remove the demo MySQL container (if using full setup)
docker stop demo-mysql
docker rm demo-mysql

# Remove the Docker Sandbox
docker sandbox ls
docker sandbox rm <sandbox-id>
```

## Platform-Specific Notes

### Apple Silicon (M1/M2/M3 Macs)
- The setup script automatically uses MySQL 8.0 for ARM64 compatibility
- Claude Code and Gemini CLI template works natively on ARM64
- If you see platform warnings, they're usually safe to ignore for demos

### Intel Macs / Linux
- MySQL 5.7 or 8.0 both work fine
- No special considerations needed

### Windows (WSL2)
- Make sure Docker Desktop is configured to use WSL2 backend
- Run scripts in WSL2 terminal for best compatibility
- Paths may need Windows-style formatting for volume mounts

## Troubleshooting

### "no matching manifest for linux/arm64"
This means you're on Apple Silicon and the image doesn't support ARM64. Solutions:
```bash
# Use the simplified setup (no database required)
./setup-demo-simple.sh

# OR force platform emulation (slower but works)
docker run --platform linux/amd64 ...
```

### "Docker Sandboxes command not found"
Update Docker Desktop to the latest version that includes Sandboxes support.

### "Cannot connect to Docker daemon"
Make sure Docker Desktop is running:
```bash
# Check Docker status
docker ps

# Start Docker Desktop if needed (Mac)
open -a Docker
```

## Learning Resources

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [Docker Security Best Practices](https://docs.docker.com/develop/security-best-practices/)
- [Node.js Security Best Practices](https://nodejs.org/en/docs/guides/security/)
- [SQL Injection Prevention Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html)

## Contributing

Found more vulnerabilities to add? Create a pull request! This is meant to be a comprehensive learning tool.

## License

MIT License - Free to use for educational purposes

## Disclaimer

This application is intentionally vulnerable and should NEVER be used in production. The authors are not responsible for any misuse of this code. Use only in isolated, educational environments like Docker Sandboxes.

---

**Created for Docker Sandboxes Meetup Demo by Mehul Patel**  
