# == Route Map
#

Rails.application.routes.draw do

  if Rails.env.test?
    namespace :test do
      resource :session, only: %i[create]
    end
  end
  # redirects to marketing website if root_subdomai
  get '/terms-and-conditions', to: 'static_pages#platform_terms'
  namespace :magic_forms do
    resources :form_results, only: [:create]
  end

  constraints(Constraint::IsYunooPlatform.new) do

    namespace :rise_up do
      namespace :webhooks do
        # only one method accessible by POST #handle
        post 'users/handle', to: 'users#handle'
        post 'courses/handle', to: 'courses#handle'
        post 'groups/handle', to: 'groups#handle'
        post 'learning_paths/handle', to: 'learning_paths#handle'
        post 'course_registrations/handle', to: 'course_registrations#handle'
        post 'training_sessions/handle', to: 'training_sessions#handle' 
        post 'training_session_registrations/handle', to: 'training_session_registrations#handle'
        post 'learning_path_registrations/handle', to: 'learning_path_registrations#handle'
      end
    end
    
    namespace :stripe do
      get 'connected-accounts/registration-completed', to: 'connected_accounts#registration_completed', as: :connected_account_registration_completed
    end
    scope "(:locale)", locale: /#{Language::SUPPORTED.join('|')}/, defaults: { maglev_layout: true } do
      # post 'create-demo-account', to: 'accounts#create_demo_account'
      # get '/', to: 'accounts#new', as: :yunoo_root
      # get 'accounts/building/confirm', to: 'accounts/build#confirm_account_creation', as: :confirm_account_creation
      # post '/accounts/building/build', to: 'accounts/build#create', as: :build_account
      # put 'accounts/building/deploy', to: 'accounts/build#deploy_self_registered_account', as: :deploy_self_registered_account
      resources :build, controller: 'accounts/build'
      resources :accounts, only: [:create, :new, :show]
      get 'register/payment/success', to: "accounts#thank_you", as: :self_register_thank_you
    end
    post 'accounts/create-demo-account', to: 'accounts#create_demo_account'
    get 'accounts/validate_email', to: 'accounts#validate_email', as: :validate_email
    get 'accounts/validate_subdomain', to: 'accounts#validate_subdomain', as: :validate_subdomain
    require 'sidekiq/web'
    if Rails.env.production? || Rails.env.staging? || Rails.env.preview?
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
  end

  draw(:admin)
  draw(:organizations)
  draw(:api)
  draw(:ssls)

  namespace :stripe_webhooks do
    resources :events, only: [:create]
  end

  namespace :paystack_webhooks do
    resources :events, only: [:create]
  end

  devise_for(
    :users,
    path: '',
    only: :omniauth_callbacks,
    controllers: {
      omniauth_callbacks: 'devise_users/omniauth_callbacks',
      masquerades: 'devise_users/masquerades'
    }
  )




  post 'swap-registration/:registration_id', to: 'registrations#swap', as: :swap_registration
  post 'registrations/:registration_id/statistics', to: 'registrations#statistics', as: :registration_statistics
  post '/reset-cart', to: 'carts#reset', as: :reset_cart
  match '/add_to_cart', to: 'carts#add',  via: %i[get post], as: :add_to_cart
  match '/remove_from_cart', to: 'carts#remove', via: %i[get post], as: :remove_from_cart
  get '/switch_locale/:locale', to: 'application#switch_locale', as: :switch_locale
  get '/switch-currency/:currency', to: 'application#switch_currency', as: :switch_currency
  get '/sso', to: 'single_sign_on#create', as: :sso
  get '/yunoo-sso', to: 'single_sign_on#sign_in_yunoo', as: :yunoo_sso

  get '/stripe_account_links/generate', to: 'stripe_account_links#generate_link', as: :generate_stripe_account_link
  resources :tickets, only: :create
  resources :opportunities, only: :create
  post '/sessionable-sessions-details', to: 'organizations#sessionable_sessions_details', as: :sessionable_sessions_details

  resources :stripe_sessions, only: [:create]
  resources :editable_fields, only: [:update]
  get '/sitemap.xml', to: 'sitemaps#show'
  get '/robots.txt', to: 'robots#show'
  resources :customer_portal_sessions, only: [:create]

  STATIC_PAGES_PATHS = %w[select-account thank-you contact terms maintenance privacy-policy]

  # generate accept_quote route with quote_id as a post
  patch '/accept-quote/:id', to: 'quotes#accept_quote', as: :accept_quote
  patch '/cancel-quote/:id', to: 'quotes#cancel_quote', as: :cancel_quote

  scope "(:locale)", locale: /#{Language::SUPPORTED.join('|')}/, defaults: { maglev_layout: true } do
    namespace :rise_up do
      match 'waiting_list_registrations', to: 'waiting_list_registrations#create', via: [:get, :post]
      
      resources :trainings, only: [] do
        member do
          get :preview
        end
      end
    end
    namespace :stripe do
      get '/embedded-stripe-checkout', to: 'checkouts#embedded_checkout', as: :embedded_checkout
      post '/create-checkout-session', to: 'checkouts#create_checkout_session', as: :create_checkout_session
    end
    resources :catalogs, only: :show do
      get 'products/search', to: "products#search", as: :search_products
    end
    get "/learning-items", to: 'learning_items#index', as: :learning_items
    namespace :yunoo do
      resources :paths, only: [:show, :index] do
        member do
          get :finish
        end
        resources :steps, only: [:show], controller: 'paths', action: 'show_step'
      end
    end
    post 'tour/update_step', to: 'tours#update_step'
    post 'tour/complete', to: 'tours#complete'
     # resources :payment_links, only: [:show]
    resources :registration_requests, only: [:new, :create]
    post '/cpf-request', to: 'tickets#create_cpf_request', as: :create_cpf_request
    resources :quotes, only: [:create, :new, :show]
    resources :forced_revocation_links, only: %i[edit update]
    resource :user, only: [:destroy, :edit, :update]

    # static pages
    STATIC_PAGES_PATHS.each do |static_page_path|
        get "/#{static_page_path}", to: "static_pages##{static_page_path.gsub('-', '_')}", as: static_page_path.gsub('-', '_')
    end
    get 'product/:product_id/select-quantity', to: 'direct_checkouts#select_quantity', as: :select_quantity
    resource :cart
    # TODO SHOULD THAT BE MATCH ? get post ?
    match '/cart-checkout', to: 'cart_checkouts#create', via: %i[get post], as: :cart_checkouts
    match '/direct-checkout', to: 'direct_checkouts#create', via: %i[get post], as: :direct_checkouts
    devise_for(
      :users,
      path: '',
      skip: :omniauth_callbacks,
      controllers: {
        registrations: 'devise_users/registrations',
        sessions: 'devise_users/sessions',
        passwords: 'devise_users/passwords'
      }
    )

    devise_scope :user do
      get 'admin/sign_in', to: 'devise_users/sessions#new_admin', as: :new_admin_session
      post 'admin/sign_in', to: 'devise_users/sessions#create_admin', as: :create_admin_session
    end

    resources :entities, only: [:show, :index]
    resources :authors, only: [:index, :show]
    resources :languages, only: [:index, :show] do
      resources :products, only: :index
    end
    resources :categories, only: [:index] do
      resources :products, only: :index
    end

    resources :catalogs, only: :show do
      resources :products, only: :index
    end

    namespace :moodle do
      resources :courses, only: [:index, :show]
    end
    resources :skills, only: [:index, :show] do
      resources :products, only: :index
    end
    get 'products/search', to: "products#search", as: :search_products

    resources :invoices, only: [:index, :show, :create, :new]
    root to: 'catalogs#default', constraints: Constraint::LegacySiteConstraint.new
    get '/profile', to: 'users#show', as: :profile
    resources :groups, only: %i[index show]
    resources :products, only: %i[index show]
    get 'partials/sessions-modal', to: 'partials#sessions_modal', as: :sessions_modal
  end

  post "/maglev/api/pages/:page_id/translations", to: 'maglev_overrides/page_translations#create', as: :maglev_page_translations
  # [MAGLEV] For more information, go to https://doc.maglev.dev
  # [MAGLEV] Editor UI + preview endpoint
  
  mount Maglev::Pro::Engine => '/maglev', as: :maglev

  # # [Maglev] Sitemap.xml
  # get '/sitemap.xml', to: 'maglev/sitemap#index', constraints: Maglev::PreviewConstraint.new(preview_host: true)

  # [MAGLEV] CMS
  get '(*path)', to: 'maglev/page_preview#index', defaults: { path: 'index', maglev_layout: true }, constraints: Maglev::PreviewConstraint.new

end
