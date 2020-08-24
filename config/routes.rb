Rails.application.routes.draw do
  resources :stripe_sessions, only: [:create]
  get '/contact', to: 'contact_form_submissions#new', as: :contact
  resources :contact_form_submissions, only: [:create]
  resources :callback_form_submissions, only: [:create]
  resources :trainings, only: [:index, :show], path: 'formations'
  get 'about', to: 'static_pages#about'
  root to: 'static_pages#home'
  get '/thank-you', to: 'static_pages#thank_you'
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
