require 'rails_helper'

RSpec.describe Yunoo::Course, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:account) }
  end

  describe 'validations' do
    subject { create(:yunoo_course) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_numericality_of(:duration_in_minutes).is_greater_than(0) }
    it { is_expected.to validate_uniqueness_of(:identifier).scoped_to(:account_id) }
  end

  describe 'modules' do
    it 'includes IdentifierSupport module' do
      expect(described_class.included_modules).to include(IdentifierSupport)
    end

    it 'includes Tenantable module' do
      expect(described_class.included_modules).to include(Tenantable)
    end
  end

  # Add more tests here as per your application requirements
end
