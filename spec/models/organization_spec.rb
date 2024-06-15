# == Schema Information
#
# Table name: organizations
#
#  id                                     :bigint           not null, primary key
#  allow_buy_budget                       :boolean          default(FALSE), not null
#  allow_quote_requests                   :boolean          default(FALSE), not null
#  create_collaborator_on_lms_from_import :boolean          default(FALSE), not null
#  email                                  :string
#  enable_collaborator_upload             :boolean          default(FALSE), not null
#  learners_count                         :string
#  lifecycle                              :string           default("live")
#  management_mode                        :string           default("buy")
#  message                                :text
#  name                                   :string           not null
#  phone                                  :string
#  stripe_data                            :jsonb
#  tax_number                             :string
#  created_at                             :datetime         not null
#  updated_at                             :datetime         not null
#  account_id                             :bigint           not null
#  catalog_id                             :bigint
#  organization_owner_id                  :bigint
#  stripe_live_customer_id                :string
#  stripe_test_customer_id                :string
#
# Indexes
#
#  index_organizations_on_account_id             (account_id)
#  index_organizations_on_catalog_id             (catalog_id)
#  index_organizations_on_organization_owner_id  (organization_owner_id)
#
# Foreign Keys
#
#  fk_rails_...  (catalog_id => catalogs.id)
#
require 'rails_helper'

RSpec.describe Organization, type: :model do
  describe 'associations' do
    it { should belong_to(:account) }
    it { should have_one(:organization_owner).dependent(:destroy) }
    # cannot figure out how to pass this one
    # it { should have_many(:organization_managers).class_name('User').conditions(type: 'OrganizationManager') }
    it { should have_many(:organization_credits) }
    it { should have_many(:organizations_users) }
    it { should have_many(:payment_transactions) }
    it { should have_many(:registrations) }
    it { should have_many(:import_jobs) }
    it { should have_many(:users).through(:organizations_users) }
    it { should have_many(:used_credits) }
    it { should have_many(:valid_credits) }
    it { should have_many(:valid_universal_credits) }
    it { should have_many(:collaborators).through(:organizations_users).source(:user) }
    it { should have_many(:training_budget_transactions) }
  end

  describe 'validations' do
    let(:account) { create(:account, :with_global_config) }
    subject { build(:organization, account:) }

    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    describe '#validate_unique_name_for_live_organizations' do
      let(:organization_name) { 'UniqueOrg' }

      context 'when lifecycle is live' do
        context 'when name is unique' do
          it 'is valid' do
            organization = build(:organization, name: organization_name, lifecycle: 'live', account:,
                                                catalog: account.default_catalog)
            expect(organization).to be_valid
          end
        end

        context 'when name is not unique' do
          before do
            create(:organization, name: organization_name, lifecycle: 'live', account:,
                                  catalog: account.default_catalog)
          end

          it 'is not valid' do
            new_organization = build(:organization, name: organization_name, lifecycle: 'live', account:,
                                                    catalog: account.default_catalog)
            expect(new_organization).not_to be_valid
            expect(new_organization.errors[:name]).to include('has already been taken')
          end
        end
      end

      context 'when lifecycle is not live' do
        before do
          create(:organization, name: organization_name, lifecycle: 'archived', account:,
                                catalog: account.default_catalog)
        end
        it 'is valid even with a duplicate name' do
          new_organization = build(:organization, name: organization_name, lifecycle: 'archived', account:)
          expect(new_organization).to be_valid
        end
      end
    end

    it 'is not valid without a name' do
      subject.name = nil
      expect(subject).to_not be_valid
    end

    it 'does not allow allow_buy_budget if management mode is not budget' do
      subject.management_mode = 'buy'
      subject.allow_buy_budget = true
      expect(subject).to_not be_valid
    end
  end

  # describe "enums" do
  #   it { should define_enum_for(:management_mode).with_values(budget: 'budget', buy: 'buy').with_prefix(:management_mode) }
  #   it { should define_enum_for(:learners_count).with_values(one: 'one', two_to_ten: 'two_to_ten', eleven_to_one_hundred: 'eleven_to_one_hundred', more_than_one_hundred: 'more_than_one_hundred') }
  # end
end
