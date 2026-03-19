source "https://rubygems.org"

ruby "3.4.8"

# Core Rails
gem "rails", "~> 7.2.2"
gem "mysql2", "~> 0.5"
gem "puma", ">= 5.0"

# JSON serialization
gem "active_model_serializers", "~> 0.10"

# Authentication
gem "jwt", "~> 2.8"
gem "bcrypt", "~> 3.1.22"

# CORS
gem "rack-cors", "~> 2.0"

# AWS S3
gem "aws-sdk-s3", "~> 1.141"

# Pagination
gem "kaminari", "~> 1.2"

# Windows timezone
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Reduces boot times
gem "bootsnap", require: false

group :development, :test do
  gem "byebug"
  gem "rspec-rails", "~> 6.1"
  gem "factory_bot_rails", "~> 6.4"
end

group :development do
  gem "listen", "~> 3.9"
end
