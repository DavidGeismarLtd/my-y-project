scope "(:locale)", locale: /#{Language::SUPPORTED.join('|')}/, defaults: { maglev_layout: true } do
  resources :organizations, only: [:new, :create, :show, :index] do
    scope module: :organizations do
      get 'enroll-collaborators-wizard/select-collaborators', to: 'enroll_collaborators_wizard#select_collaborators', as: :enroll_collaborators_wizard_select_collaborators
      post 'enroll-collaborators-wizard/validate-assignations', to: 'enroll_collaborators_wizard#validate_assignations', as: :enroll_collaborators_wizard_validate_assignations
      post 'enroll-collaborator-wizard/validate-assignations', to: 'enroll_collaborator_wizard#validate_assignations', as: :enroll_collaborator_wizard_validate_assignations
      post 'enroll-collaborators-wizard/register-to-learning-item', to: 'enroll_collaborators_wizard#register_to_learning_item', as: :enroll_collaborators_wizard_register_to_learning_item
      get 'enroll-collaborator-wizard/select-learning-items', to: 'enroll_collaborator_wizard#select_learning_items', as: :enroll_collaborator_wizard_select_learning_items
      match 'enroll-collaborator-wizard/register-to-learning-items', to: 'enroll_collaborator_wizard#register_to_learning_items', via: %i[get post], as: :enroll_collaborator_wizard_register_to_learning_items
      get 'users/:user_id/registrations', to: 'registrations#registrations_for_user', as: :registrations_for_user
      get 'learning-item/registrations', to: 'registrations#registrations_for_learning_item', as: :registrations_for_learning_item
      get 'product/registrations', to: 'registrations#registrations_for_product', as: :registrations_for_product

    end
    post 'add-budget', to: 'organizations#add_budget', as: :add_budget
    post 'add-collaborators', to: 'collaborators#upload_list', as: :add_collaborators
    resources :collaborators, only: %i[create edit update show]
    resources :organizations_users, only: %i[destroy edit update]
  end

  resources :collaborators, only: %i[edit update show]
end


