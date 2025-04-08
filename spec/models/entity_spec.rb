# == Schema Information
#
# Table name: entities
#
#  id                 :bigint           not null, primary key
#  color              :string
#  name               :string
#  position           :integer
#  slug               :string
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint           not null
#  rise_up_partner_id :bigint
#
# Indexes
#
#  index_entities_on_account_id          (account_id)
#  index_entities_on_rise_up_partner_id  (rise_up_partner_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (rise_up_partner_id => rise_up_partners.id)
#
require 'rails_helper'

RSpec.describe Entity, type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, :with_en_language)
  end
  let(:entity) { build(:entity, account: account) }

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:description) }
    it { should validate_length_of(:description).is_at_least(2).is_at_most(40) }
    it { should validate_presence_of(:color) }
    it { should allow_value('#FFFFFF', '#000', '#ff5733').for(:color) }
    it { should_not allow_value('red', '123456', '#GGGGGG').for(:color) }
  end

  describe 'associations' do
    it { should belong_to(:account) }
    it { should have_many(:entities_products).dependent(:destroy) }
    it { should have_many(:products).through(:entities_products) }
  end

  describe 'scopes' do
    let(:catalog) { create(:catalog, account:) }
    let(:product) { create(:product, :with_rise_up_training, account:, publication_status: { I18n.locale.to_s => 'true' }) }

    before do
      create(:catalogs_product, catalog: catalog, product: product)
      create(:entities_product, entity: entity, product: product)
      entity.save!
    end

    it 'returns published products in a given catalog' do
      expect(Entity.with_published_products_in_catalog(catalog)).to include(entity)
    end
  end

  describe '#to_param' do
    it 'returns the friendly_id when FriendlyId is enabled' do
      expect(entity.to_param).to eq(entity.slug)
    end
  end
end
