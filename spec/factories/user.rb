FactoryBot.define do
  factory :user do
    initialize_with { type.present? ? type.constantize.new : User.new }
    association :account
    email { FFaker::Internet.email }
    lms_email { FFaker::Internet.email }
    first_name { FFaker::Name.first_name }
    last_name { FFaker::Name.last_name }
    password { '123456' }
    password_confirmation { '123456' }
    type { 'Customer' }
    skip_password_validation { true }
    onboarding_tour_completed { true }
    username { FFaker::Name.unique.name  }

    trait :with_registrations do
      registrations { build_list :registration, 3 }
    end

    # New trait for admin role
    trait :admin do
      after(:create) do |user|
        admin_role = Role.find_or_create_by!(name: 'Admin')
        user.roles << admin_role
      end
    end

    trait :account_owner do
      type { 'AccountOwner' }
    end

    trait :collaborator do
      type { 'Collaborator' }
    end

    trait :manager do
      type { 'Manager' }
    end

    trait :organization_owner do |_organization = nil|
      type { 'OrganizationOwner' }
    end

    trait :customer do
      type { 'Customer' }
    end

    trait :with_billing_detail do |_user|
      after(:create) do |user|
        create(:billing_detail, billable: user, account: user.account)
      end
    end

    trait :with_billing_detail_company do |_user|
      after(:create) do |user|
        create(:billing_detail, :company, billable: user, account: user.account)
      end
    end

    # Traits for registrations with specific learning items
    trait :with_yunoo_path_registrations do
      registrations { build_list :registration, 3, :with_yunoo_path }
    end

    trait :with_three_sixty_learning_path_session_registrations do
      registrations { build_list :registration, 3, :with_three_sixty_learning_path_session }
    end

    trait :with_three_sixty_learning_session_registrations do
      registrations { build_list :registration, 3, :with_three_sixty_learning_session }
    end

    trait :with_three_sixty_learning_group_registrations do
      registrations { build_list :registration, 3, :with_three_sixty_learning_group }
    end

    trait :with_rise_up_training_registrations do
      registrations { build_list :registration, 3, :with_rise_up_training }
    end

    trait :with_rise_up_training_path_registrations do
      registrations { build_list :registration, 3, :with_rise_up_training_path }
    end

    # INSERT_NEW_REGISTRATION_TRAIT
  end
end
