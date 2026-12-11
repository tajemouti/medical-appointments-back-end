require 'securerandom'

class Clinic < ApplicationRecord
  has_many :doctors, dependent: :nullify
  has_many :appointments, dependent: :nullify

  scope :active, -> { where(active: true) }

  before_validation :ensure_slug_and_api_token

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :api_token, presence: true, uniqueness: true

  def as_summary_json
    {
      id:,
      name:,
      slug:,
      city:,
      country:,
      accent_color:,
      active:,
      translations: translations || {}
    }
  end

  def as_api_json(include_token: false, doctors_count: nil, reservations_count: nil)
    payload = as_summary_json.merge(
      phone:,
      email:,
      address:,
      doctors_count: doctors_count.nil? ? doctors.where(removed: false).count : doctors_count,
      reservations_count: reservations_count.nil? ? appointments.where.not(status: 'cancelled').count : reservations_count,
      created_at: created_at&.iso8601
    )
    payload[:api_token] = api_token if include_token
    payload
  end

  private

  def ensure_slug_and_api_token
    if slug.blank? && name.present?
      base = name.to_s.parameterize.presence || 'clinic'
      candidate = base
      counter = 2
      while Clinic.where.not(id:).exists?(slug: candidate)
        candidate = "#{base}-#{counter}"
        counter += 1
      end
      self.slug = candidate
    elsif slug.present?
      self.slug = slug.to_s.parameterize
    end

    self.api_token = "cln_#{SecureRandom.hex(20)}" if api_token.blank?
    self.accent_color = '#0D9488' if accent_color.blank?
  end
end
