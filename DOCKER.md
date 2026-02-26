# Running E-vote Secure with Docker

This guide helps you run the full project (Frontend + Backend + Redis) using Docker Desktop.

## What you need

- **Docker Desktop** installed and running on your PC ([Download](https://www.docker.com/products/docker-desktop/))
- This project on your machine

## One-time setup

### 1. Create the Backend `.env` file

Docker needs a few settings from the Backend. If you don’t have `Backend/.env` yet:

1. Open the `Backend` folder.
2. Copy `Backend/.env.example` to `Backend/.env`.
3. Edit `Backend/.env` and set at least:
   - `SECRET_KEY` — use a long random string (e.g. `my-super-secret-key-change-in-production-12345`).
   - Leave the rest as in the example, or adjust if you already had a working setup.

Docker will override some values (Redis host, CORS, etc.) when running.

## Run the project

1. **Open a terminal** in the project root (the folder that contains `Backend`, `Frontend`, and `docker-compose.yml`).

2. **Start everything:**
   ```bash
   docker compose up --build
   ```
   - First time this will download images and build the app (can take a few minutes).
   - When you see the backend and frontend logs running, you’re ready.

3. **Open the app in your browser:**
   - **App (frontend):** [http://localhost](http://localhost)
   - **Django Admin (optional):** [http://localhost:8000/admin](http://localhost:8000/admin) — use this after creating a superuser (see step 4).

4. **Create an admin user (first time):**
   ```bash
   docker compose exec backend python manage.py createsuperuser
   ```
   Enter username, email, and password when asked. You can then use this to log in to the app or the Django admin.

## Useful commands

| What you want to do        | Command |
|----------------------------|--------|
| Start the app              | `docker compose up --build` |
| Start in background        | `docker compose up -d --build` |
| Stop the app               | `docker compose down` |
| View logs                  | `docker compose logs -f` |
| Run migrations             | `docker compose exec backend python manage.py migrate` |
| Create superuser           | `docker compose exec backend python manage.py createsuperuser` |
| Open a shell in backend    | `docker compose exec backend sh` |

## If something goes wrong

- **“Cannot connect to Docker”**  
  Make sure Docker Desktop is running (you should see its icon in the system tray).

- **Port 80 already in use**  
  Another program is using port 80. Either stop it or change the frontend port in `docker-compose.yml`, e.g. `"8080:80"` under `frontend` → `ports`, then open [http://localhost:8080](http://localhost:8080).

- **Backend or frontend won’t start**  
  Run `docker compose down` and then `docker compose up --build` again. If it still fails, check the printed error and ensure `Backend/.env` exists and has a valid `SECRET_KEY`.

## What runs in Docker

- **frontend** — React app built and served with nginx on port 80.  
  The browser talks only to the frontend; the frontend proxies `/api` to the backend.

- **backend** — Django app (Daphne) + migrations.  
  It uses the same code as when you run it locally, with Redis and database path set for Docker.

- **redis** — Used by the backend for real-time features (e.g. WebSockets).  
  No need to install Redis on your PC when using Docker.

Database (SQLite) and uploads are stored in a Docker volume so they persist between restarts.
