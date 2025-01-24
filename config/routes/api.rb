constraints(Constraint::IsYunooApi.new) do
  Rails.application.routes.draw do
    namespace :api do
      namespace :v1 do
        resources :accounts, only: [:show] do
          collection do
            post :validate_yunoo_subdomain_availability, path: 'validate-yunoo-subdomain-availability'
            post :create_rise_up_account_test_payload, path: 'create-riseup-account-test-payload'
            post :create_rise_up_account, path: 'create-riseup-account'
            post :create_demo_account, path: 'create-demo-account'
          end
        end
      end
    end
  end
end