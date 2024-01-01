# spec/factories/yunoo_paths_steps.rb
FactoryBot.define do
  factory :yunoo_paths_step, class: 'Yunoo::PathsStep' do
    association :path, factory: :yunoo_path
    association :step, factory: :yunoo_course # Assuming you have a factory for courses

    sequence(:position)

    account { path.account }
  end
end
