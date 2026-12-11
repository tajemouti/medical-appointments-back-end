class Api::V1::ReviewsController < ApplicationController
  before_action :authorize_request

  def create
    doctor = Doctor.find(params[:doctor_id])
    review = doctor.reviews.build(review_params.merge(user: @current_user))

    if review.save
      doctor.reload
      render json: {
        review: review.as_api_json,
        doctor_rating: doctor.rating.to_f.round(2),
        reviews_count: doctor.reviews.count
      }, status: :created
    else
      render json: { errors: review.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def review_params
    source = params[:review].is_a?(ActionController::Parameters) ? params[:review] : params
    source.permit(:rating, :comment)
  end
end
