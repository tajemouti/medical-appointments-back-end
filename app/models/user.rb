class User < ApplicationRecord
  has_secure_password

  has_many :appointments, dependent: :destroy
  has_many :doctors, through: :appointments
  has_many :reviews, dependent: :destroy

  validates :username, presence: true, uniqueness: true
  validates :password, presence: true, length: { minimum: 6 }, allow_nil: true
  validates :role, inclusion: { in: %w[patient admin] }

  before_validation :normalize_defaults

  def generate_jwt
    JWT.encode({ id:, role:, exp: 365.days.from_now.to_i }, Rails.application.secret_key_base)
  end

  def self.from_jwt(token)
    decoded = JWT.decode(token, Rails.application.secret_key_base)[0]
    find(decoded['id'])
  end

  def as_public_json
    {
      id:,
      username:,
      name: name.presence || username,
      email:,
      role:
    }
  end

  private

  def normalize_defaults
    self.role = 'patient' if role.blank?
    self.name = username if name.blank? && username.present?
  end
end
