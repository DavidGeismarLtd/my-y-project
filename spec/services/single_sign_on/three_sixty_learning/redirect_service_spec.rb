# frozen_string_literal: true

require 'rails_helper'

describe SingleSignOn::RedirectService do
  let!(:account) do
    create(
      :account,
      :with_global_config,
      :three_sixty_learning
    )
  end

  let(:user) { build(:user, account:) }

  subject do
    described_class.call(user, learning_item)
  end

  context 'when learning item is a session' do
    let(:learning_item) { create(:session, account:) }

    it 'returns the right url' do
      expect(subject).to eq('something')
    end
  end
  context 'when learning item is a group' do
    let(:learning_item) { create(:session, account:) }

    it 'returns the right url' do
      expect(subject).to eq('something')
    end
  end
  context 'when learning item is a path session' do
    let(:learning_item) { create(:path_session, account:) }

    it 'returns the right url' do
      expect(subject).to eq('something')
    end
  end

  context 'when learning item is something else' do
    let(:learning_item) { create(:session, account:) }

    it 'returns the right url' do
      expect(subject).to eq('something')
    end
  end
end
