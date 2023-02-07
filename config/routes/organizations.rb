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
  post 'collaborators-enrolled-in-learning-item', to: 'collaborators#enrolled_in_learning_item', as: :collaborators_enrolled_in_learning_item
  resources :collaborators, only: %i[create] do
    post 'registrations-modal', to: 'organizations#collaborator_registrations_modal', as: :registrations_modal
  end
  resources :organizations_users, only: :destroy
end
post 'registrations/:registration_id', to: 'organizations#registration_details', as: :registration_details



