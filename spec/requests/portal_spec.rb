require 'rails_helper'

RSpec.describe 'API Portal & Health Check', type: :request do
  it 'renders the branded API portal at GET /' do
    get '/'
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Health Clinic REST API', '/api-docs', 'Ajrass Tajemouti')
  end

  it 'returns 200 OK on /up healthcheck' do
    get '/up'
    expect(response).to have_http_status(:ok)
  end

  it 'renders the customized branded Swagger UI at /api-docs/index.html without validator badge' do
    get '/api-docs/index.html'
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Health Clinic API — Interactive OpenAPI Docs')
    expect(response.body).to include('/favicon.svg')
    expect(response.body).to include('/swagger-custom.css')
    expect(response.body).to include('configObject.validatorUrl = null')
  end
end
