Rails.application.routes.draw do
  devise_for :users
  get 'inertia-example', to: 'inertia_example#index'
  root "pages#home"
  get "pages/home"

  get "up" => "rails/health#show", as: :rails_health_check
end
