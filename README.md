# Library Management System - Docker Setup

A RESTful API for managing a library system with book borrowing functionality, built with Ruby on Rails.

## Prerequisites

- Docker (version 20.10+)
- Docker Compose (version 2.0+)

That's it! Everything else runs in containers.

## Quick Start

### 1. Clone the repository (if you haven't already)

```bash
git clone <repository-url>
cd library
```

### 2. Build and start the containers

```bash
docker-compose up --build
```

This command will:
- Build the Rails application container
- Start a PostgreSQL database container
- Create the database
- Run migrations
- Seed the database with sample data

The application will be available at: http://localhost:3000

### 3. Stop the containers

```bash
docker-compose down
```

To stop and remove volumes (database data):
```bash
docker-compose down -v
```

## Test Credentials

After seeding, you can use these credentials for testing:

**Librarian Account:**
- Email: `librarian@library.com`
- Password: `password123`

**Member Accounts:**
- Email: `member@library.com` / Password: `password123`
- Email: `alice@library.com` / Password: `password123`
- Email: `bob@library.com` / Password: `password123`

## Available Commands

### Run Rails console
```bash
docker-compose exec web rails console
```

### Run database migrations
```bash
docker-compose exec web rails db:migrate
```

### Reset database
```bash
docker-compose exec web rails db:reset
```

### Run tests
```bash
docker-compose exec web bundle exec rspec
```

### Access PostgreSQL
```bash
docker-compose exec db psql -U library_user -d library_development
```

### View logs
```bash
docker-compose logs -f web
```

## API Endpoints

### Authentication
Uses Devise for authentication. All endpoints except search require authentication.

### Books API

**List all books:**
```bash
GET /books
```

**Get a specific book:**
```bash
GET /books/:id
```

**Search books:**
```bash
GET /books/search?query=<search_term>&search_by=<title|author|genre>
```

**Create a book (Librarians only):**
```bash
POST /books
Content-Type: application/json

{
  "book": {
    "title": "Book Title",
    "author": "Author Name",
    "genre": "Genre",
    "isbn": "978-1-234-56789-0",
    "total_copies": 5
  }
}
```

**Update a book (Librarians only):**
```bash
PATCH /books/:id
Content-Type: application/json

{
  "book": {
    "total_copies": 10
  }
}
```

**Delete a book (Librarians only):**
```bash
DELETE /books/:id
```

### Borrowings API

**Borrow a book (All authenticated users):**
```bash
POST /books/:book_id/borrowings
```

**Return a book (Librarians only):**
```bash
DELETE /books/:book_id/borrowings/:id
```

## Sample Data

The seed data includes:

**Users:**
- 1 Librarian
- 3 Members

**Books:** 15 classic books including:
- The Great Gatsby
- 1984
- To Kill a Mockingbird
- Harry Potter and the Philosopher's Stone
- The Hobbit
- And more...

**Sample Borrowings:**
- Some active borrowings
- Some returned borrowings (for testing history)

## Project Structure

```
library/
├── app/
│   ├── controllers/
│   │   ├── books_controller.rb
│   │   └── borrowings_controller.rb
│   └── models/
│       ├── book.rb
│       ├── user.rb
│       └── borrowing.rb
├── spec/
│   └── requests/
│       ├── books_spec.rb
│       └── borrowings_spec.rb
├── db/
│   ├── migrate/
│   └── seeds.rb
├── Dockerfile
├── docker-compose.yml
└── docker-entrypoint.sh
```

## Development Workflow

### Making changes to code

The `docker-compose.yml` mounts your local directory into the container, so changes to your code are reflected immediately without rebuilding:

```bash
# Just restart the web service
docker-compose restart web
```

### Adding new gems

If you add gems to the Gemfile:

```bash
docker-compose exec web bundle install
docker-compose restart web
```

Or rebuild the container:

```bash
docker-compose up --build
```

### Creating new migrations

```bash
docker-compose exec web rails generate migration MigrationName
docker-compose exec web rails db:migrate
```

## Troubleshooting

### Port 3000 already in use
```bash
# Stop the container using that port
docker-compose down

# Or change the port in docker-compose.yml:
# ports:
#   - "3001:3000"  # Use port 3001 instead
```

### Database connection issues
```bash
# Ensure database is healthy
docker-compose ps

# Restart database
docker-compose restart db

# Check database logs
docker-compose logs db
```

### Reset everything
```bash
docker-compose down -v
docker-compose up --build
```

## Production Considerations

For production deployment:

1. Use environment variables for sensitive data
2. Set `RAILS_ENV=production`
3. Precompile assets: `rails assets:precompile`
4. Use a proper secrets management system
5. Configure SSL/TLS
6. Set up proper logging and monitoring
7. Use a production-grade database (managed PostgreSQL)
8. Configure CORS if needed for frontend access

## License

This project is for educational purposes.