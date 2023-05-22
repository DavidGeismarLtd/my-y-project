require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    let(:account) { create(:account) }
    subject(:user) { build(:user, :manager, account:, access_control_list:) }

    let(:valid_access_control_list) do
      # Provide a valid access control list here
      ::AccessControlListTemplates.account_owner_level.to_json
    end

    context 'with a valid access control list' do
      let(:access_control_list) { valid_access_control_list }

      it 'is valid' do
        expect(user).to be_valid
      end
    end

    context 'with an invalid access control list' do
      context 'when access control list is not a hash' do
        let(:access_control_list) { 'not a hash'.to_json }

        it 'is invalid' do
          expect(user).not_to be_valid
          expect(user.errors[:access_control_list]).to include('must be a hash')
        end
      end

      context 'when a key is missing' do
        let(:access_control_list) do
          hash = JSON.parse(valid_access_control_list)
          hash.delete('page')
          hash.to_json
        end

        it 'is invalid' do
          expect(user).not_to be_valid
          expect(user.errors[:access_control_list]).to include("must have key 'page'")
        end
      end

      # Add more contexts here for other types of invalid access control lists
    end
  end
end
