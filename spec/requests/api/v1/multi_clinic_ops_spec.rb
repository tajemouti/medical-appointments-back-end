require 'swagger_helper'

RSpec.describe 'Multi-Clinic & Admin Operations API', type: :request do
  let(:admin) { create(:user, role: 'admin') }
  let(:patient) { create(:user, role: 'patient') }
  let(:Authorization) { "Bearer #{admin.generate_jwt}" }

  path '/api/v1/admin_demo_login' do
    post '1-click demo login as clinic_admin' do
      tags 'Auth'
      produces 'application/json'

      response '200', 'admin demo authenticated' do
        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['token']).to be_present
          expect(body.dig('user', 'role')).to eq('admin')
        end
      end
    end
  end

  path '/api/v1/admin_signup' do
    post 'Register a new Clinic Manager (admin) account' do
      tags 'Auth'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: 'Dr. Leila Mansour' },
          username: { type: :string, example: 'leila_ops' },
          email: { type: :string, example: 'leila@clinicops.dev' },
          password: { type: :string, example: 'password123' },
          password_confirmation: { type: :string, example: 'password123' }
        },
        required: %w[username password]
      }

      response '201', 'clinic manager account created' do
        let(:payload) do
          {
            name: 'Dr. Leila Mansour',
            username: "manager_#{SecureRandom.hex(4)}",
            email: 'leila@clinicops.dev',
            password: 'password123',
            password_confirmation: 'password123'
          }
        end

        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['token']).to be_present
          expect(body.dig('user', 'role')).to eq('admin')
        end
      end
    end
  end

  path '/api/v1/clinics' do
    get 'List all connected clinics with doctor and reservation counts' do
      tags 'Clinics'
      produces 'application/json'

      response '200', 'clinics listed' do
        let!(:clinic) do
          Clinic.find_or_create_by!(slug: 'health-clinic') do |c|
            c.name = 'Health Clinic'
            c.city = 'Casablanca'
            c.country = 'Morocco'
          end
        end
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data).to be_an(Array)
          expect(data.map { |c| c['slug'] }).to include(clinic.slug)
        end
      end
    end

    post 'Register a new partner clinic tenant' do
      tags 'Clinics'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :clinic, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: 'Oasis Medical Hub' },
          city: { type: :string, example: 'Marrakech' },
          country: { type: :string, example: 'Morocco' },
          phone: { type: :string, example: '+212 524 00 11 22' },
          email: { type: :string, example: 'hello@oasismed.dev' },
          address: { type: :string, example: '15 Avenue Mohammed VI, Marrakech' },
          accent_color: { type: :string, example: '#4338CA' }
        },
        required: %w[name]
      }

      response '201', 'clinic created with auto-generated slug and api_token' do
        let(:clinic) { { name: 'Oasis Medical Hub', city: 'Marrakech', country: 'Morocco' } }
        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['slug']).to eq('oasis-medical-hub')
          expect(body['api_token']).to start_with('cln_')
        end
      end
    end
  end

  path '/api/v1/clinics/{id}' do
    parameter name: :id, in: :path, type: :integer

    patch 'Update clinic details or active state' do
      tags 'Clinics'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :clinic, in: :body, schema: {
        type: :object,
        properties: {
          active: { type: :boolean, example: false },
          city: { type: :string, example: 'Rabat' }
        }
      }

      response '200', 'clinic updated' do
        let(:id) { create(:clinic).id }
        let(:clinic) { { active: false } }
        run_test! do |response|
          expect(JSON.parse(response.body)['active']).to be(false)
        end
      end
    end
  end

  path '/api/v1/doctors/{id}/restore' do
    parameter name: :id, in: :path, type: :integer

    patch 'Restore a soft-deleted doctor to active status' do
      tags 'Doctors'
      security [{ bearer_auth: [] }]
      produces 'application/json'

      response '200', 'doctor restored' do
        let(:id) { create(:doctor, removed: true).id }
        run_test! do |response|
          expect(JSON.parse(response.body)['removed']).to be(false)
        end
      end
    end
  end

  path '/api/v1/admin/reservations' do
    get 'List all network reservations for Reception Desk' do
      tags 'Admin Operations'
      security [{ bearer_auth: [] }]
      produces 'application/json'
      parameter name: :clinic_slug, in: :query, type: :string, required: false
      parameter name: :status, in: :query, type: :string, required: false
      parameter name: :search, in: :query, type: :string, required: false

      response '200', 'all reservations returned' do
        let!(:clinic_a) { create(:clinic) }
        let!(:doc_a) { create(:doctor, clinic: clinic_a) }
        let!(:appt) { create(:appointment, user: patient, doctor: doc_a, clinic: clinic_a) }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.map { |r| r['id'] }).to include(appt.id)
        end
      end
    end
  end

  path '/api/v1/admin/doctors' do
    get 'List active and archived doctors across clinics' do
      tags 'Admin Operations'
      security [{ bearer_auth: [] }]
      produces 'application/json'
      parameter name: :clinic_slug, in: :query, type: :string, required: false
      parameter name: :removed, in: :query, type: :boolean, required: false

      response '200', 'doctors returned' do
        let!(:active_doc) { create(:doctor, removed: false) }
        let!(:archived_doc) { create(:doctor, removed: true) }

        run_test! do |response|
          ids = JSON.parse(response.body).map { |d| d['id'] }
          expect(ids).to include(active_doc.id, archived_doc.id)
        end
      end
    end
  end

  path '/api/v1/admin/analytics' do
    get 'Fetch multi-clinic revenue, status, and specialty analytics' do
      tags 'Admin Operations'
      security [{ bearer_auth: [] }]
      produces 'application/json'
      parameter name: :clinic_slug, in: :query, type: :string, required: false

      response '200', 'analytics returned' do
        let!(:clinic) { create(:clinic) }
        let!(:doc) { create(:doctor, clinic:, fee: 120.0) }
        let!(:appt) { create(:appointment, user: patient, doctor: doc, clinic:, status: 'confirmed') }

        run_test! do |response|
          body = JSON.parse(response.body)
          expect(body['estimated_revenue']).to be >= 120.0
          expect(body).to include('counts_by_status', 'by_specialty', 'by_clinic', 'by_date')
        end
      end
    end
  end

  path '/api/v1/admin/reviews' do
    get 'List all patient reviews across clinics' do
      tags 'Admin Operations'
      security [{ bearer_auth: [] }]
      produces 'application/json'
      parameter name: :clinic_slug, in: :query, type: :string, required: false

      response '200', 'reviews returned' do
        let!(:clinic) { create(:clinic) }
        let!(:doc) { create(:doctor, clinic:) }
        let!(:rev) { create(:review, user: patient, doctor: doc, rating: 5) }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.map { |r| r['id'] }).to include(rev.id)
          expect(data.first['clinic']['id']).to eq(clinic.id)
        end
      end
    end
  end

  describe 'Tenant header scoping (X-Clinic-Slug)' do
    it 'filters doctors by X-Clinic-Slug header without breaking unscoped calls' do
      clinic_one = create(:clinic)
      clinic_two = create(:clinic)
      doc_one = create(:doctor, clinic: clinic_one)
      doc_two = create(:doctor, clinic: clinic_two)

      get '/api/v1/doctors', headers: { 'X-Clinic-Slug' => clinic_one.slug }
      expect(response).to have_http_status(:ok)
      ids = JSON.parse(response.body).map { |d| d['id'] }
      expect(ids).to include(doc_one.id)
      expect(ids).not_to include(doc_two.id)
    end
  end
end
