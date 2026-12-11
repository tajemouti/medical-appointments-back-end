source 'https://rubygems.org'

ruby '3.4.9'

gem 'bcrypt', '~> 3.1.7'
gem 'bootsnap', require: false
gem 'jwt', '~> 2.8'
gem 'pg', '~> 1.5'
gem 'puma', '>= 6.4'
gem 'rack-cors', require: 'rack/cors'
gem 'rails', '~> 7.2.2'
gem 'tzinfo-data', platforms: %i[windows jruby]

# Ruby 3.4 extracted default gems needed by Rails 7.2 / RSpec / rswag
gem 'base64'
gem 'benchmark'
gem 'bigdecimal'
gem 'csv'
gem 'drb'
gem 'logger'
gem 'mutex_m'
gem 'observer'
gem 'ostruct'

# Interactive Swagger UI / OpenAPI 3.0
gem 'rswag-api', '~> 2.16'
gem 'rswag-ui', '~> 2.16'

group :development, :test do
  gem 'debug', platforms: %i[mri windows]
  gem 'factory_bot_rails'
  gem 'faker'
  gem 'rspec-rails', '~> 7.1'
  gem 'rswag-specs', '~> 2.16'
  gem 'rubocop', '~> 1.68', require: false
  gem 'shoulda-matchers', '~> 6.4'
end
