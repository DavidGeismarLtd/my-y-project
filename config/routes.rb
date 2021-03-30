Rails.application.routes.draw do
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
  namespace :admin do
    resources :programs do
      post '/import_360', on: :collection, action: :import_360
      delete :image_cover, on: :member, action: :destroy_image_cover
    end
    resources :faq_items
    resources :tickets
    resources :sessions
    resources :administrators
    resources :users
    resources :arguments
    resources :products
    resources :authors
    resources :registrations
    resources :global_configs
    root to: 'users#index'
  end

  if Rails.env.production?
    # redirects to marketing website if root_subdomain
    get '/', to: redirect(ENV['MARKETING_SITE'], status: 302), constraints: lambda { |request| (request.subdomain.blank? && request.domain != 'yunoo.io') || ['www', 'app'].include?(request.subdomain) && request.domain == 'yunoo.io' }
  end


  # ACCOUNT CREATION
  ActsAsTenant.without_tenant do
    namespace :register do
      resources :account_infos, only: %i[new create], path: '', constraints: lambda { |request| request.subdomain.blank? || ['www', 'app'].include?(request.subdomain) }
      resources :account_plans, only: %i[new create], constraints: lambda { |request| request.subdomain.blank? || ['www', 'app'].include?(request.subdomain) }
      resources :account_options, only: %i[new], constraints: lambda { |request| request.subdomain.blank? || ['www', 'app'].include?(request.subdomain) }
      resources :accounts, only:  [:create], constraints: lambda { |request| request.subdomain.blank? || ['www', 'app'].include?(request.subdomain) }
    end
  end
  get 'subscriptions/success', to: 'plans_subscriptions#success_redirect'

  constraints(Constraint::IsPremiumAccount.new) do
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
    resources :callback_form_submissions, only: [:create]
    get '/sso', to: 'single_sign_on#create', as: :sso
    get '/profile', to: 'users#show', as: :profile
  end

  devise_for(
    :administrators,
    path: 'admin',
    controllers: {
      invitations: 'devise_administrators/invitations'
    },
    path_names: {
      sign_in: 'login',
      sign_out: 'logout'
    }
  )
  namespace :stripe_webhooks do
    resources :events, only: [:create]
  end


  resources :stripe_sessions, only: [:create]
  resources :editable_fields, only: [:update]
  resources :programs, only: %i[index show], path: 'formations'
  match '/checkout', to: 'funnels#checkout', via: %i[get post]
  get '/merci', to: 'static_pages#thank_you', as: 'thank_you'

  constraints(Constraint::IsAccountWithSite.new) do
    resources :custom_direct_uploads, only: [:create]
    resources :faq_items, only: [:index], path: 'faq'
    get '/contact', to: 'contact_form_submissions#new', as: :contact
    root to: 'static_pages#home'
    get '/mentions-legales', to: 'static_pages#legal_notice', as: 'legal_notice'
    get '/conditions-generales', to: 'static_pages#terms', as: 'terms'
    get '/politique-de-confidentialite', to: 'static_pages#confidentiality', as: 'confidentiality'
    get '/notre-mission', to: 'static_pages#our_mission', as: 'mission'
    get '/expertise-scientifique', to: 'static_pages#scientific_expertise', as: 'expertise'
    get '/methode-pedagogique', to: 'static_pages#pedagogical_method', as: 'pedagogical'
    get '/financement-formations', to: 'static_pages#financing', as: :financing
    get '/reglement-interieur', to: 'static_pages#house_rules', as: :house_rules
    resources :contact_form_submissions, only: [:create]
  end

  get '/', to: redirect(ENV['MARKETING_SITE'], status: 302)
end
