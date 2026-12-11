class Api::V1::StatsController < ApplicationController
  def show
    active_doctors = Doctor.active
    docs = active_doctors.select(:specialization, :city, :translations)

    render json: {
      doctors_count: active_doctors.count,
      specialties_count: active_doctors.distinct.count(:specialization),
      cities_count: active_doctors.distinct.count(:city),
      appointments_count: Appointment.where.not(status: 'cancelled').count,
      reviews_count: Review.count,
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
