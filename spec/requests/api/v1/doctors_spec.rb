require 'swagger_helper'

RSpec.describe 'Doctors & Reviews API', type: :request do
  let(:user) { create(:user) }
  let(:Authorization) { "Bearer #{user.generate_jwt}" }

  path '/api/v1/doctors' do
    get 'List active doctors with filters and trilingual search' do
      tags 'Doctors'
      produces 'application/json'
      parameter name: :search, in: :query, type: :string, required: false, description: 'Search across name, specialty, city, bio, and translations'
      parameter name: :specialization, in: :query, type: :string, required: false
      parameter name: :city, in: :query, type: :string, required: false
      parameter name: :min_rating, in: :query, type: :number, required: false
      parameter name: :max_fee, in: :query, type: :number, required: false
      parameter name: :sort, in: :query, type: :string, required: false, description: 'rating_desc | fee_asc | fee_desc | experience_desc | name_asc'

      response '200', 'doctors listed' do
        let!(:cardio) { create(:doctor, name: 'Dr. Nadia Benali', specialization: 'Cardiology', city: 'Casablanca', fee: 95) }
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data).to be_an(Array)
          expect(data.first['name']).to eq('Dr. Nadia Benali')
        end
      end
    end

    post 'Create a new doctor' do
      tags 'Doctors'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :doctor, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: 'Dr. Amine Fassi' },
          specialization: { type: :string, example: 'Cardiology' },
          city: { type: :string, example: 'Rabat' },
          fee: { type: :number, example: 85.0 },
          clinic_address: { type: :string, example: '12 Avenue Mohammed V, Rabat' },
          image_key: { type: :string, example: 'doctor-cardiology.jpg' },
          bio: { type: :string, example: 'Dedicated cardiology specialist.' }
        },
        required: %w[name specialization city]
      }

      response '201', 'doctor created' do
        let(:doctor) do
          {
            name: 'Dr. Amine Fassi',
            specialization: 'Cardiology',
            city: 'Rabat',
            fee: 85.0,
            clinic_address: '12 Avenue Mohammed V, Rabat',
            image_key: 'doctor-cardiology.jpg',
            bio: 'Dedicated cardiology specialist.'
          }
        end

        run_test!
      end
    end
  end

  path '/api/v1/doctors/{id}' do
    parameter name: :id, in: :path, type: :integer

    get 'Fetch doctor details with reviews' do
      tags 'Doctors'
      produces 'application/json'

      response '200', 'doctor found' do
        let(:id) { create(:doctor).id }
        run_test!
      end
    end

    patch 'Update doctor details' do
      tags 'Doctors'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :doctor, in: :body, schema: {
        type: :object,
        properties: {
          fee: { type: :number, example: 105.0 },
          city: { type: :string, example: 'Casablanca' }
        }
      }

      response '200', 'doctor updated' do
        let(:id) { create(:doctor).id }
        let(:doctor) { { fee: 105.0 } }
        run_test!
      end
    end
  end

  path '/api/v1/doctors/{id}/availability' do
    parameter name: :id, in: :path, type: :integer
    parameter name: :date, in: :query, type: :string, required: false, example: '2026-05-15'

    get 'Fetch available time slots for a doctor on a given date' do
      tags 'Availability'
      produces 'application/json'

      response '200', 'availability slots returned' do
        let(:id) { create(:doctor).id }
        let(:date) { (Date.current + 2.days).iso8601 }

        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['slots']).to be_an(Array)
          expect(body['slots'].first).to include('time', 'available')
        end
      end
    end
  end

  path '/api/v1/doctors/{id}/remove' do
    parameter name: :id, in: :path, type: :integer

    patch 'Soft-delete or restore a doctor' do
      tags 'Doctors'
      security [{ bearer_auth: [] }]
      produces 'application/json'

      response '200', 'doctor soft-deleted' do
        let(:id) { create(:doctor).id }
        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['removed']).to be(true)
        end
      end
    end
  end

  path '/api/v1/doctors/{doctor_id}/reviews' do
    parameter name: :doctor_id, in: :path, type: :integer

    post 'Submit a patient review for a doctor' do
      tags 'Reviews'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :review, in: :body, schema: {
        type: :object,
        properties: {
          rating: { type: :integer, example: 5 },
          comment: { type: :string, example: 'Excellent specialist with clear explanations.' }
        },
        required: %w[rating comment]
      }

      response '201', 'review created' do
        let(:doctor_id) { create(:doctor).id }
        let(:review) { { rating: 5, comment: 'Excellent specialist with clear explanations.' } }
        run_test!
      end
    end
  end
end
