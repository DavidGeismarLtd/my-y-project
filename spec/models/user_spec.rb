require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'Associations' do
    it { should have_many(:legal_notice_acceptances) }
  end
  describe 'Validations' do
    describe 'Presence' do
      %i[first_name last_name password password_confirmation].each do |f|
        describe f.to_s do
          it { should validate_presence_of f }
        end
      end
    end
  end

  describe 'Callbacks' do
    describe 'after_create' do
      let(:user) { create(:user) }
      subject { user }
      context 'when sellsy server is ok' do
        it 'creates a Sellsy Client' do
          client_from_user_service = double
          allow(Sellsy::ClientFromUser).to receive(:new) { client_from_user_service }
          expect(client_from_user_service).to receive(:perform)
          user
        end
      end

      context 'when Sellsy server is ko' do
        it 'does not create the Sellsy and notifies sentry' do
          client_from_user_service = double
          random_error = RuntimeError.new('cannot create Sellsy client for some reason')
          allow(Sellsy::ClientFromUser).to receive(:new) { client_from_user_service }
          allow(client_from_user_service).to receive(:perform).and_raise(random_error)
          expect(Sentry).to receive(:capture_exception).with(random_error)
          user
        end
      end
    end
  end
end
