require 'rails_helper'

RSpec.describe Collaborator::Import, type: :model do
  describe 'Associations' do
    it { should have_one(:ownable_account).class_name('Account') }
  end
end
