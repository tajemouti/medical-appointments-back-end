class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

  private

  def authorize_request
    token = extract_token
    if token.blank?
      render json: { error: 'Authorization token missing' }, status: :unauthorized
      return
    end

    decoded = JWT.decode(token, Rails.application.secret_key_base)[0]
    @current_user = User.find(decoded['id'])
  rescue JWT::DecodeError, ActiveRecord::RecordNotFound
    render json: { error: 'Unauthorized' }, status: :unauthorized
  end

  def extract_token
    header = request.headers['Authorization']
    return header.split.last if header.present?

    params[:token].presence
  end

  def render_not_found
    render json: { error: 'Resource not found' }, status: :not_found
  end
end
