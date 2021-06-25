Rails.application.routes.draw do
  # redirects to marketing website if root_subdomain
  # ACCOUNT CREATION
  devise_for(
    :super_admins,
    path: 'super-admin',
    path_names: {
      sign_in: 'login',
      sign_out: 'logout'
    },
    controllers: {
      sessions: 'devise_super_admins/sessions'
    }
  )

  get '/terms-and-conditions', to: 'static_pages#platform_terms'
  constraints(Constraint::IsYunooPlatform.new) do
    require 'sidekiq/web'
    if Rails.env.production? || Rails.env.staging?
      Sidekiq::Web.use Rack::Auth::Basic do |username, password|
        # Protect against timing attacks:
        # - See https://codahale.com/a-lesson-in-timing-attacks/
        # - See https://thisdata.com/blog/timing-attacks-against-string-comparison/
        # - Use & (do not use &&) so that it doesn't short circuit.
        # - Use digests to stop length information leaking (see also ActiveSupport::SecurityUtils.variable_size_secure_compare)
        ActiveSupport::SecurityUtils.secure_compare(::Digest::SHA256.hexdigest(username), ::Digest::SHA256.hexdigest(ENV['SIDEKIQ_USERNAME'])) &
          ActiveSupport::SecurityUtils.secure_compare(::Digest::SHA256.hexdigest(password), ::Digest::SHA256.hexdigest(ENV['SIDEKIQ_PASSWORD']))
      end
    end
    mount Sidekiq::Web, at: '/sidekiq'
    get '/', to: redirect(ENV['MARKETING_SITE'], status: 302)
    namespace :register do
      resources :account_infos, only: %i[new create], path: ''
      resources :account_plans, only: %i[new create]
      resources :account_options, only: %i[new]
      resources :accounts, only:  [:create]
    end

    namespace :super_admin, path: 'super-admin' do
      resources :users do
        get 'masquerade', to: 'users#masquerade', as: :masquerade
        get 'reinvite', to: 'users#reinvite', as: :reinvite
      end
      resources :accounts
      resources :administrators do
        get 'masquerade', to: 'administrators#masquerade', as: :masquerade
        get 'reinvite', to: 'administrators#reinvite', as: :reinvite
      end
    end

    get 'subscriptions/success', to: 'plans_subscriptions#success_redirect'
  end

  namespace :admin do
    resources :programs do
      post '/import_360', on: :collection, action: :import_360
      delete :image_cover, on: :member, action: :destroy_image_cover
    end
    resources :sessions
    # resources :groups
    resources :courses_programs
    resources :group_items
    resources :products
    resources :authors
    resources :arguments
    resources :skills
    resources :programs_skills, only: :show
    constraints(Constraint::IsAccountWithSite.new) do
      resources :faq_items
    end
    resources :tickets
    resources :administrators
    resources :users
    resources :registrations
    resources :global_configs
    resources :app_styles
    root to: 'users#index'
  end

  constraints(Constraint::IsPremiumAccount.new) do
    devise_for(
      :users,
      path: '',
      controllers: {
        sessions: 'devise_users/sessions',
        registrations: 'devise_users/registrations',
        confirmations: 'confirmations',
        invitations: 'devise_users/invitations'
      }
    )
    resources :callback_form_submissions, only: [:create]
    get '/sso', to: 'single_sign_on#create', as: :sso
    get '/profile', to: 'users#show', as: :profile
    get 'users/masquerade/:user_id', to: 'users#masquerade_login', as: :user_masquerade
    get 'administrators/masquerade/:administrator_id', to: 'administrators#masquerade_login', as: :administrator_masquerade
  end

  devise_for(
    :administrators,
    path: 'admin',
    controllers: {
      invitations: 'devise_administrators/invitations',
      sessions: 'devise_administrators/sessions'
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
  resources :programs, only: %i[index show] do
     post '/search', on: :collection, to: 'programs#search'
  end
  match '/cart-checkout', to: 'cart_checkouts#create', via: %i[get post], as: :cart_checkouts
  match '/direct-checkout', to: 'direct_checkouts#create', via: %i[get post], as: :direct_checkouts
  get '/thank-you', to: 'static_pages#thank_you', as: 'thank_you'
  get '/stripe_account_links/generate', to: 'stripe_account_links#generate_link', as: :generate_stripe_account_link
  get '/terms', to: 'static_pages#terms', as: 'terms'

  match '/add_to_cart', to: 'carts#add',  via: %i[get post], as: :add_to_cart
  match '/remove_from_cart', to: 'carts#remove', via: %i[get post], as: :remove_from_cart
  get '/cart', to: 'carts#show', as: :cart

  constraints(Constraint::IsAccountWithSite.new) do
    root to: 'static_pages#home'

    resources :custom_direct_uploads, only: [:create]
    resources :faq_items, only: [:index], path: 'faq'
    get '/contact', to: 'contact_form_submissions#new', as: :contact
    get '/terms-and-conditions', to: 'static_pages#legal_notice', as: 'legal_notice'
    get '/confidentiality', to: 'static_pages#confidentiality', as: 'confidentiality'
    get '/our-mission', to: 'static_pages#our_mission', as: 'mission'
    get '/expertise', to: 'static_pages#expertise', as: 'expertise'
    get '/methodology', to: 'static_pages#pedagogical_method', as: 'pedagogical'
    resources :contact_form_submissions, only: [:create]
  end
  constraints(Constraint::IsAccountWithoutSite.new) do
    root to: 'programs#index', as: :root_without_site
  end
end
