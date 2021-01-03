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
end
