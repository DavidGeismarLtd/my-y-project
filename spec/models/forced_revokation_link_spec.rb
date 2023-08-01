# spec/models/forced_revokation_link_spec.rb
require 'rails_helper'

RSpec.describe ForcedRevokationLink, type: :model do
  it { should belong_to(:product) }
  it { should belong_to(:organization) }

  it 'has a valid factory' do
    expect(build(:forced_revokation_link)).to be_valid
  end

  describe 'status' do
    it "is valid with status 'active'" do
      expect(build(:forced_revokation_link, status: 'active')).to be_valid
    end

    it "is valid with status 'fullfilled'" do
      expect(build(:forced_revokation_link, status: 'fullfilled')).to be_valid
    end

    it 'is invalid with any other status' do
      expect(build(:forced_revokation_link, status: 'invalid_status')).not_to be_valid
    end
  end
end
