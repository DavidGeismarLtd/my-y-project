# == Schema Information
#
# Table name: moodle_sections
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
#  course_id           :bigint           not null
#  lms_id              :string
#
# Indexes
#
#  index_moodle_sections_on_account_id             (account_id)
#  index_moodle_sections_on_course_id              (course_id)
#  index_moodle_sections_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (course_id => moodle_courses.id)
#
require 'rails_helper'

RSpec.describe Moodle::Section, type: :model do
  let(:section) { create(:moodle_section) }

  describe 'validations' do
    it { should validate_presence_of(:lms_id) }
    it { should validate_presence_of(:lms_name) }
    it { should validate_presence_of(:lms_data) }
    it { should validate_presence_of(:account) }
    it { should validate_presence_of(:course) }
  end

  describe 'associations' do
    it { should belong_to(:account) }
    it { should belong_to(:course).class_name('Course') }
  end

  describe 'instance methods' do
    # Add your instance method tests here
  end

  describe 'class methods' do
    # Add your class method tests here
  end
end
