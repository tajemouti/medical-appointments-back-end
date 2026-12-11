class Api::V1::DoctorsController < ApplicationController
  before_action :authorize_request, only: %i[create update remove restore destroy]
  before_action :set_doctor, only: %i[show availability update remove restore destroy]

  def index
    scope = params[:include_removed].to_s == 'true' ? Doctor.all : Doctor.active
    scope = scope.for_clinic_slug(requested_clinic_slug) if requested_clinic_slug.present?
    scope = apply_filters(scope)
    scope = apply_sorting(scope)
    doctors = scope.includes(:reviews, :clinic)

    render json: doctors.map(&:as_api_json), status: :ok
  end

  def show
    render json: @doctor.as_api_json(include_reviews: true), status: :ok
  end

  def availability
    date_str = params[:date].presence || Date.current.iso8601
    slots = @doctor.available_slots_for(date_str)
    render json: {
      doctor_id: @doctor.id,
      date: Date.parse(date_str).iso8601,
      consultation_duration: @doctor.consultation_duration,
      slots:
    }, status: :ok
  rescue ArgumentError
    render json: { error: 'Invalid date format. Expected YYYY-MM-DD.' }, status: :unprocessable_entity
  end

  def create
    attrs = doctor_params.to_h
    attrs['clinic_id'] = Clinic.find_by(slug: requested_clinic_slug.downcase)&.id if attrs['clinic_id'].blank? && requested_clinic_slug.present?
    attrs['clinic_id'] ||= Clinic.find_by(slug: 'health-clinic')&.id

    doctor = Doctor.new(attrs)
    if doctor.save
      render json: doctor.as_api_json, status: :created
    else
      render json: { errors: doctor.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @doctor.update(doctor_params)
      render json: @doctor.as_api_json, status: :ok
    else
      render json: { errors: @doctor.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def remove
    removed_flag = params.key?(:removed) ? ActiveModel::Type::Boolean.new.cast(params[:removed]) : true
    @doctor.update!(removed: removed_flag)
    render json: @doctor.as_api_json, status: :ok
  end

  def restore
    @doctor.update!(removed: false)
    render json: @doctor.as_api_json, status: :ok
  end

  def destroy
    @doctor.update!(removed: true)
    render json: { message: 'Doctor marked as removed', doctor: @doctor.as_api_json }, status: :ok
  end

  private

  def set_doctor
    @doctor = Doctor.find(params[:id])
  end

  def apply_filters(scope)
    scope = filter_by_search(scope) if params[:search].present?
    scope = scope.where('LOWER(specialization) = ?', params[:specialization].downcase) if params[:specialization].present?
    scope = scope.where('LOWER(city) = ?', params[:city].downcase) if params[:city].present?
    scope = scope.where('rating >= ?', params[:min_rating].to_f) if params[:min_rating].present?
    scope = scope.where('fee <= ?', params[:max_fee].to_f) if params[:max_fee].present?
    scope
  end

  def filter_by_search(scope)
    term = "%#{ActiveRecord::Base.sanitize_sql_like(params[:search].to_s.strip)}%"
    scope.where(
      'name ILIKE :q OR specialization ILIKE :q OR city ILIKE :q OR bio ILIKE :q OR translations::text ILIKE :q',
      q: term
    )
  end

  def apply_sorting(scope)
    case params[:sort]
    when 'fee_asc' then scope.order(fee: :asc)
    when 'fee_desc' then scope.order(fee: :desc)
    when 'experience_desc' then scope.order(experience_years: :desc)
    when 'name_asc' then scope.order(name: :asc)
    else scope.order(rating: :desc, id: :asc)
    end
  end

  def doctor_params
    source = params[:doctor].is_a?(ActionController::Parameters) ? params[:doctor] : params
    source.permit(
      :name, :specialization, :speciality, :city, :fee, :photo, :picture, :image_key,
      :experience_years, :bio, :consultation_duration, :clinic_address, :address,
      :latitude, :longitude, :removed, :clinic_id,
      languages: [], available_days: [], translations: {}
    )
  end
end
