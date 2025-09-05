# Fresh-ipe 

A Rails-based recipe search application that helps users discover meals they can cook with the ingredients they already have.  

**Live Demo:** [recipe-search-damp-glitter-5768.fly.dev](https://recipe-search-damp-glitter-5768.fly.dev/)

---

## User Stories
- As a **home cook**, I want to **search recipes by ingredients I already have**, so I can reduce food waste.  
- As a **busy person**, I want to **filter recipes by cook time**, so I can quickly find meals that fit my schedule.  
- As a **conscious user**, I want to **sort recipes by rating**, so I can choose higher-quality dishes.  
- As a **planner**, I want to **find recipes that require all my available ingredients**, so I can maximize what I already bought.  

---

## Implementation Notes
- I didn’t find **category** and **cuisine** useful for this use case, so they were excluded from the dataset.  
- Used a **single-table design** with a JSONB column for ingredients to keep the schema simple and concise.  
- Implemented **full-text search** using PostgreSQL `tsvector`.  
- Added **independent and compound indexes** for faster querying.  
- Created **database triggers** to automatically update the search index whenever data changes or during initial population via seed.

---

## Local Setup

### Prerequisites
- Docker & Docker Compose  
- Ruby 3.2.2 (managed inside Docker)  

### Setup Instructions
```bash
git clone https://github.com/pennylane-hiring/Abraheem97.git
cd recipe_search
docker compose build
docker compose run --rm -e RAILS_ENV=development web rails db:create db:migrate db:seed
docker compose up
```

The app will be available at: [http://localhost:3000](http://localhost:3000)

### Run Tests
```bash
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec
```

### Useful Commands
```bash
# Run a specific test
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec spec/services/recipes/search_service_spec.rb

# Rails console
docker compose exec web rails console

# Debugger
docker compose run --service-ports web  

# Logs
docker compose logs -f web

# Run migrations
docker compose run --rm web rails db:migrate

# Check code style
docker compose run --rm web bundle exec rubocop

# Auto-correct safe issues
docker compose run --rm web bundle exec rubocop -A
```

