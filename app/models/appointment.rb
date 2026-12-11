class Appointment < ApplicationRecord
  STATUSES = %w[confirmed completed cancelled].freeze
  VISIT_TYPES = %w[in_person telehealth].freeze

  belongs_to :user
  belongs_to :doctor
  belongs_to :clinic, optional: true

  scope :for_clinic_slug, ->(slug) { slug.present? ? joins(:clinic).where(clinics: { slug: slug.to_s.downcase }) : all }

  before_validation :sync_date_and_time_fields

  validates :date, presence: true
  validates :time_slot, presence: true
  validates :city, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :visit_type, inclusion: { in: VISIT_TYPES }
  validate :no_double_booking, if: -> { status != 'cancelled' && doctor_id.present? && date.present? && time_slot.present? }

  def doctor_name
    doctor&.name
  end

  def as_api_json
    resolved_clinic = clinic || doctor&.clinic
    base_api_attributes.merge(
      clinic_id: clinic_id || doctor&.clinic_id,
      clinic: resolved_clinic&.as_summary_json,
      doctor: doctor&.as_api_json,
      patient: user&.as_public_json
    )
  end

  def to_ics
    start_dt = scheduled_datetime
    end_dt = start_dt + (doctor&.consultation_duration || 30).minutes
    uid = "health-clinic-res-#{id}@healthclinic.local"
    summary = "Health Clinic: #{doctor&.name} (#{doctor&.specialization})"
    location = visit_type == 'telehealth' ? 'Telehealth Video Consultation' : (doctor&.clinic_address || city)
    description = "Visit Type: #{visit_type.humanize}\\nDoctor: #{doctor&.name}\\nNotes: #{notes.presence || 'None'}"

    [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Health Clinic//Appointments//EN',
      'CALSCALE:GREGORIAN',
      'BEGIN:VEVENT',
      "UID:#{uid}",
      "DTSTAMP:#{Time.current.utc.strftime('%Y%m%dT%H%M%SZ')}",
      "DTSTART:#{start_dt.utc.strftime('%Y%m%dT%H%M%SZ')}",
      "DTEND:#{end_dt.utc.strftime('%Y%m%dT%H%M%SZ')}",
      "SUMMARY:#{summary}",
      "LOCATION:#{location}",
      "DESCRIPTION:#{description}",
      'STATUS:CONFIRMED',
      'END:VEVENT',
      'END:VCALENDAR'
    ].join("\r\n")
  end

  private

  def scheduled_datetime
    return appointment_time if appointment_time.present?

    hour, minute = time_slot.to_s.split(':').map(&:to_i)
    Time.zone.local(date.year, date.month, date.day, hour, minute)
  end

  def base_api_attributes
    {
      id:,
      user_id:,
      doctor_id:,
      doctor_name: doctor&.name,
      patient_name: user&.name.presence || user&.username,
      date: date&.iso8601,
      time_slot:,
      appointment_time: appointment_time&.iso8601,
      city:,
      status:,
      visit_type:,
      notes:,
      created_at: created_at&.iso8601
    }
  end

  def sync_date_and_time_fields
    sync_schedule_columns
    self.city = doctor.city if city.blank? && doctor.present?
    self.clinic_id ||= doctor&.clinic_id
    self.status = 'confirmed' if status.blank?
    self.visit_type = 'in_person' if visit_type.blank?
  end

  def sync_schedule_columns
    if appointment_time.present?
      self.date ||= appointment_time.to_date
      self.time_slot ||= appointment_time.strftime('%H:%M')
    elsif date.present? && time_slot.present?
      hour, minute = time_slot.to_s.split(':').map(&:to_i)
      self.appointment_time = Time.zone.local(date.year, date.month, date.day, hour, minute)
    end
  end

  def no_double_booking
    conflict = Appointment
      .where(doctor_id:, date:, time_slot:)
      .where.not(status: 'cancelled')
      .where.not(id:)
      .exists?

    errors.add(:time_slot, 'is already booked for this doctor on the selected date') if conflict
  end
end
