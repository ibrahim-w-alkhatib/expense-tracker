Rails.application.routes.draw do
  devise_for :users, controllers: {
    sessions: "users/sessions",
    registrations: "users/registrations"
  }

  resources :wallets, only: [ :create, :update, :destroy ]
  resources :categories, only: [ :index, :create, :update, :destroy ]
  resources :transactions, only: [ :index, :create, :update, :destroy ]

  root "pages#home"

  get "up" => "rails/health#show", as: :rails_health_check
end
