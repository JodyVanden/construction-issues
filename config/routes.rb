Rails.application.routes.draw do
  resource :session, only: %i[new create destroy]
  resources :passwords, param: :token, only: %i[new create edit update]

  # Google OAuth
  post "/auth/:provider/callback", to: "omniauth#create", as: :omniauth_callback
  get  "/auth/failure",            to: redirect("/sessions/new"), as: :omniauth_failure

  # Member-scoped routes
  scope module: :member do
    resources :projects do
      resources :locations
      resources :issues do
        member do
          patch :status
        end
        resources :photos,   only: %i[create destroy]
        resources :comments, only: %i[create destroy]
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root "member/projects#index"
end
