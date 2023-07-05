require 'rails_helper'

RSpec.describe OrganizationCtaComponent, type: :component do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:learning_item) { create(:three_sixty_learning_group, account:) }
  let(:product) { create(:product, account:, learning_item:) }
  let(:user) { create(:user, :organization_owner, account:) }
  let(:component) { described_class.new(product:, user:) }

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
  describe '#render?' do
    context 'when user is an organization owner' do
      let!(:organization) { create(:organization, account:, organization_owner_id: user.id) }

      it 'returns true' do
        expect(component.render?).to be_truthy
      end
    end

    context 'when user is not an organization owner' do
      let(:user) { create(:user, :customer, account:) }
      it 'returns false' do
        expect(component.render?).to be_falsy
      end
    end
  end

  describe '#cta_link' do
    let!(:organization) { create(:organization, account:, organization_owner_id: user.id) }
    context 'when product is in stripe checkout mode free' do
      before do
        allow(product).to receive(:stripe_checkout_mode_free?).and_return(true)
        render_inline(component)
      end

      it 'returns organization path' do
        expect(component.cta_link).to eq(Rails.application.routes.url_helpers.organization_path(user.organization))
      end
    end

    context 'when organization is in buy mode' do
      let!(:organization) { create(:organization, account:, organization_owner_id: user.id, management_mode: 'buy') }
      before do
        allow(product).to receive(:stripe_checkout_mode_free?).and_return(false)
        render_inline(component)
      end

      it "returns '#' as a link" do
        expect(component.cta_link).to eq('#')
      end
    end
  end

  describe '#data_attributes' do
    let!(:organization) { create(:organization, account:, organization_owner_id: user.id, management_mode: 'buy') }
    context 'when product is in stripe checkout mode free' do
      before do
        allow(product).to receive(:stripe_checkout_mode_free?).and_return(true)
        render_inline(component)
      end

      it 'returns an empty hash' do
        expect(component.data_attributes).to eq({})
      end
    end

    context 'when product is not in stripe checkout mode free' do
      before do
        allow(product).to receive(:stripe_checkout_mode_free?).and_return(false)
        render_inline(component)
      end

      it "returns a hash with 'action' key" do
        expect(component.data_attributes).to eq({ action: 'click->modal#open' })
      end
    end
  end
end
