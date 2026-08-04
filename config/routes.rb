Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  devise_for :users

  root to: "static#dashboard"
  get "people/:id", to: "static#person", as: :person

  resources :expenses, only: [:create]
  resources :settlements, only: [:create]
end
