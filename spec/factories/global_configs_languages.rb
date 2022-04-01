FactoryBot.define do
  factory :global_configs_language do
    association :global_config
    association :language
  end
end
