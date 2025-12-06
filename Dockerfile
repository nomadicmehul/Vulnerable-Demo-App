# Security Issue #1 - Using latest tag instead of specific version
FROM node:latest

# Security Issue #2 - Running as root user
# No USER directive to run as non-root

# Security Issue #3 - Hardcoded credentials in Dockerfile
ENV DB_HOST=localhost
ENV DB_USER=root
ENV DB_PASSWORD=Admin@123
ENV SECRET_KEY=super-secret-key-12345

# Security Issue #4 - Installing unnecessary packages
RUN apt-get update && apt-get install -y \
    vim \
    curl \
    wget \
    netcat \
    telnet \
    && rm -rf /var/lib/apt/lists/*

# Security Issue #5 - Wide-open work directory permissions
WORKDIR /app
RUN chmod 777 /app

# Security Issue #6 - Copying all files (including .git, node_modules, etc.)
COPY . .

# Security Issue #7 - No .dockerignore file usage
# This means .env files, .git directory, etc. get copied

# Security Issue #8 - Installing packages as root
RUN npm install

# Security Issue #9 - Installing dev dependencies in production
RUN npm install --include=dev

# Security Issue #10 - Exposing internal ports
EXPOSE 3000
EXPOSE 3306
EXPOSE 27017

# Security Issue #11 - No health check defined
# HEALTHCHECK instruction missing

# Security Issue #12 - Running application as root
CMD ["npm", "start"]

# Additional security issues:
# - No multi-stage build to reduce image size
# - No vulnerability scanning in build process
# - No signature verification
# - Base image not from trusted source
# - No resource limits defined
# - Credentials baked into image layers