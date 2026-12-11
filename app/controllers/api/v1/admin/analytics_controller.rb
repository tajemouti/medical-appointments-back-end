class Api::V1::Admin::AnalyticsController < ApplicationController
  before_action :authorize_admin!

  def show
    slug = requested_clinic_slug
    appts = scoped_appointments(slug)
    docs = scoped_doctors(slug)
    revs = scoped_reviews(slug)

    status_counts = appts.group(:status).count
    revenue = appts.where(status: %w[confirmed completed]).joins(:doctor).sum('doctors.fee').to_f.round(2)

    render json: {
      clinic_slug: slug,
      estimated_revenue: revenue,
      total_reservations: appts.count,
      counts_by_status: {
        confirmed: status_counts['confirmed'] || 0,
        completed: status_counts['completed'] || 0,
        cancelled: status_counts['cancelled'] || 0
      },
      active_doctors_count: docs.where(removed: false).count,
      archived_doctors_count: docs.where(removed: true).count,
      clinics_count: Clinic.active.count,
      average_rating: docs.where(removed: false).average(:rating)&.to_f&.round(2) || 4.8,
      reviews_count: revs.count,
      by_specialty: specialty_breakdown(appts),
      by_clinic: clinic_breakdown,
      by_date: date_breakdown(appts)
    }, status: :ok
  end

  private

  def scoped_appointments(slug)
    slug.present? ? Appointment.for_clinic_slug(slug) : Appointment.all
  end

  def scoped_doctors(slug)
    slug.present? ? Doctor.for_clinic_slug(slug) : Doctor.all
  end

  def scoped_reviews(slug)
    slug.present? ? Review.joins(doctor: :clinic).where(clinics: { slug: slug.downcase }) : Review.all
  end

  def specialty_breakdown(appts)
    rows = appts.where.not(status: 'cancelled')
      .joins(:doctor)
      .group('doctors.specialization')
      .pluck('doctors.specialization', Arel.sql('COUNT(appointments.id)'), Arel.sql('COALESCE(SUM(doctors.fee), 0)'))

    rows.map { |spec, count, sum| { specialty: spec, bookings: count.to_i, revenue: sum.to_f.round(2) } }
      .sort_by { |r| -r[:revenue] }
  end

  def clinic_breakdown
    doc_counts = Doctor.active.group(:clinic_id).count
    appt_rows = Appointment.where.not(status: 'cancelled')
      .joins(:doctor)
      .group(:clinic_id)
      .pluck(:clinic_id, Arel.sql('COUNT(appointments.id)'), Arel.sql('COALESCE(SUM(doctors.fee), 0)'))
      .each_with_object({}) { |(cid, cnt, rev), acc| acc[cid] = [cnt.to_i, rev.to_f.round(2)] }

    Clinic.order(id: :asc).map do |clinic|
      bookings, revenue = appt_rows[clinic.id] || [0, 0.0]
      clinic.as_summary_json.merge(doctors_count: doc_counts[clinic.id] || 0, bookings:, revenue:)
    end
  end

  def date_breakdown(appts)
    rows = appts.where.not(date: nil)
      .joins(:doctor)
      .group(:date)
      .order(:date)
      .limit(14)
      .pluck(:date, Arel.sql('COUNT(appointments.id)'), Arel.sql("COALESCE(SUM(CASE WHEN appointments.status <> 'cancelled' THEN doctors.fee ELSE 0 END), 0)"))

    rows.map { |dt, count, rev| { date: dt.iso8601, bookings: count.to_i, revenue: rev.to_f.round(2) } }
  end
end
