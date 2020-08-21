Rails.application.routes.draw do
  devise_for :admins, skip: [:registrations]
  get '/contact', to: 'contact_form_submissions#new', as: :contact
  resources :contact_form_submissions, only: [:create]
  resources :editable_fields, only: [:update]
  resources :categories, only: [:update]
  resources :custom_direct_uploads, only: [:create]
  resources :trainings, only: [:index, :show], path: 'formations'
  get 'about', to: 'static_pages#about'
  root to: 'static_pages#home'
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
