# ============================
# Docker Masterclass: Ultimate Full 
# Covers Beginner -> Advanced -> Multi-Stage -> Best Practices -> Multi-Service Setup
# ============================

# ============================================
# STAGE 1: BASE IMAGE SETUP
# ============================================
FROM ubuntu:22.04 AS base

LABEL maintainer="wealthexample@example.com"
LABEL description="Docker Masterclass Ultimate"
LABEL version="2.0"

# Environment Variables
ENV APP_NAME=UltimateApp
ENV APP_VERSION=2.0
ENV LANG=C.UTF-8
ENV PATH=$PATH:/usr/local/bin

# Install base dependencies
RUN apt-get update && apt-get install -y \
    curl wget git vim python3 python3-pip nodejs npm openjdk-17-jdk build-essential net-tools iputils-ping \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# ============================================
# STAGE 2: COPY SOURCE AND CONFIG
# ============================================
COPY . /app
RUN mkdir -p /app/logs /app/data /app/config
COPY config/ /app/config/

# ============================================
# STAGE 3: INSTALL DEPENDENCIES
# ============================================
RUN if [ -f requirements.txt ]; then pip3 install --no-cache-dir -r requirements.txt; fi
RUN if [ -f package.json ]; then npm install; fi

# ============================================
# STAGE 4: NON-ROOT USER
# ============================================
RUN useradd -m -s /bin/bash appuser \
    && chown -R appuser:appuser /app
USER appuser

# ============================================
# STAGE 5: ENV CONFIG + SECRETS HANDLING
# ============================================
ENV APP_ENV=development
ENV SECRET_KEY=supersecret

# ============================================
# STAGE 6: HEALTHCHECK & MONITORING
# ============================================
HEALTHCHECK --interval=20s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -f http://localhost:5000/health || exit 1

# ============================================
# STAGE 7: ENTRYPOINT AND CMD
# ============================================
ENTRYPOINT ["python3"]
CMD ["app.py"]

# ============================================
# STAGE 8: EXPOSE PORTS
# ============================================
EXPOSE 5000 8080 3000

# ============================================
# STAGE 9: LOGGING BEST PRACTICES
# ============================================
ENV LOG_DIR=/app/logs
ENV APP_LOG=$LOG_DIR/app.log
RUN touch $APP_LOG

# ============================================
# STAGE 10: MULTI-STAGE BUILD (Lightweight final image)
# ============================================
# Build heavy artifacts in builder, copy only final binaries to lightweight alpine image
# FROM golang:1.21 AS builder
# WORKDIR /src
# COPY goapp/ .
# RUN go build -o myapp
# FROM alpine:latest
# WORKDIR /app
# COPY --from=builder /src/myapp /app/myapp
# CMD ["/app/myapp"]

# ============================================
# STAGE 11: ADVANCED NETWORKING & MULTI-CONTAINER READY
# ============================================
# Use environment variables to configure ports for multiple services
ENV DB_HOST=db
ENV DB_PORT=5432

# ============================================
# STAGE 12: FINAL CLEANUP
# ============================================
USER root
RUN apt-get purge -y build-essential && apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/*

# ============================================
# STAGE 13: DOCUMENTATION INSIDE IMAGE
# ============================================
RUN echo "Docker Masterclass Image: $APP_NAME version $APP_VERSION" > /app/README_MASTERCLASS.txt

# ============================================
# STAGE 14: BUILD & RUN INSTRUCTIONS
# ============================================
# docker build -t ultimate-masterclass:2.0 .
# docker run -d -p 5000:5000 -p 8080:8080 ultimate-masterclass:2.0
# docker ps
# docker logs <container_id>
# docker stop <container_id>

# ============================================
# STAGE 15: OPTIONAL ADVANCED SETUP
# ============================================
# Example docker-compose service setup:
# version: '3.9'
# services:
#   app:
#     build: .
#     ports:
#       - '5000:5000'
#       - '8080:8080'
#     environment:
#       APP_ENV: production
#       SECRET_KEY: supersecret
#     depends_on:
#       - db
#   db:
#     image: postgres:15
#     environment:
#       POSTGRES_USER: user
#       POSTGRES_PASSWORD: password
#       POSTGRES_DB: appdb