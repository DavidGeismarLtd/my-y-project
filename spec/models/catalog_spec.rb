# == Schema Information
#
# Table name: catalogs
#
#  id                           :bigint           not null, primary key
#  access_type                  :string           default("public"), not null
#  active_checkout_types_filter :boolean          default(TRUE)
#  active_fundings_filter       :boolean          default(FALSE)
#  active_languages_filter      :boolean          default(TRUE)
#  active_skills_filter         :boolean          default(TRUE)
#  allow_user_signin            :boolean          default(TRUE), not null
#  allow_user_signup            :boolean          default(TRUE), not null
#  description                  :text
#  is_default                   :boolean          default(FALSE), not null
#  name                         :string
#  public                       :boolean          default(TRUE)
#  slug                         :string
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#
# Indexes
#
#  index_catalogs_on_account_id                 (account_id)
#  index_catalogs_on_account_id_and_is_default  (account_id,is_default) UNIQUE WHERE (is_default = true)
#  index_catalogs_on_slug_and_account_id        (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#

require 'rails_helper'

RSpec.describe Catalog, type: :model do
  let(:account) { create(:account, :with_global_config) }
  let(:catalog) { create(:catalog, account:) }

  describe 'associations' do
    it { should have_many(:catalogs_products).dependent(:destroy) }
    it { should have_many(:products).through(:catalogs_products) }
    it { should have_many(:skills).through(:products) }
    it { should have_many(:authors).through(:products) }
    it { should have_many(:categories).through(:products) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it 'validates uniqueness of is_default within the same account' do
      # first catalog is already created by account
      new_catalog = FactoryBot.build(:catalog, account:, is_default: true)

      expect(new_catalog).not_to be_valid
      expect(new_catalog.errors[:is_default]).to include('can only have one default per account')
    end
  end

  describe 'friendly_id' do
    it 'should generate slug based on name' do
      catalog = create(:catalog, name: 'Test Catalog', account:)
      expect(catalog.slug).to eq('test-catalog')
    end
  end

  describe '#public_url' do
    context 'when catalog has a slug' do
      let(:catalog) { create(:catalog, name: 'Test Catalog', account:) }

      it 'returns the public URL for the catalog' do
        expect(catalog.public_url).to include("/catalogs/#{catalog.slug}")
        expect(catalog.public_url).to include(account.domain)
        expect(catalog.public_url).to include(account.subdomain)
        expect(catalog.public_url).to include(I18n.locale.to_s)
      end
    end
  end
end
