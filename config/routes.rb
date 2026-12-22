Rails.application.routes.draw do
  root "tools#index"
  resources :tools, only: :show do
    post :test, on: :member
  end

  # Returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
