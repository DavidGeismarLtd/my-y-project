# frozen_string_literal: true

require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.describe 'Visit product page', type: :feature do
  include_context 'basic_account_context'
  include_context 'features_base_context'
  include_context 'signed_in_customer_context'

  let(:lms_type) { 'three_sixty_learning' }
  context 'general' do
    it 'shows customer personal informations' do
    end
  end

  context 'when stripe_invoicing is activated' do
    it 'shows a link to redirect to stripe customer portal' do
    end
  end

  context 'when stripe_invoicing is not activated' do
    it 'shows customer invoices' do
    end
  end
end
