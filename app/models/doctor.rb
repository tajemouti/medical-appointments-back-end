class Doctor < ApplicationRecord
  DEFAULT_SLOTS = %w[
    09:00 09:30 10:00 10:30 11:00 11:30
    14:00 14:30 15:00 15:30 16:00 16:30
  ].freeze

  MAX_PHOTO_LENGTH = 260_000
  PHOTO_URL_REGEX = %r{\A(https?://[^\s]+|/images/[^\s]+|data:image/(jpeg|jpg|png|webp);base64,[A-Za-z0-9+/=]+)\z}i

  belongs_to :clinic, optional: true
  has_many :appointments, dependent: :destroy
  has_many :users, through: :appointments
  has_many :reviews, dependent: :destroy

  scope :active, -> { where(removed: false) }
  scope :for_clinic_slug, ->(slug) { slug.present? ? joins(:clinic).where(clinics: { slug: slug.to_s.downcase }) : all }

  before_validation :sync_legacy_and_modern_fields

  validates :name, presence: true
  validates :specialization, presence: true
  validates :city, presence: true
  validates :fee, numericality: { greater_than_or_equal_to: 0 }
  validates :consultation_duration, numericality: { only_integer: true, greater_than: 0 }
  validates :rating, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 5 }
  validate :valid_photo_format, if: -> { photo.present? }

  def recalculate_rating!
    avg = reviews.average(:rating)
    update_column(:rating, avg ? avg.to_f.round(2) : 4.8)
  end

  def available_slots_for(date_str)
    parsed_date = Date.parse(date_str.to_s)
    booked_slots = appointments
      .where(date: parsed_date)
      .where.not(status: 'cancelled')
      .pluck(:time_slot)
      .compact

    DEFAULT_SLOTS.map do |slot|
      { time: slot, available: !booked_slots.include?(slot) }
    end
  end

  def as_api_json(include_reviews: false)
    payload = base_api_attributes.merge(location_and_media_attributes)
    payload[:reviews] = reviews.includes(:user).order(created_at: :desc).map(&:as_api_json) if include_reviews
    payload
  end

  private

  def base_api_attributes
    {
      id:,
      name:,
      specialization:,
      speciality: specialization,
      city:,
      fee: fee.to_f,
      removed:,
      experience_years:,
      bio:,
      languages: languages || [],
      available_days: available_days || [],
      consultation_duration:,
      rating: rating.to_f.round(2),
      reviews_count: reviews.size,
      clinic_id:,
      clinic: clinic&.as_summary_json,
      translations: translations || {}
    }
  end

  def location_and_media_attributes
    resolved_photo = photo.presence || picture
    resolved_address = clinic_address.presence || address
    {
      photo: resolved_photo,
      picture: resolved_photo,
      image_key:,
      clinic_address: resolved_address,
      address: resolved_address,
      latitude: latitude&.to_f,
      longitude: longitude&.to_f
    }
  end

  def sync_legacy_and_modern_fields
    sync_mirrored_columns
    apply_default_values
  end

  def sync_mirrored_columns
    self.specialization = specialization.presence || speciality
    self.speciality = specialization
    self.clinic_address = clinic_address.presence || address
    self.address = clinic_address
    self.photo = photo.presence || picture.presence || '/images/doctors/default-doctor.jpg'
    self.picture = photo
  end

  def apply_default_values
    self.city = city.presence || 'Casablanca'
    self.available_days = %w[Monday Tuesday Wednesday Thursday Friday] if available_days.blank?
    self.languages = %w[English French] if languages.blank?
  end

  def valid_photo_format
    if photo.bytesize > MAX_PHOTO_LENGTH
      errors.add(:photo, 'exceeds maximum allowed size (250KB)')
    elsif !photo.match?(PHOTO_URL_REGEX)
      errors.add(:photo, 'must be a valid http(s) URL, relative /images/ path, or base64 image data URL')
    end
  end
end
