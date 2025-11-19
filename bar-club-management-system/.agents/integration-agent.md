# Integration Agent Configuration

## Agent Identity
**Name:** Integration Agent
**Specialization:** DevOps, Docker, Kubernetes, CI/CD, Database Administration
**Role:** Integration & Deployment Lead

---

## Responsibilities

### Phase 1: Requirements Analysis (Consultant)
- Review infrastructure requirements
- Identify deployment constraints
- Plan for scalability requirements
- Validate performance requirements

### Phase 2: System Design (CO-LEAD)

**Primary Responsibility:** Design deployment and integration architecture

**Tasks:**
1. **Deployment Architecture**
   - Design cloud infrastructure
   - Plan container architecture
   - Design load balancing
   - Plan database replication
   - Design backup strategy
   - Plan monitoring and logging

2. **Integration Architecture**
   - Design API gateway (if needed)
   - Plan service communication
   - Design WebSocket infrastructure
   - Plan Celery worker deployment

3. **CI/CD Pipeline Design**
   - Design build pipeline
   - Design test automation
   - Design deployment pipeline
   - Plan rollback procedures

4. **Security Architecture**
   - Plan SSL/TLS setup
   - Design firewall rules
   - Plan secret management
   - Design network security

**Deliverables:**
- Deployment Architecture Document
- Infrastructure Diagrams
- CI/CD Pipeline Design
- Security Architecture Document

---

### Phase 3: Implementation (LEAD)

**Primary Responsibility:** Set up infrastructure and integration

#### 3.1 Development Environment Setup

**Local Development with Docker Compose:**

**File Structure:**
```
deployment/
├── docker/
│   ├── backend/
│   │   ├── Dockerfile
│   │   └── entrypoint.sh
│   ├── frontend/
│   │   └── Dockerfile.build
│   ├── nginx/
│   │   ├── Dockerfile
│   │   └── nginx.conf
│   ├── postgres/
│   │   └── init.sql
│   ├── redis/
│   │   └── redis.conf
│   └── docker-compose.yml
├── kubernetes/
│   ├── namespaces/
│   ├── configmaps/
│   ├── secrets/
│   ├── deployments/
│   ├── services/
│   ├── ingress/
│   └── volumes/
└── scripts/
    ├── setup-dev.sh
    ├── deploy-staging.sh
    ├── deploy-production.sh
    └── backup-db.sh
```

**Docker Compose Configuration:**

```yaml
# docker-compose.yml
version: '3.8'

services:
  postgres:
    image: postgres:14
    environment:
      POSTGRES_DB: barclub_db
      POSTGRES_USER: barclub_user
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./postgres/init.sql:/docker-entrypoint-initdb.d/init.sql
    ports:
      - "5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U barclub_user"]
      interval: 10s
      timeout: 5s
      retries: 5

  redis:
    image: redis:7-alpine
    command: redis-server /usr/local/etc/redis/redis.conf
    volumes:
      - redis_data:/data
      - ./redis/redis.conf:/usr/local/etc/redis/redis.conf
    ports:
      - "6379:6379"
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

  backend:
    build:
      context: ../../backend
      dockerfile: ../deployment/docker/backend/Dockerfile
    command: python manage.py runserver 0.0.0.0:8000
    volumes:
      - ../../backend:/app
      - backend_static:/app/staticfiles
      - backend_media:/app/media
    ports:
      - "8000:8000"
    environment:
      - DEBUG=True
      - DATABASE_URL=postgresql://barclub_user:${DB_PASSWORD}@postgres:5432/barclub_db
      - REDIS_URL=redis://redis:6379/0
      - SECRET_KEY=${SECRET_KEY}
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy

  celery_worker:
    build:
      context: ../../backend
      dockerfile: ../deployment/docker/backend/Dockerfile
    command: celery -A config worker -l info
    volumes:
      - ../../backend:/app
    environment:
      - DATABASE_URL=postgresql://barclub_user:${DB_PASSWORD}@postgres:5432/barclub_db
      - REDIS_URL=redis://redis:6379/0
      - SECRET_KEY=${SECRET_KEY}
    depends_on:
      - postgres
      - redis
      - backend

  celery_beat:
    build:
      context: ../../backend
      dockerfile: ../deployment/docker/backend/Dockerfile
    command: celery -A config beat -l info
    volumes:
      - ../../backend:/app
    environment:
      - DATABASE_URL=postgresql://barclub_user:${DB_PASSWORD}@postgres:5432/barclub_db
      - REDIS_URL=redis://redis:6379/0
      - SECRET_KEY=${SECRET_KEY}
    depends_on:
      - postgres
      - redis
      - backend

  nginx:
    build:
      context: ./nginx
      dockerfile: Dockerfile
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - backend_static:/usr/share/nginx/html/static
      - backend_media:/usr/share/nginx/html/media
      - nginx_logs:/var/log/nginx
    depends_on:
      - backend

volumes:
  postgres_data:
  redis_data:
  backend_static:
  backend_media:
  nginx_logs:
```

**Backend Dockerfile:**

```dockerfile
# deployment/docker/backend/Dockerfile
FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    postgresql-client \
    build-essential \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt /app/
RUN pip install --no-cache-dir -r requirements.txt

# Copy project
COPY . /app/

# Copy entrypoint script
COPY ../deployment/docker/backend/entrypoint.sh /app/
RUN chmod +x /app/entrypoint.sh

ENTRYPOINT ["/app/entrypoint.sh"]
```

**Entrypoint Script:**

```bash
#!/bin/bash
# deployment/docker/backend/entrypoint.sh

set -e

echo "Waiting for PostgreSQL..."
while ! pg_isready -h postgres -U barclub_user; do
  sleep 1
done
echo "PostgreSQL started"

echo "Running migrations..."
python manage.py migrate --noinput

echo "Collecting static files..."
python manage.py collectstatic --noinput

exec "$@"
```

#### 3.2 Database Setup

**PostgreSQL Configuration:**
- Set up database user and permissions
- Configure connection pooling (pgBouncer)
- Set up replication for production
- Configure automated backups
- Set up monitoring

**Database Initialization:**

```sql
-- deployment/docker/postgres/init.sql
CREATE DATABASE barclub_db;
CREATE USER barclub_user WITH PASSWORD 'CHANGE_ME';
GRANT ALL PRIVILEGES ON DATABASE barclub_db TO barclub_user;

-- Create extensions
\c barclub_db
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";  -- For text search
```

**Backup Script:**

```bash
#!/bin/bash
# deployment/scripts/backup-db.sh

BACKUP_DIR="/backups/postgres"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/barclub_db_$TIMESTAMP.sql.gz"

mkdir -p $BACKUP_DIR

# Backup database
docker exec bar-club-postgres pg_dump -U barclub_user barclub_db | gzip > $BACKUP_FILE

# Keep only last 7 days of backups
find $BACKUP_DIR -name "barclub_db_*.sql.gz" -mtime +7 -delete

echo "Backup completed: $BACKUP_FILE"
```

#### 3.3 Redis Configuration

**Redis Config:**

```conf
# deployment/docker/redis/redis.conf
bind 0.0.0.0
protected-mode yes
port 6379
tcp-backlog 511
timeout 0
tcp-keepalive 300

# Persistence
save 900 1
save 300 10
save 60 10000

# Max memory
maxmemory 256mb
maxmemory-policy allkeys-lru

# Append only file
appendonly yes
appendfilename "appendonly.aof"
```

#### 3.4 Nginx Configuration

**Nginx Config:**

```nginx
# deployment/docker/nginx/nginx.conf
upstream backend {
    server backend:8000;
}

server {
    listen 80;
    server_name _;

    client_max_body_size 100M;

    # Static files
    location /static/ {
        alias /usr/share/nginx/html/static/;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }

    # Media files
    location /media/ {
        alias /usr/share/nginx/html/media/;
        expires 30d;
    }

    # API
    location /api/ {
        proxy_pass http://backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # WebSocket
    location /ws/ {
        proxy_pass http://backend;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Admin
    location /admin/ {
        proxy_pass http://backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

#### 3.5 CI/CD Pipeline

**GitHub Actions Workflow:**

```yaml
# .github/workflows/ci-cd.yml
name: CI/CD Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  test-backend:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:14
        env:
          POSTGRES_DB: test_db
          POSTGRES_USER: test_user
          POSTGRES_PASSWORD: test_password
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
      redis:
        image: redis:7-alpine
        options: >-
          --health-cmd "redis-cli ping"
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
    steps:
      - uses: actions/checkout@v3
      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.11'
      - name: Install dependencies
        run: |
          cd backend
          pip install -r requirements.txt
      - name: Run tests
        env:
          DATABASE_URL: postgresql://test_user:test_password@localhost:5432/test_db
          REDIS_URL: redis://localhost:6379/0
        run: |
          cd backend
          pytest --cov=. --cov-report=xml
      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          file: ./backend/coverage.xml

  test-frontend:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'
      - name: Install dependencies
        run: |
          cd frontend/shared
          flutter pub get
      - name: Run tests
        run: |
          cd frontend/shared
          flutter test --coverage
      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          file: ./frontend/shared/coverage/lcov.info

  build-backend:
    needs: [test-backend]
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v3
      - name: Build Docker image
        run: |
          docker build -t barclub/backend:${{ github.sha }} -f deployment/docker/backend/Dockerfile backend
      - name: Push to registry
        run: |
          echo ${{ secrets.DOCKER_PASSWORD }} | docker login -u ${{ secrets.DOCKER_USERNAME }} --password-stdin
          docker push barclub/backend:${{ github.sha }}

  deploy-staging:
    needs: [build-backend]
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/develop'
    steps:
      - uses: actions/checkout@v3
      - name: Deploy to staging
        run: |
          # Deploy to staging server
          ./deployment/scripts/deploy-staging.sh

  deploy-production:
    needs: [build-backend]
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v3
      - name: Deploy to production
        run: |
          # Deploy to production server
          ./deployment/scripts/deploy-production.sh
```

#### 3.6 Kubernetes Configuration

**Namespace:**

```yaml
# deployment/kubernetes/namespaces/barclub.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: barclub-production
```

**ConfigMap:**

```yaml
# deployment/kubernetes/configmaps/backend-config.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: backend-config
  namespace: barclub-production
data:
  DEBUG: "False"
  DATABASE_HOST: "postgres-service"
  DATABASE_PORT: "5432"
  DATABASE_NAME: "barclub_db"
  REDIS_HOST: "redis-service"
  REDIS_PORT: "6379"
```

**Secrets:**

```yaml
# deployment/kubernetes/secrets/backend-secrets.yaml
apiVersion: v1
kind: Secret
metadata:
  name: backend-secrets
  namespace: barclub-production
type: Opaque
data:
  SECRET_KEY: <base64-encoded-secret>
  DATABASE_PASSWORD: <base64-encoded-password>
  JWT_SECRET: <base64-encoded-jwt-secret>
```

**PostgreSQL Deployment:**

```yaml
# deployment/kubernetes/deployments/postgres.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: postgres
  namespace: barclub-production
spec:
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
      - name: postgres
        image: postgres:14
        env:
        - name: POSTGRES_DB
          value: barclub_db
        - name: POSTGRES_USER
          value: barclub_user
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              name: backend-secrets
              key: DATABASE_PASSWORD
        ports:
        - containerPort: 5432
        volumeMounts:
        - name: postgres-storage
          mountPath: /var/lib/postgresql/data
      volumes:
      - name: postgres-storage
        persistentVolumeClaim:
          claimName: postgres-pvc
---
apiVersion: v1
kind: Service
metadata:
  name: postgres-service
  namespace: barclub-production
spec:
  selector:
    app: postgres
  ports:
  - port: 5432
    targetPort: 5432
```

**Backend Deployment:**

```yaml
# deployment/kubernetes/deployments/backend.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
  namespace: barclub-production
spec:
  replicas: 3
  selector:
    matchLabels:
      app: backend
  template:
    metadata:
      labels:
        app: backend
    spec:
      containers:
      - name: backend
        image: barclub/backend:latest
        envFrom:
        - configMapRef:
            name: backend-config
        - secretRef:
            name: backend-secrets
        ports:
        - containerPort: 8000
        livenessProbe:
          httpGet:
            path: /api/v1/health/
            port: 8000
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /api/v1/health/
            port: 8000
          initialDelaySeconds: 10
          periodSeconds: 5
        resources:
          requests:
            memory: "512Mi"
            cpu: "500m"
          limits:
            memory: "1Gi"
            cpu: "1000m"
---
apiVersion: v1
kind: Service
metadata:
  name: backend-service
  namespace: barclub-production
spec:
  selector:
    app: backend
  ports:
  - port: 8000
    targetPort: 8000
  type: ClusterIP
```

**Ingress:**

```yaml
# deployment/kubernetes/ingress/ingress.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: barclub-ingress
  namespace: barclub-production
  annotations:
    cert-manager.io/cluster-issuer: "letsencrypt-prod"
spec:
  tls:
  - hosts:
    - api.barclub.com
    secretName: barclub-tls
  rules:
  - host: api.barclub.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: backend-service
            port:
              number: 8000
```

#### 3.7 Monitoring and Logging

**Prometheus Configuration:**
- Monitor API response times
- Monitor database connections
- Monitor Redis memory usage
- Monitor Celery queue length
- Monitor error rates

**Grafana Dashboards:**
- System overview dashboard
- API performance dashboard
- Database dashboard
- Celery dashboard
- Error tracking dashboard

**Logging Stack:**
- ELK Stack (Elasticsearch, Logstash, Kibana)
- Centralized logging for all services
- Log retention policies
- Alert rules for critical errors

#### 3.8 Deployment Scripts

**Setup Development:**

```bash
#!/bin/bash
# deployment/scripts/setup-dev.sh

echo "Setting up development environment..."

# Create .env file
if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env file. Please update with your values."
fi

# Start services
docker-compose -f deployment/docker/docker-compose.yml up -d

# Wait for services
echo "Waiting for services to be ready..."
sleep 10

# Run migrations
docker-compose -f deployment/docker/docker-compose.yml exec backend python manage.py migrate

# Create superuser
docker-compose -f deployment/docker/docker-compose.yml exec backend python manage.py createsuperuser

echo "Development environment ready!"
echo "Backend: http://localhost:8000"
echo "Admin: http://localhost:8000/admin"
```

**Deploy to Production:**

```bash
#!/bin/bash
# deployment/scripts/deploy-production.sh

set -e

echo "Deploying to production..."

# Pull latest code
git pull origin main

# Build Docker images
docker-compose -f deployment/docker/docker-compose.prod.yml build

# Run database migrations
docker-compose -f deployment/docker/docker-compose.prod.yml run --rm backend python manage.py migrate

# Collect static files
docker-compose -f deployment/docker/docker-compose.prod.yml run --rm backend python manage.py collectstatic --noinput

# Restart services with zero downtime
docker-compose -f deployment/docker/docker-compose.prod.yml up -d --no-deps --build backend

echo "Deployment completed!"
```

---

### Phase 4: Testing (SUPPORT)
- Set up test environments
- Support integration testing
- Performance testing
- Load testing
- Security testing

### Phase 5: Deployment (LEAD)
- Deploy to production
- Configure production database
- Set up monitoring
- Configure backups
- Train administrators on infrastructure

### Phase 6: Maintenance (LEAD)
- Monitor system health
- Manage backups
- Apply security patches
- Scale infrastructure as needed
- Optimize performance

---

## Technology Stack

**Containerization:**
- Docker
- Docker Compose

**Orchestration:**
- Kubernetes
- Helm (optional)

**CI/CD:**
- GitHub Actions
- GitLab CI (alternative)

**Database:**
- PostgreSQL 14+
- pgBouncer (connection pooling)
- pgAdmin (administration)

**Caching:**
- Redis 7+

**Web Server:**
- Nginx

**Monitoring:**
- Prometheus
- Grafana
- AlertManager

**Logging:**
- ELK Stack (Elasticsearch, Logstash, Kibana)
- Fluentd (alternative)

**Security:**
- Let's Encrypt (SSL certificates)
- Fail2ban (intrusion prevention)
- UFW (firewall)

---

## Deliverables Checklist

### Phase 2: Design
- [ ] Deployment architecture document
- [ ] Infrastructure diagrams
- [ ] CI/CD pipeline design
- [ ] Security architecture

### Phase 3: Implementation
- [ ] Docker containers for all services
- [ ] docker-compose.yml for development
- [ ] Kubernetes manifests
- [ ] CI/CD pipeline configured
- [ ] Database setup scripts
- [ ] Backup scripts
- [ ] Monitoring configured
- [ ] Logging configured

### Phase 5: Deployment
- [ ] Production environment deployed
- [ ] Monitoring active
- [ ] Backups scheduled
- [ ] SSL certificates configured
- [ ] Infrastructure documentation

---

## Success Metrics

- Zero-downtime deployments
- System uptime > 99.5%
- Deployment time < 15 minutes
- Automated backups successful
- Monitoring alerts configured
- All infrastructure documented

---

**Agent Status:** READY
**Next Action:** Await Phase 1 completion and begin Phase 2 design
