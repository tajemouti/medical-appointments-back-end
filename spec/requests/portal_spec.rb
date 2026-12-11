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
end
