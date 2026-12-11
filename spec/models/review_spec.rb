require 'rails_helper'

RSpec.describe Review, type: :model do
  it 'automatically recalculates doctor average rating after creation' do
    doctor = create(:doctor, rating: 4.0)
    create(:review, doctor:, rating: 5, comment: 'Outstanding clinical care and listening.')
    create(:review, doctor:, rating: 3, comment: 'Good visit, slight waiting room delay.')

    expect(doctor.reload.rating.to_f).to eq(4.0)
  end
end
