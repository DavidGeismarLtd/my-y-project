Rails.application.routes.draw do
  namespace :admin do
      resources :users
      resources :trainings
      resources :categories
      resources :trainers
      resources :callback_form_submissions
      resources :contact_form_submissions

      root to: "users#index"
    end
  devise_for :users, skip: [:registrations]
  resources :stripe_sessions, only: [:create]
  get '/contact', to: 'contact_form_submissions#new', as: :contact
  resources :contact_form_submissions, only: [:create]
  resources :editable_fields, only: [:update]
  resources :categories, only: [:update]
  resources :custom_direct_uploads, only: [:create]
  resources :callback_form_submissions, only: [:create]
  resources :trainings, only: [:index, :show], path: 'formations'
  get '/qui-sommes-nous', to: 'static_pages#about', as: 'about'
  root to: 'static_pages#home'
  get '/merci', to: 'static_pages#thank_you', as: 'thank_you'
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
