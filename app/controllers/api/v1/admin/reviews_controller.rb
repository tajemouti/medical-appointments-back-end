class Api::V1::Admin::ReviewsController < ApplicationController
  before_action :authorize_admin!

  def index
    scope = Review.includes(:user, doctor: %i[clinic reviews]).order(created_at: :desc)
    scope = scope.joins(doctor: :clinic).where(clinics: { slug: requested_clinic_slug.downcase }) if requested_clinic_slug.present?
    scope = scope.where('reviews.rating >= ?', params[:min_rating].to_i) if params[:min_rating].present?
    scope = scope.where(rating: params[:rating].to_i) if params[:rating].present?

    render json: scope.map { |rev| rev.as_api_json(include_context: true) }, status: :ok
  end
end
