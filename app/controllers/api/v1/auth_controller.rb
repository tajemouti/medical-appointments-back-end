class Api::V1::AuthController < ApplicationController
  def login
    user = User.find_by(username: auth_params[:username])
    if user&.authenticate(auth_params[:password].to_s)
      render json: { token: user.generate_jwt, user: user.as_public_json }, status: :ok
    else
      render json: { error: 'Invalid username or password' }, status: :unauthorized
    end
  end

  def signup
    user = User.new(signup_params)
    if user.save
      render json: { token: user.generate_jwt, user: user.as_public_json }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def demo_login
    user = User.find_or_create_by!(username: 'demo_patient') do |u|
      u.name = 'Samira El Amrani'
      u.email = 'demo@healthclinic.dev'
      u.role = 'patient'
      u.password = 'password123'
      u.password_confirmation = 'password123'
    end

    render json: { token: user.generate_jwt, user: user.as_public_json }, status: :ok
  end

  def admin_demo_login
    user = User.find_or_initialize_by(username: 'clinic_admin')
    if user.new_record?
      user.assign_attributes(
        name: 'Dr. Karim Mansouri',
        email: 'admin@healthclinic.dev',
        role: 'admin',
        password: 'password123',
        password_confirmation: 'password123'
      )
      user.save!
    elsif user.role != 'admin'
      user.update!(role: 'admin')
    end

    render json: { token: user.generate_jwt, user: user.as_public_json }, status: :ok
  end

  def admin_signup
    user = User.new(signup_params.merge(role: 'admin'))
    if user.save
      render json: { token: user.generate_jwt, user: user.as_public_json }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def auth_params
    params.permit(:username, :password)
  end

  def signup_params
    source = params[:user].is_a?(ActionController::Parameters) ? params[:user] : params
    source.permit(:username, :name, :email, :password, :password_confirmation)
  end
end
