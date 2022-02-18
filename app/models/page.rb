# == Schema Information
#
# Table name: pages
#
#  id               :bigint           not null, primary key
#  description      :text
#  kind             :string
#  link_in_footer   :boolean          default(FALSE)
#  link_in_header   :boolean          default(FALSE)
#  meta_description :text
#  name             :string
#  og_description   :text
#  og_title         :text
#  path             :string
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
  translates :meta_description, :og_description, type: :text, fallback_proc: proc {
                                                                               ActsAsTenant.current_tenant.default_locale.to_sym
                                                                             }
  translates :og_title, :seo_title, type: :string, fallback_proc: proc {
                                                                    ActsAsTenant.current_tenant.default_locale.to_sym
                                                                  }
  acts_as_tenant(:account)
  has_many :editable_fields, dependent: :destroy
  belongs_to :account
  validates :name, uniqueness: { scope: :account_id }
end
