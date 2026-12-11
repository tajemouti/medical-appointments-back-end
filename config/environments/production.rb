require 'active_support/core_ext/integer/time'

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false

  # Keep master key optional so Render deploys smoothly using env vars
  # config.require_master_key = true

  # Serve static files from public/ (including logo SVG and Swagger assets)
  config.public_file_server.enabled = true

  config.force_ssl = ENV['FORCE_SSL'] == 'true'

  config.logger = ActiveSupport::Logger.new($stdout)
    .tap  { |logger| logger.formatter = ::Logger::Formatter.new }
    .then { |logger| ActiveSupport::TaggedLogging.new(logger) }

  config.log_tags = [:request_id]
  config.log_level = ENV.fetch('RAILS_LOG_LEVEL', 'info')

  config.cache_store = :memory_store, { size: 32 * 1024 * 1024 }
  config.i18n.fallbacks = true
  config.active_support.report_deprecations = false
  config.active_record.dump_schema_after_migration = false
end
