# == Schema Information
#
# Table name: yunoo_courses
#
#  id                  :bigint           not null, primary key
#  duration_in_minutes :integer
#  identifier          :string           not null
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#
# Indexes
#
#  index_courses_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#  index_yunoo_courses_on_account_id           (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
require 'rails_helper'

RSpec.describe Yunoo::Course, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:account) }
  end

  describe 'validations' do
    subject { create(:yunoo_course) }

    # it { is_expected.to validate_presence_of(:name) }
    # it { is_expected.to validate_presence_of(:description) }
    # it { is_expected.to validate_numericality_of(:duration_in_minutes).is_greater_than(0) }
    it { is_expected.to validate_uniqueness_of(:identifier).scoped_to(:account_id) }
  end

  # Add more tests here as per your application requirements
end
