# WolfKin - E-commerce Backend

A Spring Boot-based e-commerce backend application with PostgreSQL database.

## 📋 Project Status

**Current Phase:** Initial Setup & Product API Implementation

### ✅ Completed

- [x] Spring Boot 4.0.0 application setup
- [x] PostgreSQL database integration
- [x] Docker Compose infrastructure setup
- [x] Product entity, repository, and REST API
- [x] Spring Security configuration
- [x] Database connection issues resolved
- [x] Timezone configuration fixed

## 🏗️ Architecture

```
┌─────────────┐
│   Frontend  │ (To be implemented)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Backend API│ (Spring Boot 4.0.0)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ PostgreSQL  │ (Docker - Port 5433)
└─────────────┘
```

## 🚀 Quick Start

### Prerequisites

- Java 21+
- Maven (or use included `mvnw`)
- Docker & Docker Compose
- Git Bash (for Windows) or any Unix-like terminal

### Setup Instructions

1. **Start Infrastructure Services**
   ```bash
   cd infra
   docker-compose up -d
   ```
   This starts:
   - PostgreSQL 15 on port **5433** (to avoid conflict with local PostgreSQL)
   - Redis 7 on port 6379
   - RabbitMQ 3-management on ports 5672, 15672
   - MinIO on ports 9000, 9001
   - Adminer (database admin) on port 8081

2. **Run Backend Application**
   ```bash
   cd backend
   ./mvnw spring-boot:run
   ```
   The application will start on `http://localhost:8080`

3. **Verify Setup**
   ```bash
   curl http://localhost:8080/api/products
   ```
   Should return: `[]` (empty array initially)

## 🔧 Configuration

### Database Configuration

**File:** `backend/src/main/resources/application.yml`

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5433/wolfkin_db
    username: postgres
    password: postgres
  jpa:
    hibernate:
      ddl-auto: update
    show-sql: true
```

**Note:** PostgreSQL runs on port **5433** (not 5432) to avoid conflicts with local PostgreSQL installations.

### Docker Compose Configuration

**File:** `infra/docker-compose.yml`

- PostgreSQL: Port 5433 (mapped from container port 5432)
- Database: `wolfkin_db`
- User: `postgres`
- Password: `postgres`

## 📡 API Endpoints

### Products API

**Base URL:** `http://localhost:8080/api/products`

#### Get All Products
```bash
GET /api/products
```

**Response:**
```json
[
  {
    "id": 1,
    "sku": "WK-TS-001",
    "name": "Wolfkin Classic Tee",
    "description": "Comfortable cotton tee",
    "priceInPaise": 49900,
    "stock": 200
  }
]
```

#### Create Product
```bash
POST /api/products
Content-Type: application/json
```

**Request Body:**
```json
{
  "sku": "WK-TS-001",
  "name": "Wolfkin Classic Tee",
  "description": "Comfortable cotton tee — unisex, multiple sizes",
  "priceInPaise": 49900,
  "stock": 200
}
```

**Example (Git Bash):**
```bash
curl -X POST http://localhost:8080/api/products \
  -H "Content-Type: application/json" \
  -d "{\"sku\":\"WK-TS-001\",\"name\":\"Wolfkin Classic Tee\",\"description\":\"Comfortable cotton tee\",\"priceInPaise\":49900,\"stock\":200}"
```

**Example (PowerShell):**
```powershell
$json = '{"sku":"WK-TS-001","name":"Wolfkin Classic Tee","description":"Comfortable cotton tee","priceInPaise":49900,"stock":200}'
Invoke-RestMethod -Uri http://localhost:8080/api/products -Method POST -Body $json -ContentType 'application/json'
```

## 🐛 Issues Resolved

### 1. Database Port Conflict
**Problem:** Local PostgreSQL service was running on port 5432, conflicting with Docker container.

**Solution:** Changed Docker PostgreSQL port mapping from `5432:5432` to `5433:5432` in `docker-compose.yml` and updated `application.yml` to use port 5433.

### 2. Timezone Configuration Error
**Problem:** PostgreSQL 15 doesn't recognize "Asia/Calcutta" timezone identifier.

**Error:** `FATAL: invalid value for parameter "TimeZone": "Asia/Calcutta"`

**Solution:** Set JVM default timezone to UTC in `WolfkinBackendApplication.java`:
```java
TimeZone.setDefault(TimeZone.getTimeZone("UTC"));
```

### 3. Spring Security 403 Forbidden
**Problem:** POST requests were being blocked by Spring Security.

**Solution:** Created `SecurityConfig.java` to:
- Disable CSRF for API endpoints
- Permit all requests to `/api/**`
- Disable form login and basic auth

## 📁 Project Structure

```
WolfKin/
├── backend/
│   ├── src/
│   │   └── main/
│   │       ├── java/com/wolfkin/wolfkin_backend/
│   │       │   ├── config/
│   │       │   │   └── SecurityConfig.java      # Spring Security config
│   │       │   ├── controller/
│   │       │   │   └── ProductController.java    # REST API endpoints
│   │       │   ├── model/
│   │       │   │   └── Product.java             # JPA entity
│   │       │   ├── repository/
│   │       │   │   └── ProductRepository.java   # Spring Data JPA
│   │       │   └── WolfkinBackendApplication.java
│   │       └── resources/
│   │           └── application.yml              # Configuration
│   └── pom.xml
├── infra/
│   └── docker-compose.yml                       # Infrastructure services
└── README.md
```

## 🛠️ Technology Stack

- **Framework:** Spring Boot 4.0.0
- **Java:** 21
- **Database:** PostgreSQL 15
- **ORM:** Hibernate 7.1.8 (via Spring Data JPA)
- **Security:** Spring Security
- **Build Tool:** Maven
- **Containerization:** Docker & Docker Compose

## 🔐 Security Configuration

The application uses Spring Security with the following configuration:

- **CSRF:** Disabled for API endpoints
- **Authentication:** Not required for `/api/**` endpoints (development mode)
- **Form Login:** Disabled
- **Basic Auth:** Disabled

**⚠️ Note:** This configuration is for development only. Production deployment requires proper authentication and authorization.

## 📝 Database Schema

### Product Table

Automatically created by Hibernate (`ddl-auto: update`):

| Column          | Type    | Description                    |
|----------------|---------|--------------------------------|
| id              | BIGINT  | Primary key (auto-generated)   |
| sku             | VARCHAR | Stock Keeping Unit             |
| name            | VARCHAR | Product name                   |
| description     | VARCHAR | Product description (max 4096) |
| price_in_paise  | INTEGER | Price in paise (1 rupee = 100 paise) |
| stock           | INTEGER | Available stock quantity       |

## 🧪 Testing

### Manual API Testing

**Get all products:**
```bash
curl http://localhost:8080/api/products
```

**Create a product:**
```bash
curl -X POST http://localhost:8080/api/products \
  -H "Content-Type: application/json" \
  -d '{"sku":"TEST-001","name":"Test Product","description":"Test","priceInPaise":10000,"stock":50}'
```

## 🚧 Next Steps

- [ ] Implement authentication (JWT)
- [ ] Add user management
- [ ] Implement order management
- [ ] Add payment integration
- [ ] Implement file upload (MinIO/S3)
- [ ] Add frontend application
- [ ] Add comprehensive tests
- [ ] Set up CI/CD pipeline

## 📚 Additional Resources

- **Database Admin UI:** http://localhost:8081 (Adminer)
- **RabbitMQ Management:** http://localhost:15672
- **MinIO Console:** http://localhost:9001

## 👥 Development

### Useful Commands

**Start all services:**
```bash
cd infra && docker-compose up -d
```

**Stop all services:**
```bash
cd infra && docker-compose down
```

**View logs:**
```bash
cd infra && docker-compose logs -f postgres
```

**Rebuild backend:**
```bash
cd backend && ./mvnw clean package
```

## 📄 License

[Add your license here]

---

**Last Updated:** November 21, 2025
