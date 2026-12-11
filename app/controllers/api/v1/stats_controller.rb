class Api::V1::StatsController < ApplicationController
  def show
    active_doctors = Doctor.active
    render json: {
      doctors_count: active_doctors.count,
      specialties_count: active_doctors.distinct.count(:specialization),
      cities_count: active_doctors.distinct.count(:city),
      appointments_count: Appointment.where.not(status: 'cancelled').count,
      reviews_count: Review.count,
      average_rating: active_doctors.average(:rating)&.to_f&.round(2) || 4.8,
      specialties: active_doctors.distinct.order(:specialization).pluck(:specialization),
      cities: active_doctors.distinct.order(:city).pluck(:city)
    }, status: :ok
  end
end
