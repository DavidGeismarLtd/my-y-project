# frozen_string_literal: true

require 'rails_helper'

describe SingleSignOn::RedirectService do
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_shop,
      subdomain: 'test-program',
      lms_type:
    )
  end
  let(:user) { build(:user, account:) }

  subject do
    described_class.call(user)
  end

  context 'with account three_sixty learning' do
    let(:lms_type) { 'three_sixty_learning' }

    it 'calls the threes sixty learning service' do
      expect(SingleSignOn::ThreeSixtyLearning::RedirectService).to receive(:new).with(user)
    end
  end

  context 'with account moodle' do
    let(:lms_type) { 'moodle' }

    it 'calls the threes sixty learning service' do
      expect(SingleSignOn::Moodle::RedirectService).to receive(:new).with(user)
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
