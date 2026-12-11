require 'rails_helper'

RSpec.describe Appointment, type: :model do
  it 'prevents double-booking the same doctor on the same date and time_slot' do
    doctor = create(:doctor)
    date = Date.current + 4.days
    create(:appointment, doctor:, date:, time_slot: '14:00', status: 'confirmed')

    duplicate = build(:appointment, doctor:, date:, time_slot: '14:00', status: 'confirmed')
    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:time_slot]).to be_present
  end

  it 'allows re-booking a cancelled slot' do
    doctor = create(:doctor)
    date = Date.current + 5.days
    create(:appointment, doctor:, date:, time_slot: '15:00', status: 'cancelled')

    rebooked = build(:appointment, doctor:, date:, time_slot: '15:00', status: 'confirmed')
    expect(rebooked).to be_valid
  end

  it 'generates valid iCalendar (ICS) content' do
    appointment = create(:appointment)
    ics = appointment.to_ics
    expect(ics).to include('BEGIN:VCALENDAR', 'BEGIN:VEVENT', 'END:VCALENDAR')
  end
end
