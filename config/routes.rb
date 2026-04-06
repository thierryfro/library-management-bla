# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      namespace :auth do
        post "register", to: "registrations#create"
        post "login", to: "sessions#create"
        delete "logout", to: "sessions#destroy"
      end

      resources :books, only: %i[index show create update destroy]
      resources :borrowings, only: %i[index show create update destroy]

      namespace :librarian do
        resource :dashboard, only: [:show]
      end

      namespace :member do
        resource :dashboard, only: [:show]
      end
    end
  end
end
