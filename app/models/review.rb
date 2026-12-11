class Review < ApplicationRecord
  SEEDED_COMMENT_TRANSLATIONS = {
    'Warm, attentive, and took time to explain every step of the treatment plan clearly.' => {
      en: 'Warm, attentive, and took time to explain every step of the treatment plan clearly.',
      fr: 'Chaleureux, attentif et a pris le temps d\'expliquer clairement chaque étape du traitement.',
      ar: 'طبيب ودود ومهتم، وأخذ الوقت الكافي لشرح كل خطوة في خطة العلاج بوضوح.'
    },
    'Punctual appointment, modern clinic, and reassuring clinical expertise.' => {
      en: 'Punctual appointment, modern clinic, and reassuring clinical expertise.',
      fr: 'Rendez-vous ponctuel, cabinet moderne et expertise clinique très rassurante.',
      ar: 'موعد دقيق وعيادة حديثة وخبرة طبية مطمئنة للغاية.'
    },
    'Very thorough consultation and helpful follow-up instructions.' => {
      en: 'Very thorough consultation and helpful follow-up instructions.',
      fr: 'Consultation très approfondie avec des recommandations de suivi très utiles.',
      ar: 'استشارة شاملة ودقيقة مع إرشادات متابعة مفيدة جداً.'
    },
    'Seamless booking experience and clear communication throughout the visit.' => {
      en: 'Seamless booking experience and clear communication throughout the visit.',
      fr: 'Réservation fluide et communication claire tout au long de la consultation.',
      ar: 'تجربة حجز سلسة وتواصل واضح ومريح طوال الزيارة.'
    }
  }.freeze

  belongs_to :user
  belongs_to :doctor

  validates :rating, presence: true, numericality: { only_integer: true, in: 1..5 }
  validates :comment, presence: true, length: { minimum: 3, maximum: 1000 }

  after_commit :refresh_doctor_rating, on: %i[create update destroy]

  def as_api_json(include_context: false)
    payload = base_review_json
    payload.merge!(doctor: doctor&.as_api_json, clinic: doctor&.clinic&.as_summary_json) if include_context
    payload
  end

  private

  def base_review_json
    {
      id:,
      user_id:,
      doctor_id:,
      author_name: user&.name.presence || user&.username || 'Verified Patient',
      author_translations: user&.display_translations || { en: 'Verified Patient', fr: 'Patient vérifié', ar: 'مريض موثق' },
      rating:,
      comment:,
      comment_translations: SEEDED_COMMENT_TRANSLATIONS[comment] || { en: comment, fr: comment, ar: comment },
      created_at: created_at&.iso8601
    }
  end

  def refresh_doctor_rating
    doctor&.recalculate_rating!
  end
end
