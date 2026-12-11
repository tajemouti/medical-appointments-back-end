class Api::V1::Admin::DoctorsController < ApplicationController
  before_action :authorize_admin!

  def index
    scope = Doctor.includes(:reviews, :clinic).order(removed: :asc, id: :asc)
    scope = scope.for_clinic_slug(requested_clinic_slug) if requested_clinic_slug.present?
    scope = scope.where(removed: ActiveModel::Type::Boolean.new.cast(params[:removed])) if params.key?(:removed) && params[:removed].present?

    if params[:search].present?
      term = "%#{ActiveRecord::Base.sanitize_sql_like(params[:search].to_s.strip)}%"
      scope = scope.where('name ILIKE :q OR specialization ILIKE :q OR city ILIKE :q OR translations::text ILIKE :q', q: term)
    end

    render json: scope.map(&:as_api_json), status: :ok
  end
end
