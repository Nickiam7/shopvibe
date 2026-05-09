Rails.application.routes.draw do
  devise_for :users

  root "products#index"

  resources :products, only: [ :index, :show ]
  resource  :cart, only: [ :show, :update ]
  resources :line_items, only: [ :create, :update, :destroy ]
  resources :orders, only: [ :index, :show ]

  namespace :checkout do
    get  "/",  action: :new
    post "/",  action: :create
  end

  post "webhooks/stripe", to: "webhooks#stripe"

  namespace :admin do
    root "dashboard#index"
    resources :products do
      resources :variants, only: [ :new, :create, :edit, :update, :destroy ]
    end
    resources :orders, only: [ :index, :show ]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
