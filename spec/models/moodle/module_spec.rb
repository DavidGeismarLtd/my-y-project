# == Schema Information
#
# Table name: moodle_modules
#
#  id                  :bigint           not null, primary key
#  duration_in_minutes :integer          default(0)
#  lifecycle           :string           default("live")
#  lms_data            :jsonb
#  lms_name            :string
#  position            :integer
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#  lms_id              :string
#  section_id          :bigint           not null
#
# Indexes
#
#  index_moodle_modules_on_account_id             (account_id)
#  index_moodle_modules_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_moodle_modules_on_section_id             (section_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (section_id => moodle_sections.id)
#
require 'rails_helper'

RSpec.describe Moodle::Module, type: :model do
  let(:module) { create(:moodle_module) }

  describe 'validations' do
    it { should validate_presence_of(:lms_id) }
    it { should validate_presence_of(:lms_name) }
    it { should validate_presence_of(:lms_data) }
    it { should validate_presence_of(:account) }
    it { should validate_presence_of(:section) }
  end

  describe 'associations' do
    it { should belong_to(:account) }
    it { should belong_to(:section).class_name('Section') }
  end

  describe 'instance methods' do
    # Add your instance method tests here
  end

  describe 'class methods' do
    # Add your class method tests here
  end
end
