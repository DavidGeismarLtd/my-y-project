Rails.application.routes.draw do
  namespace :admin do
    resources :users
    resources :programs do
      post '/import_360', on: :collection, action: :import_360
      delete :image_cover, on: :member, action: :destroy_image_cover
    end
    resources :arguments
    resources :products
    resources :categories
    resources :authors
    resources :faq_items
    resources :registrations
    root to: 'users#index'
  end

  devise_for(
    :users,
    controllers: {
      registrations: 'devise_users/registrations',
      confirmations: 'confirmations'
    },
    path: '',
    path_names: {
      sign_in: 'login',
      sign_out: 'logout',
      sign_up: 'signup'
    }
  )

  constraints CanAccessFlipperUI do
    mount Flipper::UI.app(Flipper) => '/flipper'
  end

  get '/sso', to: 'single_sign_on#create', as: :sso

  get '/profile', to: 'users#show'
  match '/checkout', to: 'funnels#checkout', via: %i[get post]
  resources :stripe_sessions, only: [:create]
  get '/contact', to: 'contact_form_submissions#new', as: :contact
  resources :contact_form_submissions, only: [:create]
  resources :editable_fields, only: [:update]
  resources :categories, only: [:update]
  resources :custom_direct_uploads, only: [:create]
  resources :callback_form_submissions, only: [:create]
  resources :programs, only: %i[index show], path: 'formations'
  resources :addresses, only: [:create]
  resources :faq_items, only: [:index], path: 'faq'

  get '/mentions-legales', to: 'static_pages#legal_notice', as: 'legal_notice'
  get '/conditions-generales', to: 'static_pages#terms', as: 'terms'
  get '/politique-de-confidentialite', to: 'static_pages#confidentiality', as: 'confidentiality'
  get '/notre-mission', to: 'static_pages#our_mission', as: 'mission'
  get '/expertise-scientifique', to: 'static_pages#scientific_expertise', as: 'expertise'
  get '/methode-pedagogique', to: 'static_pages#pedagogical_method', as: 'pedagogical'
  get '/financement-formations', to: 'static_pages#financing', as: :financing

  namespace :stripe_webhooks do
    resources :events, only: [:create]
  end

  root to: 'static_pages#home'
  get '/merci', to: 'static_pages#thank_you', as: 'thank_you'
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
