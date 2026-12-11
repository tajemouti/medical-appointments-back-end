class Api::V1::Admin::ReservationsController < ApplicationController
  before_action :authorize_admin!

  def index
    scope = Appointment.includes(:user, :clinic, doctor: %i[reviews clinic]).order(date: :desc, time_slot: :asc)
    scope = scope.for_clinic_slug(requested_clinic_slug) if requested_clinic_slug.present?
    scope = apply_filters(scope)

    render json: scope.map(&:as_api_json), status: :ok
  end

  private

  def apply_filters(scope)
    scope = scope.where(status: params[:status]) if params[:status].present?
    scope = scope.where(doctor_id: params[:doctor_id]) if params[:doctor_id].present?
    scope = scope.where(date: params[:date]) if params[:date].present?
    scope = scope.where(visit_type: params[:visit_type]) if params[:visit_type].present?
    scope = filter_by_search(scope) if params[:search].present?
    scope
  end

  def filter_by_search(scope)
    term = "%#{ActiveRecord::Base.sanitize_sql_like(params[:search].to_s.strip)}%"
    scope.joins(:user, :doctor).where(
      'users.name ILIKE :q OR users.username ILIKE :q OR doctors.name ILIKE :q OR doctors.specialization ILIKE :q OR appointments.city ILIKE :q',
      q: term
    )
  end
end
