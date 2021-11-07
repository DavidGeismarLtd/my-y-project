class GlobalConfigsLanguage < ApplicationRecord
  belongs_to :language
  belongs_to :global_config
end
