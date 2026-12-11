require 'rails_helper'

RSpec.describe User, type: :model do
  it 'is valid with valid attributes' do
    user = build(:user)
    expect(user).to be_valid
  end

  it 'validates uniqueness of username' do
    create(:user, username: 'unique_patient')
    duplicate = build(:user, username: 'unique_patient')
    expect(duplicate).not_to be_valid
  end

  it 'generates and decodes JWT tokens' do
    user = create(:user)
    token = user.generate_jwt
    expect(described_class.from_jwt(token)).to eq(user)
  end
end
