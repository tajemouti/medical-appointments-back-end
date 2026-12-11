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

  it 'accepts valid HTTPS URLs and base64 image data URLs for photo' do
    expect(build(:doctor, photo: 'https://example.com/doctor.jpg', image_key: nil)).to be_valid
    expect(build(:doctor, photo: 'data:image/jpeg;base64,/9j/4AAQSkZJRg==', image_key: nil)).to be_valid
  end

  it 'rejects invalid or oversized photo strings' do
    expect(build(:doctor, photo: 'javascript:alert(1)', image_key: nil)).not_to be_valid
    oversized = "data:image/jpeg;base64,#{'A' * 270_000}"
    expect(build(:doctor, photo: oversized, image_key: nil)).not_to be_valid
  end
end
