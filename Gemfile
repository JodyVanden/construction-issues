source "https://rubygems.org"

gem "rails", "~> 8.1.2"
gem "propshaft"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"

# Frontend
gem "hotwire-rails"
gem "vite_rails"
gem "bundlebun"
gem "view_component"
gem "pagy"

# Auth
gem "bcrypt", "~> 3.1.7"
gem "omniauth"
gem "omniauth-google-oauth2"
gem "omniauth-rails_csrf_protection"

# Authorization
gem "action_policy"

# Background jobs
gem "solid_queue"
gem "solid_cache"
gem "solid_cable"

# Configuration
gem "anyway_config"

# IDs & slugs
gem "nanoid"
gem "friendly_id"

# HTTP
gem "httparty"

# File uploads
gem "image_processing", "~> 1.2"

# Performance
gem "bootsnap", require: false
gem "thruster", require: false
gem "kamal", require: false

gem "tzinfo-data", platforms: %i[windows jruby]

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "brakeman", require: false
  gem "standard", require: false

  # Testing
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
  gem "test-prof"
end

group :development do
  gem "web-console"
end

group :test do
  gem "capybara"
  gem "selenium-webdriver"
end
