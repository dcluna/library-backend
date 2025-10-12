#!/bin/bash
set -e

# Wait for PostgreSQL to be ready
until PGPASSWORD=$POSTGRES_PASSWORD psql -h "$DATABASE_HOST" -U "$POSTGRES_USER" -d "postgres" -c '\q' 2>/dev/null; do
  >&2 echo "Postgres is unavailable - sleeping"
  sleep 1
done

>&2 echo "Postgres is up - executing command"

cd /app

# Remove a potentially pre-existing server.pid for Rails
if [ -f tmp/pids/server.pid ]; then
  rm -f tmp/pids/server.pid
fi

# Create database if it doesn't exist
bundle exec rails db:prepare

# Run migrations
bundle exec rails db:migrate

# Seed the database
bundle exec rails db:seed

# Execute the main command
exec "$@"
