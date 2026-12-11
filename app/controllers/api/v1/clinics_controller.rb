class Api::V1::ClinicsController < ApplicationController
  before_action :authorize_admin!, only: %i[create update]

  def index
    include_token = optional_current_user&.role == 'admin'
    doctor_counts = Doctor.active.group(:clinic_id).count
    reservation_counts = Appointment.where.not(status: 'cancelled').group(:clinic_id).count

    clinics = Clinic.order(id: :asc).map do |clinic|
      clinic.as_api_json(
        include_token:,
        doctors_count: doctor_counts[clinic.id] || 0,
        reservations_count: reservation_counts[clinic.id] || 0
      )
    end

    render json: clinics, status: :ok
  end

  def create
    clinic = Clinic.new(clinic_params)
    if clinic.save
      render json: clinic.as_api_json(include_token: true), status: :created
    else
      render json: { errors: clinic.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    clinic = Clinic.find(params[:id])
    if clinic.update(clinic_params)
      render json: clinic.as_api_json(include_token: true), status: :ok
    else
      render json: { errors: clinic.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def clinic_params
    source = params[:clinic].is_a?(ActionController::Parameters) ? params[:clinic] : params
    source.permit(:name, :slug, :city, :country, :phone, :email, :address, :accent_color, :active, translations: {})
  end
end
