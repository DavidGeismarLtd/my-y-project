require 'rails_helper'

RSpec.describe HandleGuestCustomerService do
  describe '.perform' do
    let(:checkout_session) { create(:checkout_session) }
    let(:stripe_event) { create(:stripe_event) }
    let(:payment_transaction) { create(:payment_transaction) }

    context 'customer is guest and buying for the first time with an unused email' do
      xit 'update lms_email with the checkout session email and return the guest customer' do
      end
    end
    context 'customer is guest and buying for the first time with a checkout session email used by a previous non guest customer' do
      xit 'should associate the previous non guest customer to the registration' do
      end
    end
    context 'customer is guest and buying for the first time with a checkout session email used by a previous guest customer ( as lms_email )' do
      context 'checkout session email guest is same as previous guest lms_email' do
        xit 'it should updated lms_email of the new guest with a checkout session email alias increment' do
        end
      end
      context 'checkout session email guest (computed as alias) is same as previous guest lms_email' do
        xit 'it should updated lms_email of the new guest with a checkout session email alias increment' do
        end
      end
    end

    context 'customer is guest and buying for the first time with a checkout session email used by a previous non guest customer' do
    end
  end
end
