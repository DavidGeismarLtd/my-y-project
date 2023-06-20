# == Schema Information
#
# Table name: global_configs_languages
#
#  id               :bigint           not null, primary key
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  account_id       :bigint           not null
#  global_config_id :bigint           not null
#  language_id      :bigint           not null
#
# Indexes
#
#  index_global_configs_languages_on_account_id        (account_id)
#  index_global_configs_languages_on_global_config_id  (global_config_id)
#  index_global_configs_languages_on_language_id       (language_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (global_config_id => global_configs.id)
#  fk_rails_...  (language_id => languages.id)
#
class GlobalConfigsLanguage < ApplicationRecord
  include Tenantable
  belongs_to :language
  belongs_to :global_config
  validates :language_id, uniqueness: { scope: :global_config_id }

  after_save :reset_cache

  private

  def reset_cache
    global_config.save
  end
end
