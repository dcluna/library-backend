# shows rails routes
routes:
    rails routes

# runs migrations
migrate:
    rails db:migrate

# rolls back the latest migration
rollback:
    rails db:rollback

# runs the rails server on the given port (3000 by default)
server PORT='3000':
    rails server -p {{PORT}}

# generates OpenAPI file from the request specs
openapi:
    OPENAPI=1 bundle exec rspec spec/requests/

# seeds the DB with data for testing
seed:
    rails db:seed

# fully resets the DB
reset:
    rails db:drop db:create db:schema:load db:seed
