Rails.application.routes.draw do
  # --- Authentication -------------------------------------------------------
  resource  :session                                   # login (new/create) / logout (destroy)
  resource  :registration, only: %i[new create]        # sign up
  resources :passwords, param: :token, only: %i[new create edit update]  # password reset
  resources :devices, only: %i[index destroy] do       # logged-in devices (session management)
    delete :others, on: :collection, action: :destroy_others
  end

  # --- App -------------------------------------------------------------------
  root "home#top"

  resources :transactions
  resources :categories
  resources :budget_goals, except: :show

  get "reports/monthly", to: "reports#monthly", as: :reports_monthly
  get "reports/annual",  to: "reports#annual",  as: :reports_annual

  # --- PWA / health ----------------------------------------------------------
  get "manifest"       => "rails/pwa#manifest",       as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
