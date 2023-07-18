# == Schema Information
#
# Table name: forced_revokation_links
#
#  id                        :bigint           not null, primary key
#  expiration_datetime       :datetime
#  required_revokation_count :integer
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  organization_id           :bigint           not null
#  product_id                :bigint           not null
#
# Indexes
#
#  index_forced_revokation_links_on_organization_id  (organization_id)
#  index_forced_revokation_links_on_product_id       (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (product_id => products.id)
#
class ForcedRevokationLink < ApplicationRecord
  include Tenantable
  belongs_to :product
  belongs_to :organization
end
