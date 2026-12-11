Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    allowed_origins = ENV.fetch('ALLOWED_ORIGINS', '*')
    origins(*(allowed_origins == '*' ? ['*'] : allowed_origins.split(',').map(&:strip)))

    resource '*',
             headers: :any,
             methods: %i[get post put patch delete options head],
             expose: %w[Authorization Content-Disposition X-Clinic-Slug]
  end
end
