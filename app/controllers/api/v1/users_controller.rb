class Api::V1::UsersController < ApplicationController
  def create
    user = User.new(user_params)
    if user.save
      render json: { token: user.generate_jwt, user: user.as_public_json }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    source = params[:user].is_a?(ActionController::Parameters) ? params[:user] : params
    source.permit(:username, :name, :email, :password, :password_confirmation)
  end
end
