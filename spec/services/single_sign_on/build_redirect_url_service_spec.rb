# frozen_string_literal: true

require 'rails_helper'

describe SingleSignOn::BuildRedirectUrlService do
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur, :with_default_language_fr,
      :with_shop,
      subdomain: 'test-program',
      lms_type:
    )
  end

  let(:user) { create(:user, account:) }

  subject do
    user.account.reload
    described_class.call(user:, learning_item_global_id: learning_item.to_global_id.to_s)
  end

  context 'with account three_sixty learning' do
    let(:learning_item) { create(:three_sixty_learning_session, account:) }
    let(:lms_type) { 'three_sixty_learning' }

    it 'calls the threes sixty learning service' do
      expect(SingleSignOn::ThreeSixtyLearning::BuildRedirectUrlService).to receive(:call).with(user:, learning_item:)
      subject
    end
  end

  context 'with account moodle' do
    let(:learning_item) { create(:moodle_course, account:) }
    let(:lms_type) { 'moodle' }
    it 'calls the moodle service' do
      expect(SingleSignOn::Moodle::BuildRedirectUrlService).to receive(:call).with(user:, learning_item:)
      subject
    end
  end

  # it 'returns a redirect url ' do
  #   expect(subject).to start_with(global_config.lms_base_url)
  # end
  #
  # it 'with a jwt token' do
  #   expect(subject).to match(/&jwt=/)
  # end
  #
  # it 'should include company id' do
  #   expect(subject).to match(global_config.learning_company_id)
  # end
end
