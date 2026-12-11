require 'swagger_helper'

RSpec.describe 'Reservations API', type: :request do
  let(:user) { create(:user) }
  let(:doctor) { create(:doctor) }
  let(:Authorization) { "Bearer #{user.generate_jwt}" }

  path '/api/v1/reservations' do
    get 'List current patient reservations' do
      tags 'Reservations'
      security [{ bearer_auth: [] }]
      produces 'application/json'
      parameter name: :status, in: :query, type: :string, required: false, description: 'confirmed | completed | cancelled | upcoming | past'

      response '200', 'reservations listed' do
        let!(:existing) { create(:appointment, user:, doctor:) }
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.size).to eq(1)
          expect(data.first['doctor_id']).to eq(doctor.id)
        end
      end
    end

    post 'Create a new appointment reservation' do
      tags 'Reservations'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :reservation, in: :body, schema: {
        type: :object,
        properties: {
          doctor_id: { type: :integer, example: 1 },
          date: { type: :string, example: '2026-05-20' },
          time_slot: { type: :string, example: '10:30' },
          city: { type: :string, example: 'Casablanca' },
          visit_type: { type: :string, example: 'in_person' },
          notes: { type: :string, example: 'Annual checkup' }
        },
        required: %w[doctor_id date time_slot]
      }

      response '201', 'reservation created' do
        let(:reservation) do
          {
            doctor_id: doctor.id,
            date: (Date.current + 5.days).iso8601,
            time_slot: '10:30',
            city: doctor.city,
            visit_type: 'telehealth',
            notes: 'Follow-up consultation'
          }
        end

        run_test!
      end
    end
  end

  path '/api/v1/reservations/{id}' do
    parameter name: :id, in: :path, type: :integer

    patch 'Reschedule or cancel a reservation' do
      tags 'Reservations'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :reservation, in: :body, schema: {
        type: :object,
        properties: {
          date: { type: :string, example: '2026-05-22' },
          time_slot: { type: :string, example: '14:00' },
          status: { type: :string, example: 'cancelled' }
        }
      }

      response '200', 'reservation updated' do
        let(:id) { create(:appointment, user:, doctor:).id }
        let(:reservation) { { status: 'cancelled' } }
        run_test!
      end
    end

    delete 'Delete a reservation' do
      tags 'Reservations'
      security [{ bearer_auth: [] }]
      produces 'application/json'

      response '200', 'reservation deleted' do
        let(:id) { create(:appointment, user:, doctor:).id }
        run_test!
      end
    end
  end

  path '/api/v1/reservations/{id}/calendar.ics' do
    parameter name: :id, in: :path, type: :integer

    get 'Download reservation as an iCalendar (.ics) file' do
      tags 'Reservations'
      security [{ bearer_auth: [] }]
      produces 'text/calendar'

      response '200', 'iCalendar file generated' do
        let(:id) { create(:appointment, user:, doctor:).id }
        run_test! do |response|
          expect(response.content_type).to include('text/calendar')
          expect(response.body).to include('BEGIN:VCALENDAR')
        end
      end
    end
  end
end
