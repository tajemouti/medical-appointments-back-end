Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'

  get 'up' => 'rails/health#show', as: :rails_health_check
  root 'portal#index'

  namespace :api do
    namespace :v1 do
      post '/login', to: 'auth#login'
      post '/signup', to: 'auth#signup'
      post '/demo_login', to: 'auth#demo_login'
      post '/admin_demo_login', to: 'auth#admin_demo_login'
      post '/admin_signup', to: 'auth#admin_signup'

      resources :users, only: [:create]
      resources :clinics, only: %i[index create update]

      resources :doctors, only: %i[index show create update destroy] do
        member do
          get :availability
          patch :remove
          patch :restore
        end
        resources :reviews, only: [:create]
      end

      resources :reservations, only: %i[index show create update destroy] do
        member do
          get :calendar, path: 'calendar.ics'
        end
      end

      # Legacy alias for backward compatibility
      resources :appointments, only: %i[index show create update destroy]

      namespace :admin do
        resources :reservations, only: [:index]
        resources :doctors, only: [:index]
        resources :reviews, only: [:index]
        get '/analytics', to: 'analytics#show'
      end

      get '/stats', to: 'stats#show'
      get '/health_reference/medications', to: 'health_reference#medications'
      get '/health_reference/conditions', to: 'health_reference#conditions'
      post '/ai_triage', to: 'ai_triage#create'
    end
  end
end
