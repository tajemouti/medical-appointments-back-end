class Review < ApplicationRecord
  belongs_to :user
  belongs_to :doctor

  validates :rating, presence: true, numericality: { only_integer: true, in: 1..5 }
  validates :comment, presence: true, length: { minimum: 3, maximum: 1000 }

  after_commit :refresh_doctor_rating, on: %i[create update destroy]

  def as_api_json
    {
      id:,
      user_id:,
      doctor_id:,
      author_name: user&.name.presence || user&.username || 'Verified Patient',
      rating:,
      comment:,
      created_at: created_at&.iso8601
    }
  end

  private

  def refresh_doctor_rating
    doctor&.recalculate_rating!
  end
end
