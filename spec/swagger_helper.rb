require 'rails_helper'

RSpec.configure do |config|
  config.openapi_root = Rails.root.join('swagger').to_s

  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Health Clinic API',
        version: 'v1',
        description: 'Interactive OpenAPI 3.0 documentation for the Health Clinic Rails 7.2 API.'
      },
      servers: [
        { url: '/', description: 'Current Server (Localhost / Render)' }
      ],
      components: {
        securitySchemes: {
          bearer_auth: {
            type: :http,
            scheme: :bearer,
            bearerFormat: 'JWT'
          }
        }
      },
      paths: {}
    }
  }

  config.openapi_format = :yaml
end
