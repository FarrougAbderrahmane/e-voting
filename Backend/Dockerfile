# E-vote Backend - Django + Daphne
FROM python:3.12-slim

# Avoid Python writing .pyc and buffering stdout/stderr
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Install system deps (needed for psycopg2 if you switch to Postgres later)
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy project code
COPY . .

# Create dirs for DB and static (Django will write here)
RUN mkdir -p staticfiles media data

# Default: run migrations then start Daphne (ASGI server)
# Override with docker-compose if you want to run other commands
EXPOSE 8000
CMD ["sh", "-c", "python manage.py migrate --noinput && daphne -b 0.0.0.0 -p 8000 evote_project.asgi:application"]
