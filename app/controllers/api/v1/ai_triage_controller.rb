class Api::V1::AiTriageController < ApplicationController
  def create
    symptoms = params[:symptoms].to_s.strip
    if symptoms.blank?
      render json: { error: 'Please describe your symptoms to receive care navigation.' }, status: :unprocessable_entity
      return
    end

    result = AiTriageService.evaluate(symptoms:, locale: params[:locale] || 'en')
    render json: result, status: :ok
  end
end
