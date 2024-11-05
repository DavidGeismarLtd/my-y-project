FactoryBot.define do
  factory :manager do
    password { 'password' }
    password_confirmation { 'password' }
    onboarding_tour_completed { true }
    access_control_list { YAML.load_file('config/acl_template.yml').with_indifferent_access }
  end
end
