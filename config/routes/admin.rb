namespace :admin do
  namespace :yunoo do
    resources :paths
    resources :courses
    # resources :paths_steps
  end
  resources :opportunities, except: [:create, :new, :destroy, :edit, :update]
  resources :syncs, only: [:index]
  resources :stats, only: [:index]
  # design and configs
  resources :organizations, except: [:index, :show]
  resources :global_configs, except: [:create, :new, :destroy]
  resources :app_styles, except: [:create, :new, :destroy]

  resources :catalogs
  resources :catalogs_products, only: [:create, :destroy]
  # products
  resources :products do
    get :export, on: :collection
    delete :image_cover, on: :member, action: :detach_image_cover
    delete :banner, on: :member, action: :detach_banner
    delete :image_cover_3x1, on: :member, action: :detach_image_cover_3x1
    delete :image_cover_2x1, on: :member, action: :detach_image_cover_2x1
    delete :image_cover_5x2, on: :member, action: :detach_image_cover_5x2
    delete :course_program_pdf, on: :member, action: :detach_course_program_pdf
  end

  resources :entities
  resources :entities_products, only: [:create, :destroy]
  # product dependencies
  resources :authors
  resources :testimonials
  resources :frequently_asked_questions
  resources :categories
  resources :arguments
  resources :skills
  resources :forced_revocation_links, except: :index
  post '/import-from-lms', to: 'application#import_from_lms', as: :import_from_lms
  # namespace :rise_up do
  #   resources :modules, except: [:create, :new, :destroy]
  #   resources :trainings, except: [:create, :new, :destroy]
  # end
  namespace :rise_up do
    resources :parters, only: [:index, :show]
    resources :custom_headers
    resources :group_items, except: :index
    resources :groups, except: [:create, :new, :destroy]
  end
  namespace :moodle do
    resources :courses, except: [:create, :new, :destroy]
  end
  namespace :three_sixty_learning do
    resources :programs, except: [:create, :new, :destroy] do
      delete :image_cover, on: :member, action: :destroy_image_cover
    end
    resources :paths, except: [:create, :new, :destroy]
    resources :path_sessions, except: [:index, :create, :new, :destroy]
    resources :groups, except: [:create, :new, :destroy, :index]
    resources :courses, except: [:create, :new, :destroy]
    resources :sessions, except: :index
    resources :group_items, except: :index
    resources :courses_programs, except: :index
    resources :steps, except: [:index, :create, :new, :destroy]
  end
  # resources :payment_links, only: [:index, :create, :new, :destroy, :show]
  resources :registration_requests, only: [:index, :show, :edit, :update] do
    patch :approve, on: :member
    patch :approve_subject_to_payment, on: :member
    patch :reject, on: :member
    get :export, on: :collection
  end
  resources :subscriptions, except: [:new, :create, :edit, :update]
  # resources :billing_details, except: [:create, :new, :destroy]
  resources :invoices, only: [:show, :index]
  resources :quotes, only: [:show, :index]
  resources :payment_transactions, except: [:create, :new, :destroy] do
    get :export, on: :collection
    get 'regenerate_invoice', action: :regenerate_invoice
  end
  resources :languages, except: :index
  resources :categories_products, except: [:index, :edit]
  resources :learning_items_skills, only: [:show]
  resources :tickets
  resources :training_budget_transactions, only: [:show, :new, :create]
  resources :pages, except: [:create, :new, :destroy]

  resources :organizations do
    get :export, on: :collection
    patch :remove_organization_owner, on: :member
  end
  resources :organization_credits, only: [:show, :new, :create, :destroy]
  resources :collaborators, only: :show
  resources :registrations, except: [:index, :edit, :update] do
    get :export, on: :collection
  end
  root to: 'stats#index'
  resources :customers, except: [:new, :create, :destroy] do
    get :export, on: :collection
  end
  post '/learning_items/data-json', to: 'learning_items#data_json', as: :learning_item_data_json
  resources :registrations, except: [:create, :new, :destroy, :update]
  resources :users, only: [:edit]
  resources :account_owners, only: [:edit, :update, :show]
  resources :managers
  resources :organization_owners, only: [:new, :create,  :show]
  resources :invoices, except: [:index, :edit, :update, :destroy]
end
