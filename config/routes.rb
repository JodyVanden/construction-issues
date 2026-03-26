Rails.application.routes.draw do
  resource :session, only: %i[new create destroy]
  resources :passwords, param: :token, only: %i[new create edit update]

  # Google OAuth
  post "/auth/:provider/callback", to: "omniauth#create", as: :omniauth_callback
  get  "/auth/failure",            to: redirect("/sessions/new"), as: :omniauth_failure

  # Member-scoped routes (Phase 1 additions go here)
  scope module: :member do
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root "sessions#new"
end
