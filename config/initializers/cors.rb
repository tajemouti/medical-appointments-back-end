Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    raw_origins = ENV.fetch('ALLOWED_ORIGINS', '*').to_s.strip
    parsed_origins = if raw_origins.blank? || raw_origins == '*'
                       ['*']
                     else
                       raw_origins.split(',').map { |o| o.strip.sub(%r{/+\z}, '') }.reject(&:blank?)
                     end

    origins(*parsed_origins)

    resource '*',
             headers: :any,
             methods: %i[get post put patch delete options head],
             expose: %w[Authorization Content-Disposition X-Clinic-Slug]
  end
end
