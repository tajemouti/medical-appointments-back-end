require 'swagger_helper'

RSpec.describe 'Stats, Real Health Reference & AI Care Navigator API', type: :request do
  before do
    allow(HealthReferenceService).to receive(:http_get_json).and_raise(StandardError, 'offline in test')
  end

  path '/api/v1/stats' do
    get 'Fetch clinic aggregate statistics' do
      tags 'Stats'
      produces 'application/json'

      response '200', 'stats returned' do
        let!(:doc) { create(:doctor) }
        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['doctors_count']).to be >= 1
          expect(body).to include('specialties_count', 'average_rating')
        end
      end
    end
  end

  path '/api/v1/health_reference/medications' do
    get 'Search medication information via OpenFDA proxy' do
      tags 'Health Reference'
      produces 'application/json'
      parameter name: :q, in: :query, type: :string, required: false, example: 'ibuprofen'

      response '200', 'medications returned' do
        let(:q) { 'ibuprofen' }
        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['results']).to be_an(Array)
          expect(body['results'].first['generic_name']).to include('Ibuprofen')
        end
      end
    end
  end

  path '/api/v1/health_reference/conditions' do
    get 'Search medical conditions via NIH ClinicalTables proxy' do
      tags 'Health Reference'
      produces 'application/json'
      parameter name: :q, in: :query, type: :string, required: false, example: 'migraine'

      response '200', 'conditions returned' do
        let(:q) { 'migraine' }
        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['results']).to be_an(Array)
          expect(body['results'].first['name']).to include('Migraine')
        end
      end
    end
  end

  path '/api/v1/ai_triage' do
    post 'AI Care Navigator symptom routing (EN/FR/AR)' do
      tags 'AI Care Navigator'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, schema: {
        type: :object,
        properties: {
          symptoms: { type: :string, example: 'Recurring throbbing migraine headache with light sensitivity' },
          locale: { type: :string, example: 'en' }
        },
        required: %w[symptoms]
      }

      response '200', 'triage guidance returned' do
        let!(:neuro) { create(:doctor, specialization: 'Neurology') }
        let(:payload) { { symptoms: 'Recurring migraine headache with light sensitivity', locale: 'en' } }

        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['recommendedSpecialty']).to eq('Neurology')
          expect(body['matchedDoctorIds']).to include(neuro.id)
          expect(body['disclaimer']).to be_present
        end
      end
    end
  end
end
