require 'rails_helper'

RSpec.describe AdministrationPolicy do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) do
    user = build(:user, :manager, account:, access_control_list:)
    user.save(validate: false)
    return user
  end
  let(:record) { create(:skill, account:) } # Replace with your actual model
  subject { described_class.new(user, record) }

  let(:access_control_list) do
    {
      'administration' => { 'new' => true, 'create' => false, 'edit' => false, 'show' => true, 'update' => true,
                            'destroy' => false, 'index' => true, 'export' => false }
    }.to_json
  end

  describe 'new?' do
    context 'when user is the account owner' do
      before do
        allow(subject).to receive(:current_account_owner?).and_return(true)
      end

      it 'returns true' do
        expect(subject.new?).to eq true
      end
    end

    context 'when user is not the account owner but has new access' do
      before do
        allow(subject).to receive(:current_account_owner?).and_return(false)
        allow(subject).to receive(:current_account_owner_or_manager?).and_return(true)
      end

      it 'returns true' do
        expect(subject.new?).to eq true
      end
    end

    # Add more tests here for other cases
  end

  # Add tests here for create?, edit?, etc.
end
