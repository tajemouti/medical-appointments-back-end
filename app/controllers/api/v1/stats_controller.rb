class Api::V1::StatsController < ApplicationController
  def show
    active_doctors = Doctor.active
    active_doctors = active_doctors.for_clinic_slug(requested_clinic_slug) if requested_clinic_slug.present?
    docs = active_doctors.select(:specialization, :city, :translations)

    appointments_scope = Appointment.where.not(status: 'cancelled')
    appointments_scope = appointments_scope.for_clinic_slug(requested_clinic_slug) if requested_clinic_slug.present?

    reviews_scope = requested_clinic_slug.present? ? Review.joins(doctor: :clinic).where(clinics: { slug: requested_clinic_slug.downcase }) : Review.all

    render json: {
      doctors_count: active_doctors.count,
      specialties_count: active_doctors.distinct.count(:specialization),
      cities_count: active_doctors.distinct.count(:city),
      appointments_count: appointments_scope.count,
      reviews_count: reviews_scope.count,
      average_rating: active_doctors.average(:rating)&.to_f&.round(2) || 4.8,
      specialties: active_doctors.distinct.order(:specialization).pluck(:specialization),
      cities: active_doctors.distinct.order(:city).pluck(:city),
      specialties_translations: build_translation_map(docs, :specialization),
      cities_translations: build_translation_map(docs, :city)
    }, status: :ok
  end

  private

  def build_translation_map(docs, field)
    key = field.to_s
    docs.each_with_object({}) do |doc, acc|
      canonical = doc.public_send(field)
      next if canonical.blank? || acc.key?(canonical)

      tr = doc.translations || {}
      acc[canonical] = {
        en: tr.dig('en', key).presence || canonical,
        fr: tr.dig('fr', key).presence || canonical,
        ar: tr.dig('ar', key).presence || canonical
      }
    end
  end
end
