# == Schema Information
#
# Table name: pages
#
#  id               :bigint           not null, primary key
#  description      :text
#  kind             :string
#  meta_description :text
#  name             :string
#  og_description   :text
#  og_title         :text
#  seo_title        :text
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  account_id       :bigint
#
# Indexes
#
#  index_pages_on_account_id  (account_id)
#
class Page < ApplicationRecord
  include TranslatableSupport
  include Tenantable
  # translations
  translates :meta_description, :og_description, type: :text, fallback_proc: proc {
                                                                               ActsAsTenant.current_tenant&.default_locale&.to_sym
                                                                             }
  translates :og_title, :seo_title, type: :string, fallback_proc: proc {
                                                                    ActsAsTenant.current_tenant&.default_locale&.to_sym
                                                                  }
  # associations
  has_many :editable_fields, dependent: :destroy
  # validations
  validates :name, uniqueness: { scope: :account_id }

  after_save :reset_cache

  private

  def reset_cache
    cached_keys = ::Cache::Service.instance.cached_keys
    keys_to_delete = cached_keys.keep_if do |k|
      k.starts_with?("#{account_id}__") && k.include?("page__#{name}")
    end
    keys_to_delete.each { |k| Rails.cache.delete(k) }
    Rails.cache.write(:yunoo_cache_keys, cached_keys - keys_to_delete, expires_in: 12.hours)
  end
end
