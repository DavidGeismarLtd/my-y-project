Rails.application.routes.draw do
  # redirects to marketing website if root_subdomai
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
    # get '/', to: redirect(ENV['MARKETING_SITE'], status: 302)
    namespace :register do
      resources :accounts, only: %i[new create], path: ''
    end

    get 'subscriptions/success', to: 'plans_subscriptions#success_redirect'
  end

  namespace :admin do
    post '/import_360', to: 'application#import_360', as: :import_360
    resources :programs, except: [:create, :new, :destroy] do
      delete :image_cover, on: :member, action: :destroy_image_cover
    end
    resources :courses, except: [:create, :new, :destroy]
    resources :paths, except: [:create, :new, :destroy]
    resources :path_sessions, except: [:index, :create, :new, :destroy]
    resources :groups, except: [:create, :new, :destroy]
    resources :skills, except: [:create, :new, :destroy]
    resources :products_sessions, except: :index
    resources :languages, except: :index
    resources :sessions, except: :index
    resources :courses_programs, except: :index
    resources :group_items, except: :index
    resources :products
    resources :authors
    resources :arguments
    resources :organization_owners, only: :show
    resources :testimonials
    resources :frequently_asked_questions
    resources :learning_items_skills, only: [:show, :edit, :update]
    resources :tickets
    resources :training_budget_transactions, only: [:show, :new, :create]
    resources :organizations
    resources :organization_credits, only: :show
    resources :collaborators, only: :show
    resources :registrations, except: [:index, :edit, :update]
    root to: 'customers#index'
    resources :customers, except: [:new, :create, :index, :destroy]
    resources :payment_transactions, except: [:create, :new, :destroy] do
      get :export, on: :collection
      get 'regenerate_invoice', action: :regenerate_invoice
    end
    resources :registrations, except: [:create, :new, :destroy, :update]
    resources :billing_details, except: [:create, :new, :destroy]
    resources :managers
    resources :pages, except: [:create, :new, :destroy]
    resources :app_styles, except: [:create, :new, :destroy]
    resources :global_configs, except: [:create, :new, :destroy]
    resources :users
    resources :accounts
    resources :organization_owners, only: [:new, :create]
    resources :invoices, except: [:index, :edit, :update, :destroy]
  end

  namespace :stripe_webhooks do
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

  post '/reset-cart', to: 'carts#reset', as: :reset_cart
  match '/add_to_cart', to: 'carts#add',  via: %i[get post], as: :add_to_cart
  match '/remove_from_cart', to: 'carts#remove', via: %i[get post], as: :remove_from_cart
  get '/switch_locale/:locale', to: 'application#switch_locale', as: :switch_locale
  get '/sso', to: 'single_sign_on#create', as: :sso
  get '/stripe_account_links/generate', to: 'stripe_account_links#generate_link', as: :generate_stripe_account_link
  resource :user, only: [:destroy, :edit, :update]
  resources :tickets, only: :create
  post '/cpf-request', to: 'tickets#create_cpf_request', as: :create_cpf_request
  post '/sessionable-sessions-details', to: 'organizations#sessionable_sessions_details', as: :sessionable_sessions_details
  resources :organizations, only: [:new, :create, :show, :index] do
    scope module: :organizations do
      post 'enroll-collaborators-wizard/select-collaborators', to: 'enroll_collaborators_wizard#select_collaborators', as: :enroll_collaborators_wizard_select_collaborators
      post 'enroll-collaborators-wizard/validate-assignations', to: 'enroll_collaborators_wizard#validate_assignations', as: :enroll_collaborators_wizard_validate_assignations
      post 'enroll-collaborator-wizard/validate-assignations', to: 'enroll_collaborator_wizard#validate_assignations', as: :enroll_collaborator_wizard_validate_assignations
      post 'enroll-collaborators-wizard/register-to-learning-item', to: 'enroll_collaborators_wizard#register_to_learning_item', as: :enroll_collaborators_wizard_register_to_learning_item
      post 'enroll-collaborator-wizard/select-learning-items', to: 'enroll_collaborator_wizard#select_learning_items', as: :enroll_collaborator_wizard_select_learning_items
      post 'enroll-collaborator-wizard/register-to-learning-items', to: 'enroll_collaborator_wizard#register_to_learning_items', as: :enroll_collaborator_wizard_register_to_learning_items
    end
    post 'add-budget', to: 'organizations#add_budget', as: :add_budget
    post 'add-collaborators', to: 'collaborators#upload_list', as: :add_collaborators
    resources :collaborators, only: %i[create] do
      post 'registrations-modal', to: 'organizations#collaborator_registrations_modal', as: :registrations_modal
    end
    resources :organizations_users, only: :destroy
  end

  resources :stripe_sessions, only: [:create]
  resources :editable_fields, only: [:update]
  get '/sitemap.xml', to: 'sitemaps#show'
  get '/robots.txt', to: 'robots#show'
  resources :customer_portal_sessions, only: [:create]
  scope "(:locale)", locale: /#{Language::SUPPORTED.join('|')}/ do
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
      }
    )
    resources :languages, only: [:index, :show] do
      resources :products, only: :index
    end
    resources :skills, only: [:index, :show] do
      resources :products, only: :index
    end
    resources :invoices, only: [:index, :show]
    root to: 'products#index'
    get '/profile', to: 'users#show', as: :profile
    resources :groups, only: %i[index show]
    resources :products, only: %i[index show]
    post 'partials/sessions-modal', to: 'partials#sessions_modal', as: :sessions_modal
    get '/select-account', to: 'static_pages#select_account', as: :select_account
    get '/thank-you', to: 'static_pages#thank_you', as: :thank_you
    get '/contact', to: 'static_pages#contact', as: :contact
    get '/terms', to: 'static_pages#terms', as: :terms
    get '/maintenance', to: 'static_pages#maintenance', as: :maintenance
    get '/privacy-policy', to: 'static_pages#privacy_policy'
  end
end
