# == Schema Information
#
# Table name: categories
#
#  id            :bigint           not null, primary key
#  display_image :boolean          default(FALSE), not null
#  identifier    :string           not null
#  lifecycle     :string           default(NULL)
#  lms_data      :jsonb            not null
#  lms_name      :string
#  lms_source    :string
#  slug          :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  account_id    :bigint           not null
#  lms_id        :string
#
# Indexes
#
#  index_categories_on_account_id                 (account_id)
#  index_categories_on_account_id_and_lms_id      (account_id,lms_id) UNIQUE WHERE (lms_id IS NOT NULL)
#  index_categories_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#  index_categories_on_slug_and_account_id        (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
require 'rails_helper'

RSpec.describe Category, type: :model do
  describe 'Associations' do
    it { should have_many(:categories_products).dependent(:destroy) }
    it { should have_many(:products) }
    # it { should belong_to(:account) }
    it { is_expected.to have_one_attached(:image) }
  end
end
