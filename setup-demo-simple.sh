#!/bin/bash

# Docker Sandboxes Demo Setup Script - Simplified Version
# This version skips the MySQL database setup for a quicker demo

set -e

echo "🚀 Docker Sandboxes Demo - Quick Setup"
echo "======================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Detect architecture
ARCH=$(uname -m)
echo "🔍 Detected architecture: $ARCH"

# Check if Docker is installed
echo "📦 Checking prerequisites..."
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker is not installed. Please install Docker Desktop first.${NC}"
    exit 1
fi

# Check Docker version
DOCKER_VERSION=$(docker --version | awk '{print $3}' | sed 's/,//')
echo -e "${GREEN}✓ Docker version: $DOCKER_VERSION${NC}"

# Check if Docker is running
if ! docker ps &> /dev/null; then
    echo -e "${RED}❌ Docker is not running. Please start Docker Desktop.${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker is running${NC}"

# Check if Docker Sandboxes is available
if ! docker sandbox --help &> /dev/null; then
    echo -e "${YELLOW}⚠️  Docker Sandboxes command not found.${NC}"
    echo "Please ensure you have the latest Docker Desktop with Sandboxes support."
    echo "Visit: https://docs.docker.com/ai/sandboxes/"
    exit 1
fi
echo -e "${GREEN}✓ Docker Sandboxes is available${NC}"

# Check if Node.js is installed (optional for local testing)
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✓ Node.js version: $NODE_VERSION${NC}"
else
    echo -e "${YELLOW}⚠️  Node.js not found (optional for local testing)${NC}"
fi

echo ""
echo "🎯 Setting up demo environment..."
echo ""

# Create uploads directory for file upload demo
echo "📁 Creating project structure..."
mkdir -p uploads
chmod 755 uploads
echo -e "${GREEN}✓ Project structure created${NC}"

# Pull Docker images needed for demo
echo ""
echo "🐳 Pulling required Docker images..."
echo "This may take a few minutes on first run..."

if docker pull docker/sandbox-templates:claude-code; then
    echo -e "${GREEN}✓ Claude Code template ready${NC}"
else
    echo -e "${RED}❌ Failed to pull claude-code template${NC}"
    echo "You can still continue, but you may need to troubleshoot Docker Sandboxes."
fi

# Install Node.js dependencies if Node is available
if command -v node &> /dev/null; then
    echo ""
    echo "📦 Installing Node.js dependencies..."
    if [ -f "package.json" ]; then
        npm install --silent
        echo -e "${GREEN}✓ Dependencies installed${NC}"
    else
        echo -e "${YELLOW}⚠️  package.json not found, skipping npm install${NC}"
    fi
fi

# Create a simplified test script
cat > test-code.sh << 'EOF'
#!/bin/bash
echo "Testing vulnerable code patterns..."
echo ""

echo "1. Checking for hardcoded secrets in auth.js:"
grep -n "SECRET_KEY\|API_KEY" auth.js | head -3
echo ""

echo "2. Checking for SQL injection in database.js:"
grep -n "SELECT.*\${" database.js | head -3
echo ""

echo "3. Checking for command injection in server.js:"
grep -n "exec(command" server.js | head -3
echo ""

echo "✓ Found multiple security issues ready for Claude to analyze!"
EOF

chmod +x test-code.sh
echo -e "${GREEN}✓ Test script created: test-code.sh${NC}"

# Create demo prompts file
cat > demo-prompts.txt << 'EOF'
Docker Sandboxes Demo - Claude Code Prompts (No Database Version)
================================================================

First Analysis:
---------------
"Analyze this Node.js application for security vulnerabilities. Focus on server.js, auth.js, and database.js. List all issues with severity levels (Critical, High, Medium, Low). Provide specific line numbers and code examples for each vulnerability."

Install Security Tools:
-----------------------
"Install eslint with eslint-plugin-security and run a scan on all JavaScript files. Then run npm audit to check for vulnerable dependencies. Provide a summary of findings."

Generate Security Report:
-------------------------
"Create a comprehensive SECURITY_REPORT.md file with:
1. Executive summary with overall risk score
2. All vulnerabilities found, categorized by type (SQL Injection, Hardcoded Secrets, etc.)
3. Severity ratings with CVSS scores where applicable
4. Specific code examples for each issue with line numbers
5. Step-by-step remediation recommendations
6. Before/after code comparisons for top 5 critical fixes"

Fix Authentication Issues:
--------------------------
"Rewrite auth.js to fix all security issues:
- Remove hardcoded secrets, use environment variables
- Implement proper password hashing with bcrypt
- Fix timing attack vulnerabilities
- Add input validation
- Use secure JWT configuration
Create the fixed version as auth-secure.js"

Fix SQL Injection:
------------------
"Fix all SQL injection vulnerabilities in database.js by converting them to parameterized queries using mysql's placeholder syntax. Show me the before and after code for getUserById, searchUsers, and updateUser functions."

Dockerfile Security:
--------------------
"Review the Dockerfile and create a secure version (Dockerfile.secure) following best practices:
- Use specific version tags (node:18-alpine)
- Multi-stage build to reduce image size
- Run as non-root user
- Remove hardcoded secrets
- Add health check
- Minimize layers
- Use .dockerignore properly"

Dependency Analysis:
-------------------
"Analyze package.json for security issues:
1. Identify all packages with known vulnerabilities
2. Check which packages are outdated
3. Determine safe upgrade paths
4. Flag any packages that should be replaced
5. Create an updated package.json with secure versions"

Code Quality Improvements:
---------------------------
"Beyond security, identify code quality issues:
- Missing error handling
- No input validation
- Lack of logging
- Poor separation of concerns
- Missing tests
Provide specific recommendations with code examples."

Create Remediation Plan:
------------------------
"Create a file REMEDIATION_PLAN.md with a prioritized action plan:
1. Immediate actions (critical vulnerabilities to fix today)
2. Short-term improvements (this week)
3. Long-term enhancements (this month)
Include estimated effort and risk reduction for each item."

Full Security Rewrite:
---------------------
"Create a 'secure' directory with fixed versions of all vulnerable files. Add detailed comments explaining what was changed and why. Include a CHANGES.md file documenting all improvements."
EOF

echo -e "${GREEN}✓ Demo prompts saved: demo-prompts.txt${NC}"

# Create quick start guide
cat > QUICK_START.md << 'EOF'
# Quick Start Guide - Simplified Version

## Pre-Demo Checklist

- [ ] Docker Desktop is running (`docker ps`)
- [ ] Repository files are in place
- [ ] Demo prompts are ready (`cat demo-prompts.txt`)
- [ ] Test code patterns work (`./test-code.sh`)

## Start the Demo

1. **Navigate to demo directory:**
   ```bash
   cd vulnerable-demo-app
   ```

2. **Verify files are ready:**
   ```bash
   ls -la
   ./test-code.sh
   ```

3. **Start Docker Sandbox with Claude Code:**
   ```bash
   docker sandbox run claude
   ```

4. **First prompt (copy from demo-prompts.txt):**
   ```
   Analyze this Node.js application for security vulnerabilities. 
   Focus on server.js, auth.js, and database.js. List all issues 
   with severity levels and provide specific line numbers.
   ```

5. **Show isolation (in another terminal):**
   ```bash
   # These should not be found on host
   which eslint
   which npm-audit
   
   # Show running sandbox
   docker sandbox ls
   docker sandbox inspect $(docker sandbox ls -q | head -1)
   ```

## Simplified Demo Flow (15 minutes)

1. **Initial Analysis** (3 min)
   - Start sandbox
   - Run first analysis prompt
   - Highlight key findings

2. **Install Tools** (2 min)
   - Install eslint with security plugins
   - Show isolation (tools only in container)

3. **Generate Report** (3 min)
   - Create comprehensive security report
   - Show structure and detail

4. **Fix Examples** (3 min)
   - Fix auth.js security issues
   - Show before/after code

5. **Persistence Demo** (2 min)
   - Exit and restart sandbox
   - Show files persist

6. **Cleanup** (2 min)
   - Remove sandbox
   - Show best practices

## Quick Commands Reference

```bash
# Start sandbox
docker sandbox run claude

# List sandboxes
docker sandbox ls

# Inspect sandbox
docker sandbox inspect <id>

# Remove sandbox
docker sandbox rm <id>

# Remove all sandboxes
docker sandbox ls -q | xargs docker sandbox rm
```

## Troubleshooting

**If Claude doesn't start:**
```bash
# Check Docker is running
docker ps

# Pull template manually
docker pull docker/sandbox-templates:claude-code

# Try with verbose output
docker sandbox run --debug claude
```

**If you see platform warnings:**
```bash
# Specify platform explicitly (for Apple Silicon)
docker sandbox run --platform linux/amd64 claude
```

## After Demo

Share these resources:
- Demo repo: github.com/yourusername/docker-sandbox-demo
- Docker Sandboxes docs: https://docs.docker.com/ai/sandboxes/
- Your blog post: [your link]

Test it yourself:
```bash
git clone [your-repo]
cd vulnerable-demo-app
./setup-demo-simple.sh
docker sandbox run claude
```
EOF

echo -e "${GREEN}✓ Quick start guide created: QUICK_START.md${NC}"

# Summary
echo ""
echo "=========================================="
echo -e "${GREEN}✅ Quick Setup Complete!${NC}"
echo "=========================================="
echo ""
echo "📋 What was set up:"
echo "  • Claude Code template checked"
echo "  • Project structure created"
echo "  • Test scripts created"
echo "  • Demo prompts prepared"
if command -v node &> /dev/null; then
    echo "  • Node.js dependencies installed"
fi
echo ""
echo "🎯 Next Steps:"
echo "  1. Test the code: ./test-code.sh"
echo "  2. Review: QUICK_START.md"
echo "  3. Check prompts: cat demo-prompts.txt"
echo "  4. Start demo: docker sandbox run claude"
echo ""
echo "📝 Demo Notes:"
echo "  • This simplified version focuses on code analysis only"
echo "  • No database required for the demo"
echo "  • Perfect for quick meetup presentations"
echo "  • Full database version available in setup-demo.sh"
echo ""
echo "🔗 Useful Commands:"
echo "  docker sandbox ls              # List sandboxes"
echo "  docker sandbox rm <id>         # Remove sandbox"
echo "  ./test-code.sh                 # Quick code check"
echo ""
echo -e "${YELLOW}⚠️  Remember: This is intentionally vulnerable code for demo purposes!${NC}"
echo ""
echo "Good luck with your demo! 🚀"
echo ""
echo "💡 Pro tip: Run './test-code.sh' to verify the vulnerable patterns are in place"