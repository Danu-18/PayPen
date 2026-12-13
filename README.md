# PayPen — P2P Digital Wallet & Double-Entry Ledger

PayPen is a sandboxed Peer-to-Peer (P2P) digital wallet web application built with **Laravel 12** (REST API + Sanctum), **Next.js 16** (React 19, TypeScript, Tailwind CSS, RTK Query), and **MySQL (InnoDB)**. It demonstrates double-entry accounting, pessimistic locking, idempotent financial transactions, 4-digit MPIN security, utility bill payments, money requests, a PKR 400,000 monthly incoming limit, and admin governance/reconciliation.

> **Note:** All funds, deposits, cards, and utility bills are simulated for academic demonstration.

---

## Repository Structure

```text
PayPen/
├── backend/          # Laravel 12 API, double-entry ledger engine & PHPUnit tests
├── frontend/         # Next.js 16 App Router UI
├── database/
│   └── paypen.sql    # Ready-to-import phpMyAdmin SQL dump (schema + data)
└── README.md
```

---

## Prerequisites

Ensure the following tools are installed on your machine before starting:

| Tool | Required Version | Tested Version |
| --- | --- | --- |
| **PHP** | `>= 8.2` (with `pdo_mysql`, `pdo_sqlite`, `mbstring`, `openssl`, `bcmath`) | `8.2.12` |
| **Composer** | `>= 2.x` | `2.10.2` |
| **Node.js** | `>= 20.x` | `24.19.0` |
| **npm** | `>= 10.x` | `11.17.0` |
| **MySQL / MariaDB** | MySQL `8.0+` or MariaDB `10.4+` (InnoDB — e.g. XAMPP / Laragon) | MariaDB `10.4.32` |

---

## 1. Backend Setup (`backend/`)

1. Navigate to the backend folder and install PHP dependencies:

   ```bash
   cd backend
   composer install
   ```

2. Create your `.env` file from `.env.example` and generate the Laravel application key:

   ```bash
   cp .env.example .env
   php artisan key:generate
   ```

   *(On Windows PowerShell/CMD if `cp` is unavailable, use `copy .env.example .env`.)*

3. Configure `backend/.env` with your local MySQL and mail settings:

   ```env
   APP_NAME=PayPen
   APP_ENV=local
   APP_DEBUG=true
   APP_URL=http://127.0.0.1:8000
   FRONTEND_URL=http://localhost:3000

   # Database (update DB_USERNAME / DB_PASSWORD to match your local MySQL)
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=paypen
   DB_USERNAME=root
   DB_PASSWORD=

   # Mail — Recommended for local marking (logs verification & reset links to storage/logs/laravel.log)
   MAIL_MAILER=log
   MAIL_FROM_ADDRESS="no-reply@paypen.test"
   MAIL_FROM_NAME="PayPen"
   ```

   > **Email Verification & Password Reset:** Setting `MAIL_MAILER=log` lets you test registration verification and password resets locally without SMTP credentials—just open `backend/storage/logs/laravel.log` and copy the generated link. Alternatively, set `MAIL_MAILER=smtp` and fill in `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, and `MAIL_PASSWORD` (e.g., Mailtrap or a Gmail App Password).

---

## 2. Database Setup (Choose One Option)

Start your local MySQL/MariaDB service and create an empty database named **`paypen`** (e.g., in phpMyAdmin or via `CREATE DATABASE paypen;`). Then choose **either** option below:

### Option A — Import the Provided SQL Dump (`database/paypen.sql`)

Use this option to load the recorded QA demonstration database snapshot (including sample completed transactions):

- **Via phpMyAdmin:** Select the `paypen` database → click **Import** → choose `database/paypen.sql` → click **Import / Go**.
- **Via MySQL CLI** (from the repository root):

  ```bash
  mysql -u root -p paypen < database/paypen.sql
  ```

### Option B — Fresh Laravel Migration & Seeder

Use this option to build all tables from scratch and populate clean demo data via Laravel:

```bash
cd backend
php artisan migrate:fresh --seed
```

This runs all migrations and seeds the admin account, 2 pre-funded demo customers, system/biller wallets, default system limits, and 8 unpaid utility bills with zero ledger drift.

---

## 3. Frontend Setup (`frontend/`)

1. Open a new terminal, navigate to `frontend/`, and install dependencies:

   ```bash
   cd frontend
   npm install
   ```

2. *(Optional)* Create `frontend/.env.local` if your Laravel API runs on a custom host/port (defaults to `http://127.0.0.1:8000/api`):

   ```env
   NEXT_PUBLIC_API_URL=http://127.0.0.1:8000/api
   ```

---

## 4. Running the Project

Start both servers in two separate terminals:

- **Terminal 1 — Laravel API (`http://127.0.0.1:8000`):**

  ```bash
  cd backend
  php artisan serve
  ```

- **Terminal 2 — Next.js Frontend (`http://localhost:3000`):**

  ```bash
  cd frontend
  npm run dev
  ```

Open **[http://localhost:3000](http://localhost:3000)** in your browser.

---

## Demo Accounts & Sandbox Test Data

### Seeded Accounts

| Role | Email | Password | 4-Digit MPIN | Starting Balance |
| --- | --- | --- | --- | --- |
| **Admin** | `admin@paypen.test` | `Admin@1234` | N/A | N/A (Governance Portal) |
| **User (Alice)** | `alice@paypen.test` | `Password@123` | `1234` | `PKR 25,000.00` |
| **User (Bob)** | `bob@paypen.test` | `Password@123` | `5678` | `PKR 10,000.00` |

> **Note:** Starting balances and unpaid bill states above reflect a fresh seed (**Option B**). Importing `database/paypen.sql` (**Option A**) loads the recorded QA demonstration state, including completed sample transactions.

### Sandbox Deposit Test Cards (`/deposit`)

| Card Number | Expiry / CVC | Simulated Result |
| --- | --- | --- |
| `4242424242424242` | Any future date / any 3 digits | **Approved** (credits wallet) |
| `4000000000000002` | Any future date / any 3 digits | **Declined** (`INSUFFICIENT_CARD_FUNDS`) |

### Seeded Utility Bills (`/bills`)

| Category | Biller | Consumer Numbers |
| --- | --- | --- |
| Electricity | K-Electric | `KE-1001`, `KE-1002` |
| Gas | SSGC | `SSGC-2001`, `SSGC-2002` |
| Internet | PTCL | `PTCL-3001`, `PTCL-3002` |
| Mobile Top-Up | Jazz Prepaid | `JAZZ-4001`, `JAZZ-4002` |

---

## Running Automated Tests & Production Build

- **Backend PHPUnit Suite** (runs automatically against in-memory SQLite via `phpunit.xml` — does not alter your MySQL database):

  ```bash
  cd backend
  php artisan test
  ```

- **Frontend Production Build:**

  ```bash
  cd frontend
  npm run build
  ```

---

## Troubleshooting

- **Database connection refused:** Verify MySQL/MariaDB is running on `127.0.0.1:3306` and that `DB_DATABASE=paypen`, `DB_USERNAME`, and `DB_PASSWORD` in `backend/.env` match your local setup.
- **Changes to `backend/.env` not taking effect:** Run `php artisan config:clear` inside `backend/` and restart `php artisan serve`.
- **Verification / Reset emails not arriving:** Ensure `MAIL_MAILER=log` is set in `backend/.env` and check the bottom of `backend/storage/logs/laravel.log` for the clickable URL.
