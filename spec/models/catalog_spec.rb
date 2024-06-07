# == Schema Information
#
# Table name: catalogs
#
#  id                           :bigint           not null, primary key
#  active_checkout_types_filter :boolean          default(TRUE)
#  active_fundings_filter       :boolean          default(FALSE)
#  active_languages_filter      :boolean          default(TRUE)
#  active_skills_filter         :boolean          default(TRUE)
#  description                  :text
#  is_default                   :boolean          default(FALSE), not null
#  name                         :string
#  slug                         :string
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#  organization_id              :bigint
#
# Indexes
#
#  index_catalogs_on_account_id                 (account_id)
#  index_catalogs_on_account_id_and_is_default  (account_id,is_default) UNIQUE WHERE (is_default = true)
#  index_catalogs_on_organization_id            (organization_id)
#  index_catalogs_on_slug_and_account_id        (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#

require 'rails_helper'

RSpec.describe Catalog, type: :model do
  let(:account) { create(:account, :with_global_config) }
  let(:organization) { create(:organization, account:) }
  let(:catalog) { create(:catalog, account:, organization:) }

  describe 'associations' do
    it { should belong_to(:organization).optional }
    it { should have_many(:catalogs_products).dependent(:destroy) }
    it { should have_many(:products).through(:catalogs_products) }
    it { should have_many(:skills).through(:products) }
    it { should have_many(:authors).through(:products) }
    it { should have_many(:categories).through(:products) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it 'validates uniqueness of is_default within the same account' do
      FactoryBot.create(:catalog, account:, is_default: true)
      new_catalog = FactoryBot.build(:catalog, account:, is_default: true)
      expect(new_catalog).not_to be_valid
      expect(new_catalog.errors[:is_default]).to include('has already been taken')
    end
  end

  describe 'before_save' do
    it 'ensures only one catalog is marked as default per account' do
      existing_default_catalog = FactoryBot.create(:catalog, account:, is_default: true)
      new_default_catalog = FactoryBot.create(:catalog, account:, is_default: true)

      existing_default_catalog.reload
      expect(existing_default_catalog.is_default).to be_falsey
      expect(new_default_catalog.is_default).to be_truthy
    end

    it "does not change the is_default status if it's not set to true" do
      existing_catalog = FactoryBot.create(:catalog, account:, is_default: false)
      new_catalog = FactoryBot.create(:catalog, account:, is_default: false)

      existing_catalog.reload
      expect(existing_catalog.is_default).to be_falsey
      expect(new_catalog.is_default).to be_falsey
    end
  end

  describe 'friendly_id' do
    it 'should generate slug based on name' do
      catalog = create(:catalog, name: 'Test Catalog', account:)
      expect(catalog.slug).to eq('test-catalog')
    end
  end
end
