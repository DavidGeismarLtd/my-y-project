Rails.application.routes.draw do
  namespace :admin do
    resources :programs do
      post '/import_360', on: :collection, action: :import_360
      delete :image_cover, on: :member, action: :destroy_image_cover
    end
    resources :sessions
    resources :administrators
    resources :users
    resources :arguments
    resources :products
    resources :authors
    resources :registrations
    root to: 'users#index'
  end

  devise_for(
    :users,
    path: '',
    controllers: {
      registrations: 'devise_users/registrations',
      confirmations: 'confirmations',
      invitations: 'devise_users/invitations'
    },
    path_names: {
      sign_in: 'login',
      sign_out: 'logout',
      sign_up: 'signup'
    }
  )

  devise_for(
    :administrators,
    path: 'admin',
    path_names: {
      sign_in: 'login',
      sign_out: 'logout'
    }
  )

  constraints CanAccessFlipperUI do
    mount Flipper::UI.app(Flipper) => '/flipper'
  end

  get '/sso', to: 'single_sign_on#create', as: :sso

  match '/checkout', to: 'funnels#checkout', via: %i[get post]
  resources :stripe_sessions, only: [:create]
  resources :editable_fields, only: [:update]
  resources :custom_direct_uploads, only: [:create]
  resources :callback_form_submissions, only: [:create]
  resources :programs, only: %i[index show], path: 'formations'

  namespace :stripe_webhooks do
    resources :events, only: [:create]
  end

  get '/profile', to: 'users#show', as: :profile
  root to: 'programs#index'
  get '/merci', to: 'static_pages#thank_you', as: 'thank_you'
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
