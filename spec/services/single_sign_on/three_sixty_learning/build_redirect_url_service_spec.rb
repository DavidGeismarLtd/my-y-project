# frozen_string_literal: true

require 'rails_helper'

describe SingleSignOn::ThreeSixtyLearning::BuildRedirectUrlService do
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur, :with_default_language_fr,
      :three_sixty_learning
    )
  end

  let(:program) { create(:three_sixty_learning_program, account:) }

  let(:path) { create(:three_sixty_learning_path, account:) }
  let(:user) { create(:user, account:) }
  let(:learning_item) { create(:three_sixty_learning_session, account:, program:) }

  subject do
    described_class.call(user:, learning_item:)
  end

  it 'returns a redirect url ' do
    expect(subject).to start_with(account.global_config.three_sixty_learning_base_url)
  end

  it 'with a jwt token' do
    expect(subject).to match(/&jwt=/)
  end

  it 'should include company id' do
    expect(subject).to match(account.global_config.three_sixty_learning_company_id)
  end

  context 'when learning item is a session' do
    it 'should include company id' do
      expect(subject).to match('session')
    end
  end
  context 'when learning item is a group' do
    let(:learning_item) { create(:three_sixty_learning_group, account:) }

    it 'returns the right url' do
      expect(subject).to match('group')
    end
  end
  context 'when learning item is a path session' do
    let(:learning_item) { create(:three_sixty_learning_path_session, account:, path:) }

    it 'returns the right url' do
      expect(subject).to match('paths')
    end
  end

  context 'when learning item is something else' do
    let(:learning_item) { create(:three_sixty_learning_program, account:) }

    it 'returns the right url' do
      expect(subject).to match('learningItems')
    end
  end
end
