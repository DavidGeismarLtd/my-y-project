# == Schema Information
#
# Table name: forced_revokation_links
#
#  id                        :bigint           not null, primary key
#  expiration_date           :date
#  required_revokation_count :integer
#  status                    :string
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  account_id                :bigint           not null
#  organization_id           :bigint           not null
#  product_id                :bigint           not null
#
# Indexes
#
#  index_forced_revokation_links_on_account_id       (account_id)
#  index_forced_revokation_links_on_organization_id  (organization_id)
#  index_forced_revokation_links_on_product_id       (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (product_id => products.id)
#
require 'rails_helper'

RSpec.describe ForcedRevokationLink, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
