class Api::V1::ReservationsController < ApplicationController
  before_action :authorize_request
  before_action :set_reservation, only: %i[show update destroy calendar]

  def index
    scope = @current_user.appointments.includes(doctor: :reviews).order(date: :asc, time_slot: :asc)
    scope = filter_by_status(scope) if params[:status].present?
    render json: scope.map(&:as_api_json), status: :ok
  end

  def show
    render json: @reservation.as_api_json, status: :ok
  end

  def create
    reservation = @current_user.appointments.build(reservation_params)
    if reservation.save
      render json: reservation.as_api_json, status: :created
    else
      render json: { errors: reservation.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @reservation.update(reservation_params)
      render json: @reservation.as_api_json, status: :ok
    else
      render json: { errors: @reservation.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @reservation.destroy!
    render json: { message: 'Reservation deleted', id: @reservation.id }, status: :ok
  end

  def calendar
    send_data(
      @reservation.to_ics,
      filename: "health-clinic-appointment-#{@reservation.id}.ics",
      type: 'text/calendar; charset=utf-8',
      disposition: 'attachment'
    )
  end

  private

  def set_reservation
    @reservation = @current_user.appointments.includes(doctor: :reviews).find(params[:id])
  end

  def filter_by_status(scope)
    case params[:status]
    when 'upcoming'
      scope.where(status: 'confirmed').where('date >= ?', Date.current)
    when 'past'
      scope.where(status: 'completed').or(scope.where(status: 'confirmed').where('date < ?', Date.current))
    else
      scope.where(status: params[:status])
    end
  end

  def reservation_params
    source = params[:reservation].is_a?(ActionController::Parameters) ? params[:reservation] : params
    source = params[:appointment] if params[:appointment].is_a?(ActionController::Parameters)
    source.permit(:doctor_id, :date, :time_slot, :appointment_time, :city, :status, :visit_type, :notes)
  end
end
