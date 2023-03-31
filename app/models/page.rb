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
    Rails.cache.delete_matched("*pages/#{name}*")
  end
end
