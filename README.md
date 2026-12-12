# Microshop – Microservices E-Commerce Platform

A containerized e-commerce application built with five application services: an API Gateway and four microservices, a frontend, PostgreSQL, and Redis.

## Architecture

```text
 Browser (frontend/)
       |
       | HTTP / REST
       v
 +------------------+
 |     Gateway      |
 | JWT / Routing    |
 | Rate Limiting    |
 +------------------+
       |
       +---------- User Service -------- PostgreSQL (users_db)
       |
       +---------- Product Service ----- PostgreSQL (products_db)
       |                    |
       |                    +----------- Stock Reservation
       |
       +---------- Order Service ------- PostgreSQL (orders_db)
       |                    |
       |                    +----------- Product Service
       |
       +---------- Notification Service - PostgreSQL (notifications_db)
                              ^
                              |
                         Redis Streams

 Redis:
 - Application Cache
 - Token Revocation
 - Rate Limiting
 - Login Protection
 - Event Streaming
```

## Technology Stack

| Component | Technology |
|---|---|
| Backend | Node.js |
| Frontend | HTML, CSS, Vanilla JavaScript |
| Database | PostgreSQL 16 |
| Cache & Messaging | Redis 7 |
| Authentication | JWT + bcrypt |
| Containers | Docker |
| Orchestration | Docker Compose |
| Browser Testing | Playwright |
| Automated Testing | Node.js Test Runner |

## Microservices

| Service | Responsibility | Database |
|---|---|---|
| Gateway | API routing, JWT verification, rate limiting, frontend hosting | None |
| User Service | Registration, authentication, profiles, admin management | users_db |
| Product Service | Product catalogue, admin CRUD, stock reservation | products_db |
| Order Service | Order creation, cancellation, inventory coordination | orders_db |
| Notification Service | Asynchronous event consumption and notifications | notifications_db |

### Redis Integration

Redis is used for:

- Cache-aside caching.
- JWT token revocation.
- Login brute-force protection.
- API rate limiting.
- Redis Streams for asynchronous event processing.
- Notification unread-count caching.
- Idempotency support.

### Event-Driven Communication

The application uses Redis Streams with a consumer group for asynchronous notifications.

Supported domain events include:

- `user.registered`
- `order.created`
- `order.cancelled`
- `product.created`

The notification service consumes events and persists the resulting notifications in PostgreSQL.

## Project Structure

```text
Micro-service-project-route/
│
├── compose.yaml
├── .env.example
├── .gitignore
├── .dockerignore
├── README.md
│
├── frontend/
│   ├── index.html
│   ├── app.js
│   └── styles.css
│
├── infra/
│   └── postgres/
│       └── init.sql
│
├── services/
│   ├── gateway/
│   │   ├── Dockerfile
│   │   └── src/
│   ├── user-service/
│   ├── product-service/
│   ├── order-service/
│   └── notification-service/
│
├── shared/
│   └── lib/
│
├── scripts/
│   ├── run-local.sh
│   ├── test.sh
│   └── sync-shared.sh
│
└── tests/
    ├── package.json
    ├── package-lock.json
    ├── e2e.test.js
    └── ui.test.js
```

Each service contains its own copy of shared libraries so it can be built independently.

After modifying `shared/lib/`, run:

```bash
./scripts/sync-shared.sh
```

## Running with Docker Compose

### Prerequisites

- Docker Engine
- Docker Compose V2

### 1. Configure environment variables

Create your local environment file:

```bash
cp .env.example .env
```

Edit `.env` and configure strong, unique values for:

- POSTGRES_PASSWORD
- JWT_SECRET
- INTERNAL_TOKEN
- ADMIN_PASSWORD

Never commit `.env` to Git.

### 2. Build and start the application

```bash
docker compose up --build -d
```

Check service status:

```bash
docker compose ps
```

### 3. Access the application

Open:

http://localhost:8080

The initial administrator account is configured through:

- `ADMIN_EMAIL`
- `ADMIN_PASSWORD`

The administrator is seeded when the account does not already exist. Changing these environment variables does not automatically update an existing administrator account in the persistent database.

### 4. Health checks

Gateway health:

```bash
curl http://localhost:8080/health
```

Aggregated application health:

```bash
curl http://localhost:8080/api/health
```

### 5. Stop the application

```bash
docker compose down
```

## Network Exposure

Host-published ports are bound to `127.0.0.1`:

| Component | Host Port | Binding |
|---|---:|---|
| Gateway | 8080 | 127.0.0.1 |
| PostgreSQL | 5432 | 127.0.0.1 |
| Redis | 6379 | 127.0.0.1 |
| Product Service | 3002 | 127.0.0.1 |

The remaining microservices communicate through the internal Docker bridge network.

## Automated Testing

The project includes API integration tests and frontend browser tests.

### Prerequisites

The Docker Compose application must be running.

Install test dependencies:

```bash
npm ci --prefix tests
```

Install the Playwright Chromium browser:

```bash
cd tests
npx playwright install chromium
cd ..
```

### Run the complete test suite

```bash
./scripts/test.sh
```

The script loads environment variables from `.env` and executes both test suites.

### API and Integration Tests

`tests/e2e.test.js`

21 automated tests covering:

- Service health and database connectivity.
- Frontend delivery.
- Gateway security and internal route protection.
- Authentication and authorization.
- Registration and login validation.
- Redis caching and invalidation.
- Product catalogue and administration.
- Order creation and stock reservation.
- Insufficient stock handling.
- Idempotency.
- Order ownership and isolation.
- Order cancellation and stock restoration.
- Concurrent order handling and overselling protection.
- Asynchronous notifications through Redis Streams.
- Notification access control.
- JWT revocation on logout.
- Redis-backed rate limiting.

### Frontend Browser Tests

`tests/ui.test.js`

3 browser tests using Playwright and Chromium:

1. Customer journey: registration, shopping, checkout, notifications, cancellation, and logout.
2. Administrator journey: login, product creation, and product visibility.
3. Invalid password handling and frontend JavaScript error checks.

### Expected Test Results

| Test Suite | Tests |
|---|---:|
| API & Integration | 21 |
| Frontend Browser | 3 |
| **Total** | **24** |

All tests are expected to pass.

## Running Without Docker

The project also provides a local execution script.

### Prerequisites

- Node.js 20+
- PostgreSQL 14+
- Redis Server

Start the application:

```bash
./scripts/run-local.sh
```

Start the application and execute the API test suite:

```bash
./scripts/run-local.sh --test
```

## API Reference

All endpoints are accessed through the Gateway.

| Method | Endpoint | Authorization |
|---|---|---|
| POST | `/api/users/register` | Public |
| POST | `/api/users/login` | Public |
| POST | `/api/users/logout` | User |
| GET | `/api/users/me` | User |
| PATCH | `/api/users/me` | User |
| GET | `/api/users` | Admin |
| GET | `/api/products` | Public |
| GET | `/api/products/:id` | Public |
| POST | `/api/products` | Admin |
| PATCH | `/api/products/:id` | Admin |
| DELETE | `/api/products/:id` | Admin |
| POST | `/api/orders` | User |
| GET | `/api/orders` | User |
| GET | `/api/orders/:id` | Owner / Admin |
| POST | `/api/orders/:id/cancel` | User |
| GET | `/api/notifications` | User |
| GET | `/api/notifications/unread-count` | User |
| POST | `/api/notifications/:id/read` | User |
| POST | `/api/notifications/read-all` | User |
| GET | `/api/health` | Public |

Order creation supports the optional `Idempotency-Key` header.

---

## Security Notes

- Environment secrets are stored in `.env`.
- `.env` is excluded from Git.
- `.env.example` contains placeholders only.
- Internal services communicate through the Docker network.
- Gateway authentication uses JWT.
- Passwords are stored using bcrypt hashing.
- Redis supports token revocation and login protection.
- Rate limiting is applied at the Gateway.

**Never commit production credentials, private keys, or real environment secrets to the repository.**
