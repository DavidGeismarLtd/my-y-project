# == Schema Information
#
# Table name: products
#
#  id                               :bigint           not null, primary key
#  cpf_training_url                 :string
#  display_image                    :boolean          default(TRUE)
#  display_price_kind               :string           default("price_without_tax")
#  duration_in_hours                :integer          default(0)
#  duration_in_minutes              :integer          default(0)
#  funding                          :string
#  learning_item_type               :string
#  only_show_in_available_languages :boolean          default(FALSE)
#  order                            :integer
#  price_cents                      :integer          default(0)
#  price_recurring_interval         :string
#  price_without_tax_cents          :integer          default(0)
#  ranking_percentage               :integer
#  sessions_selection_mode          :string
#  stripe_checkout_mode             :string           default("payment")
#  stripe_payment_mode              :string           default("test")
#  stripe_product_description       :string
#  stripe_product_name              :string
#  user_deactivation_period_in_days :integer
#  created_at                       :datetime         not null
#  updated_at                       :datetime         not null
#  account_id                       :bigint
#  author_id                        :bigint
#  learning_item_id                 :integer
#  stripe_live_price_id             :string
#  stripe_live_product_id           :string
#  stripe_test_price_id             :string
#  stripe_test_product_id           :string
#
# Indexes
#
#  index_products_on_account_id  (account_id)
#  index_products_on_author_id   (author_id)
#
# Foreign Keys
#
#  fk_rails_...  (author_id => authors.id)
#
require 'rails_helper'

RSpec.describe Registration, type: :model do
  let(:account) { create(:account, :with_global_config) }

  describe 'grant_access!' do
    let(:registration) do
      create(:registration, account:)
    end
    it 'creates a new access_history of type granted' do
      subject = registration.grant_access!
      expect(AccessHistory).change by(1)
      expect(AccessHistory.last.status).to eq('granted')
    end
    it 'updates registration status to granted' do
      expect(registration.access_status).to eq('granted')
    end

    context 'with stripe event' do
      let(:stripe_event) do
        create(:stripe_event, account:)
      end
      it 'associates access_history to stripe_event' do
        expect(registration.stripe_event_id).to eq(stripe_event.id)
      end
    end
  end

  describe 'revoke_access!' do
    let(:registration) do
      create(:registration, account:)
    end
    it 'creates a new access_history of type revoked' do
      subject = registration.grant_access!
      expect(AccessHistory).change by(1)
      expect(AccessHistory.last.status).to eq('revoked')
    end
    it 'updates registration status to granted' do
      expect(registration.access_status).to eq('revoked')
    end

    context 'with stripe event' do
      let(:stripe_event) do
        create(:stripe_event, account:)
      end
      it 'associates access_history to stripe_event' do
        expect(registration.stripe_event_id).to eq(stripe_event.id)
      end
    end
  end
end
