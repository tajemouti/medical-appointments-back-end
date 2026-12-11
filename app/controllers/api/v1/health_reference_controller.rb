class Api::V1::HealthReferenceController < ApplicationController
  def medications
    render json: HealthReferenceService.search_medications(params[:q], locale: params[:locale] || 'en'), status: :ok
  end

  def conditions
    render json: HealthReferenceService.search_conditions(params[:q], locale: params[:locale] || 'en'), status: :ok
  end
end
