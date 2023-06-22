require 'rails_helper'

RSpec.describe SessionHasAvailableSeatsService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_shop, :with_default_currency_eur, :with_default_language_fr)
    end
    subject do
      described_class.call(
        learning_item_global_id: learning_item.to_global_id
      )
    end
    context 'learning_item is a group' do
      let(:learning_item) do
        create(:three_sixty_learning_group, account:)
      end
      it 'returns true' do
        expect(subject).to eq(true)
      end
    end

    context 'learning item is a session' do
      let(:author) do
        create(:author, account:)
      end
      let(:program) do
        create(:three_sixty_learning_program, account:, author:)
      end
      let(:learning_item) do
        create(:three_sixty_learning_session, account:, program:)
      end
      context 'session is not full' do
        before do
          allow_any_instance_of(ThreeSixtyLearning::Session).to receive(:fully_booked_on_lms?).and_return(false)
        end
        it 'returns true' do
          expect(subject).to eq(true)
        end
      end
      context 'session is full' do
        before do
          allow_any_instance_of(ThreeSixtyLearning::Session).to receive(:fully_booked_on_lms?).and_return(true)
        end
        it 'returns true' do
          expect(subject).to eq(false)
        end
      end
    end
  end
end
