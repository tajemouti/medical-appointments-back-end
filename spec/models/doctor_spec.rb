require 'rails_helper'

RSpec.describe Doctor, type: :model do
  it 'is valid with valid attributes' do
    expect(build(:doctor)).to be_valid
  end

  it 'excludes soft-deleted doctors from active scope' do
    active = create(:doctor, removed: false)
    removed = create(:doctor, removed: true)
    expect(described_class.active).to include(active)
    expect(described_class.active).not_to include(removed)
  end

  it 'computes available slots excluding non-cancelled bookings' do
    doctor = create(:doctor)
    date = Date.current + 3.days
    create(:appointment, doctor:, date:, time_slot: '09:30', status: 'confirmed')
    create(:appointment, doctor:, date:, time_slot: '10:00', status: 'cancelled')

    slots = doctor.available_slots_for(date.iso8601)
    expect(slots.find { |s| s[:time] == '09:30' }[:available]).to be(false)
    expect(slots.find { |s| s[:time] == '10:00' }[:available]).to be(true)
  end
end
