require 'rails_helper'

RSpec.describe OrganizationForm, type: :model do
  let(:account) { create(:account) }

  describe '#save' do
    subject do
      build(:organization_form)
    end
    before { ActsAsTenant.current_tenant = account }
    context 'when valid' do
      it 'returns true' do
        expect(subject.save).to eq(true)
      end

      it 'creates the organization' do
        expect { subject.save }.to change { Organization.count }.by(1)
      end

      it 'creates the organization owner' do
        expect { subject.save }.to change { OrganizationOwner.count }.by(1)
      end

      it 'associates the organization to the organization owner' do
        subject.save
        organization_owner = OrganizationOwner.first
        organization = Organization.first
        expect(organization_owner.organization).to eq organization
      end
    end
    context 'when invalid' do
      let!(:organization) do
        create(:organization, name: 'org', account: account)
      end
      it 'returns false' do
        expect(subject.save).to eq(false)
      end
      context 'when name of organization is taken' do
        it 'adds an error to organization name' do
          subject.save
          expect(
            subject.errors.attribute_names.include?(:name)
          ).to eq(true)
        end
      end
      context 'when name of organization_owner_email is taken' do
        let!(:user) do
          create(:user, email: 'dageismar@gmail.com', account: account)
        end
        it 'adds an error to organization owner email' do
          subject.save
          expect(
            subject.errors.attribute_names.include?(:email)
          ).to eq(true)
        end
      end
    end
  end
end
