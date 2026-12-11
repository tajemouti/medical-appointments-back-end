require 'swagger_helper'

RSpec.describe 'Auth API', type: :request do
  path '/api/v1/signup' do
    post 'Register a new patient account' do
      tags 'Auth'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, schema: {
        type: :object,
        properties: {
          username: { type: :string, example: 'new_patient' },
          name: { type: :string, example: 'Lina Mansour' },
          email: { type: :string, example: 'lina@healthclinic.dev' },
          password: { type: :string, example: 'password123' },
          password_confirmation: { type: :string, example: 'password123' }
        },
        required: %w[username password]
      }

      response '201', 'account created' do
        let(:payload) do
          {
            username: 'lina_mansour',
            name: 'Lina Mansour',
            email: 'lina@healthclinic.dev',
            password: 'password123',
            password_confirmation: 'password123'
          }
        end

        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['token']).to be_present
          expect(body.dig('user', 'username')).to eq('lina_mansour')
        end
      end
    end
  end

  path '/api/v1/login' do
    post 'Authenticate with username and password' do
      tags 'Auth'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :credentials, in: :body, schema: {
        type: :object,
        properties: {
          username: { type: :string, example: 'demo_patient' },
          password: { type: :string, example: 'password123' }
        },
        required: %w[username password]
      }

      response '200', 'authenticated' do
        let!(:existing_user) { create(:user, username: 'login_tester', password: 'password123') }
        let(:credentials) { { username: 'login_tester', password: 'password123' } }

        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['token']).to be_present
        end
      end

      response '401', 'invalid credentials' do
        let(:credentials) { { username: 'missing', password: 'wrong' } }
        run_test!
      end
    end
  end

  path '/api/v1/demo_login' do
    post '1-click login as demo_patient' do
      tags 'Auth'
      produces 'application/json'

      response '200', 'demo patient authenticated' do
        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['token']).to be_present
          expect(body.dig('user', 'username')).to eq('demo_patient')
        end
      end
    end
  end
end
