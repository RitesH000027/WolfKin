#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
FRONTEND_DIR="$ROOT_DIR/frontend"
INFRA_DIR="$ROOT_DIR/infra"
TEMPLATE_DIR="$(mktemp -d)"

SPRING_BOOT_VERSION="3.2.0"
DB_USER="wolfkin"
DB_PASS="wolfkin_pass"
DB_NAME="wolfkin_db"
POSTGRES_VERSION="15"
REDIS_VERSION="7"
RABBITMQ_VERSION="3-management"
MINIO_VERSION="latest"

echo "== WolfKin Phase-2 Bootstrap =="
echo "Working folder: $ROOT_DIR"

# make dirs
mkdir -p "$BACKEND_DIR" "$FRONTEND_DIR" "$INFRA_DIR"

# --- Spring Boot starter ---
echo "-> Downloading Spring Boot starter..."
SPRING_ZIP="$TEMPLATE_DIR/wolfkin-backend.zip"
SPRING_URL="https://start.spring.io/starter.zip?type=maven-project&language=java&bootVersion=${SPRING_BOOT_VERSION}&baseDir=wolfkin-backend&groupId=com.wolfkin&artifactId=wolfkin-backend&name=wolfkin-backend&packageName=com.wolfkin.backend&dependencies=web,data-jpa,postgresql,security,lombok,validation,devtools"
curl -sL "$SPRING_URL" -o "$SPRING_ZIP"
unzip -q "$SPRING_ZIP" -d "$TEMPLATE_DIR"
mv "$TEMPLATE_DIR/wolfkin-backend"/* "$BACKEND_DIR"/ || true

# add application.yml
cat > "$BACKEND_DIR/src/main/resources/application.yml" <<EOF
spring:
  datasource:
    url: jdbc:postgresql://postgres:5432/$DB_NAME
    username: $DB_USER
    password: $DB_PASS
  jpa:
    hibernate:
      ddl-auto: update
    show-sql: true

server:
  port: 8080

wolfkin:
  jwt:
    secret: change_this_secret
    expiration-ms: 3600000
EOF

# ensure package path
APP_PKG_DIR="$BACKEND_DIR/src/main/java/com/wolfkin/backend"
mkdir -p "$APP_PKG_DIR"

# Application class
cat > "$APP_PKG_DIR/WolfkinApplication.java" <<'EOF'
package com.wolfkin.backend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class WolfkinApplication {
    public static void main(String[] args) {
        SpringApplication.run(WolfkinApplication.class, args);
    }
}
EOF

# simple Product entity, repo, controller
cat > "$APP_PKG_DIR/model/Product.java" <<'EOF'
package com.wolfkin.backend.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Product {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String sku;
    private String name;
    @Column(length=4096)
    private String description;
    private Integer priceInPaise;
    private Integer stock;
}
EOF

cat > "$APP_PKG_DIR/repository/ProductRepository.java" <<'EOF'
package com.wolfkin.backend.repository;

import com.wolfkin.backend.model.Product;
import org.springframework.data.jpa.repository.JpaRepository;
public interface ProductRepository extends JpaRepository<Product, Long> {}
EOF

cat > "$APP_PKG_DIR/controller/ProductController.java" <<'EOF'
package com.wolfkin.backend.controller;

import com.wolfkin.backend.model.Product;
import com.wolfkin.backend.repository.ProductRepository;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/products")
public class ProductController {
    private final ProductRepository repo;
    public ProductController(ProductRepository repo) { this.repo = repo; }

    @GetMapping
    public List<Product> all() { return repo.findAll(); }

    @PostMapping
    public Product create(@RequestBody Product p) { return repo.save(p); }
}
EOF

# backend Dockerfile
cat > "$BACKEND_DIR/Dockerfile" <<EOF
FROM eclipse-temurin:17-jre
WORKDIR /app
ARG JAR_FILE=target/*.jar
COPY \${JAR_FILE} app.jar
EXPOSE 8080
ENTRYPOINT ["java","-jar","/app/app.jar"]
EOF

cat > "$BACKEND_DIR/build.sh" <<'EOF'
#!/usr/bin/env bash
set -e
./mvnw -DskipTests package
EOF
chmod +x "$BACKEND_DIR/build.sh"

# --- Next.js frontend skeleton (if npx available) ---
echo "-> Creating Next.js frontend skeleton..."
cd "$FRONTEND_DIR"
if command -v npx >/dev/null 2>&1; then
  npx create-next-app@latest . --eslint --tailwind --src-dir --use-npm --skip-install >/dev/null 2>&1 || true
else
  cat > package.json <<'EOF'
{
  "name": "wolfkin-frontend",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start"
  },
  "dependencies": {}
}
EOF
fi
cd "$ROOT_DIR"

# frontend Dockerfile
cat > "$FRONTEND_DIR/Dockerfile" <<'EOF'
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build
FROM node:20-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --from=builder /app/public ./public
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/node_modules ./node_modules
COPY package*.json ./
EXPOSE 3000
CMD ["npm","start"]
EOF

# --- Infra: docker-compose.yml ---
echo "-> Writing docker-compose..."
cat > "$INFRA_DIR/docker-compose.yml" <<EOF
version: '3.8'
services:
  postgres:
    image: postgres:$POSTGRES_VERSION
    environment:
      POSTGRES_DB: $DB_NAME
      POSTGRES_USER: $DB_USER
      POSTGRES_PASSWORD: $DB_PASS
    volumes:
      - pgdata:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  redis:
    image: redis:$REDIS_VERSION
    ports:
      - "6379:6379"

  rabbitmq:
    image: rabbitmq:$RABBITMQ_VERSION
    ports:
      - "5672:5672"
      - "15672:15672"

  minio:
    image: minio/minio:$MINIO_VERSION
    command: server /data --console-address ":9001"
    environment:
      MINIO_ROOT_USER: minioadmin
      MINIO_ROOT_PASSWORD: minioadmin
    ports:
      - "9000:9000"
      - "9001:9001"
    volumes:
      - miniodata:/data

  adminer:
    image: adminer
    restart: always
    ports:
      - 8081:8080

volumes:
  pgdata:
  miniodata:
EOF

cat > "$INFRA_DIR/.env" <<EOF
POSTGRES_DB=$DB_NAME
POSTGRES_USER=$DB_USER
POSTGRES_PASSWORD=$DB_PASS
EOF

# openapi stub and README
cat > "$ROOT_DIR/openapi.yaml" <<'EOF'
openapi: 3.0.3
info:
  title: Wolfkin API
  version: '0.1.0'
servers:
  - url: /api
paths:
  /products:
    get:
      summary: Get products
      responses:
        '200': { description: OK }
    post:
      summary: Create product (admin)
  /auth/register:
    post: { summary: Register user }
  /auth/login:
    post: { summary: Login user }
EOF

cat > "$ROOT_DIR/README.md" <<'EOF'
Wolfkin - Phase 2 scaffold
Folders:
- backend/  (Spring Boot)
- frontend/ (Next.js)
- infra/    (docker-compose)

Quick start:
cd infra && docker compose up -d
cd ../backend && ./mvnw package -DskipTests
cd ../frontend && npm install && npm run dev
EOF

cat > "$ROOT_DIR/.gitignore" <<'EOF'
node_modules/
target/
*.log
.DS_Store
.env
EOF

# git init
cd "$ROOT_DIR"
git init >/dev/null || true
git add .
git commit -m "chore: initial scaffold" >/dev/null || true

# cleanup
rm -rf "$TEMPLATE_DIR"
echo "== Bootstrap complete =="
echo "Run: cd infra && docker compose up -d"
echo "Then build backend and start frontend per README"
