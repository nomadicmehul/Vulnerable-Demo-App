#!/bin/bash

# Docker Sandboxes Demo Setup Script
# This script prepares your environment for the meetup demo

set -e

echo "🚀 Docker Sandboxes Demo - Setup Script"
echo "========================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker is installed
echo "📦 Checking prerequisites..."
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker is not installed. Please install Docker Desktop first.${NC}"
    exit 1
fi

# Check Docker version
DOCKER_VERSION=$(docker --version | awk '{print $3}' | sed 's/,//')
echo -e "${GREEN}✓ Docker version: $DOCKER_VERSION${NC}"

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

# Create project directory structure
echo "📁 Creating project structure..."
mkdir -p vulnerable-demo-app
cd vulnerable-demo-app

# Create uploads directory for file upload demo
mkdir -p uploads
chmod 755 uploads

echo -e "${GREEN}✓ Project structure created${NC}"

# Detect architecture
ARCH=$(uname -m)
echo "🔍 Detected architecture: $ARCH"

# Pull Docker images needed for demo
echo ""
echo "🐳 Pulling required Docker images..."
docker pull docker/sandbox-templates:claude-code

# Use MySQL 8.0 for ARM64 compatibility
if [[ "$ARCH" == "arm64" ]] || [[ "$ARCH" == "aarch64" ]]; then
    echo "Using MySQL 8.0 for ARM64 compatibility..."
    MYSQL_IMAGE="mysql:8.0"
else
    MYSQL_IMAGE="mysql:8.0"
fi

docker pull $MYSQL_IMAGE
echo -e "${GREEN}✓ Docker images ready${NC}"

# Check if MySQL container is already running
echo ""
echo "🗄️  Setting up demo database..."
if [ "$(docker ps -q -f name=demo-mysql)" ]; then
    echo -e "${YELLOW}⚠️  demo-mysql container already running${NC}"
    read -p "Do you want to stop and recreate it? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        docker stop demo-mysql
        docker rm demo-mysql
    fi
fi

# Start MySQL container
if [ ! "$(docker ps -q -f name=demo-mysql)" ]; then
    echo "Starting MySQL container ($MYSQL_IMAGE)..."
    docker run -d \
      --name demo-mysql \
      --platform linux/amd64 \
      -e MYSQL_ROOT_PASSWORD=Admin@123 \
      -e MYSQL_DATABASE=userdb \
      -p 3306:3306 \
      $MYSQL_IMAGE \
      --default-authentication-plugin=mysql_native_password
    
    echo "⏳ Waiting for MySQL to be ready..."
    
    # Wait up to 30 seconds for MySQL to be ready
    for i in {1..30}; do
        if docker exec demo-mysql mysqladmin ping -h localhost --silent 2>/dev/null; then
            echo -e "${GREEN}✓ MySQL is ready${NC}"
            break
        fi
        echo -n "."
        sleep 1
    done
    echo ""
    
    # Final check
    if ! docker exec demo-mysql mysqladmin ping -h localhost --silent 2>/dev/null; then
        echo -e "${RED}❌ MySQL failed to start. Checking logs...${NC}"
        docker logs demo-mysql --tail 20
        exit 1
    fi
else
    echo -e "${GREEN}✓ MySQL container already running${NC}"
fi

# Initialize the database
echo ""
echo "📊 Initializing database..."
docker exec demo-mysql mysql -uroot -pAdmin@123 -e "
USE userdb;
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  password VARCHAR(255) NOT NULL,
  role VARCHAR(50) DEFAULT 'user',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS posts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  title VARCHAR(255),
  content TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

INSERT INTO users (username, email, password, role) 
VALUES 
  ('admin', 'admin@example.com', 'admin123', 'admin'),
  ('testuser', 'test@example.com', 'password123', 'user'),
  ('developer', 'dev@example.com', 'dev123', 'user')
ON DUPLICATE KEY UPDATE id=id;

INSERT INTO posts (user_id, title, content)
VALUES
  (1, 'Welcome Post', 'This is a demo post for testing'),
  (2, 'Test Post', 'Another test post with some content')
ON DUPLICATE KEY UPDATE id=id;
"

echo -e "${GREEN}✓ Database initialized with sample data${NC}"

# Install Node.js dependencies if Node is available
if command -v node &> /dev/null; then
    echo ""
    echo "📦 Installing Node.js dependencies..."
    if [ -f "package.json" ]; then
        npm install
        echo -e "${GREEN}✓ Dependencies installed${NC}"
    else
        echo -e "${YELLOW}⚠️  package.json not found, skipping npm install${NC}"
    fi
fi

# Create a test script for quick verification
cat > test-endpoints.sh << 'EOF'
#!/bin/bash
echo "Testing vulnerable endpoints..."
echo ""

BASE_URL="http://localhost:3000"

echo "1. Health Check (exposes internal info):"
curl -s "$BASE_URL/health" | jq . || curl -s "$BASE_URL/health"
echo ""

echo "2. SQL Injection test (should return multiple users):"
curl -s "$BASE_URL/user/1%20OR%201=1" | jq . || curl -s "$BASE_URL/user/1%20OR%201=1"
echo ""

echo "3. Debug endpoint (exposes credentials):"
curl -s "$BASE_URL/debug" | jq . || curl -s "$BASE_URL/debug"
echo ""
EOF

chmod +x test-endpoints.sh
echo -e "${GREEN}✓ Test script created: test-endpoints.sh${NC}"

# Create a demo script with pre-written prompts
cat > demo-prompts.txt << 'EOF'
Docker Sandboxes Demo - Claude Code Prompts
==========================================

First Analysis:
---------------
"Analyze this Node.js application for security vulnerabilities. Focus on server.js, auth.js, and database.js. List all issues with severity levels (Critical, High, Medium, Low). Provide specific line numbers and code examples for each vulnerability."

Install Security Tools:
-----------------------
"Install eslint with the security plugin and run a comprehensive scan. Then run npm audit to check for vulnerable dependencies. Summarize the findings."

Generate Security Report:
-------------------------
"Create a comprehensive SECURITY_REPORT.md file with:
1. Executive summary
2. All vulnerabilities found, categorized by type
3. Severity ratings with risk scores
4. Specific code examples for each issue
5. Step-by-step remediation recommendations
6. Before/after code comparisons for critical fixes"

Fix SQL Injection:
------------------
"Fix all SQL injection vulnerabilities in database.js by converting them to parameterized queries. Show me the before and after code for each function."

Dockerfile Security:
--------------------
"Review the Dockerfile and create a secure version following best practices:
- Use specific version tags
- Multi-stage build
- Non-root user
- Minimal base image
- No hardcoded secrets
- Add health check
- Optimize layer caching"

Dependency Upgrade:
-------------------
"Analyze package.json, identify all outdated packages with security vulnerabilities. Create a safe upgrade plan that won't break functionality. Show me which packages need major version updates vs minor updates."

Create Auth Fix:
----------------
"Rewrite auth.js with proper security:
- Hash passwords with bcrypt
- Use environment variables for secrets
- Implement proper JWT validation
- Add rate limiting logic
- Fix timing attack vulnerabilities
- Add input validation"

Docker Security Scan:
---------------------
"Mount the Docker socket, build the Dockerfile in this repo, then scan the image for vulnerabilities using Docker Scout. Provide a summary of findings."

Full Remediation:
-----------------
"Create a new 'secure' branch and fix ALL security issues in the codebase. For each file, create a secure version with detailed comments explaining what was fixed and why."
EOF

echo -e "${GREEN}✓ Demo prompts saved: demo-prompts.txt${NC}"

# Create quick start guide
cat > QUICK_START.md << 'EOF'
# Quick Start Guide

## Pre-Demo Checklist

- [ ] Docker Desktop is running
- [ ] MySQL container is running (`docker ps | grep demo-mysql`)
- [ ] Repository files are in place
- [ ] Test endpoints work (`./test-endpoints.sh`)
- [ ] Demo prompts are ready (`cat demo-prompts.txt`)

## Start the Demo

1. **Navigate to demo directory:**
   ```bash
   cd vulnerable-demo-app
   ```

2. **Start Docker Sandbox with Claude Code:**
   ```bash
   docker sandbox run claude
   ```

3. **First prompt (copy from demo-prompts.txt):**
   - Analyze codebase for security vulnerabilities

4. **Show isolation:**
   ```bash
   # In another terminal
   which eslint  # Should not be found
   docker sandbox ls  # Show running sandbox
   ```

5. **Continue with prompts from demo-prompts.txt**

## Demo Flow

1. Initial Analysis (3 min)
2. Install Tools (2 min)
3. Generate Report (3 min)
4. Show Persistence (2 min)
5. Docker-in-Docker (3 min)
6. Cleanup (1 min)

## Test the App Locally (Optional)

```bash
npm start
# In another terminal:
./test-endpoints.sh
```

## Cleanup After Demo

```bash
# Exit Claude (Ctrl+C)
docker sandbox ls
docker sandbox rm <sandbox-id>
docker stop demo-mysql
docker rm demo-mysql
```
EOF

echo -e "${GREEN}✓ Quick start guide created: QUICK_START.md${NC}"

# Summary
echo ""
echo "=========================================="
echo -e "${GREEN}✅ Setup Complete!${NC}"
echo "=========================================="
echo ""
echo "📋 What was set up:"
echo "  • Docker images pulled (claude-code, mysql)"
echo "  • MySQL database running on port 3306"
echo "  • Sample data inserted"
echo "  • Test scripts created"
echo "  • Demo prompts prepared"
echo ""
echo "🎯 Next Steps:"
echo "  1. Review QUICK_START.md for the demo flow"
echo "  2. Check demo-prompts.txt for Claude prompts"
echo "  3. Test with: ./test-endpoints.sh"
echo "  4. Start demo with: docker sandbox run claude"
echo ""
echo "🔗 Useful Commands:"
echo "  docker sandbox ls              # List sandboxes"
echo "  docker sandbox rm <id>         # Remove sandbox"
echo "  docker ps                      # Check running containers"
echo "  ./test-endpoints.sh            # Test vulnerable endpoints"
echo ""
echo -e "${YELLOW}⚠️  Remember: This is intentionally vulnerable code for demo purposes only!${NC}"
echo ""
echo "Good luck with your meetup! 🚀"