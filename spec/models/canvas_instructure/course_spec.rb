# == Schema Information
#
# Table name: canvas_instructure_courses
#
#  id         :bigint           not null, primary key
#  lifecycle  :string           default("live")
#  lms_data   :jsonb
#  lms_name   :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_canvas_courses_on_slug_and_account_id                (slug,account_id) UNIQUE
#  index_canvas_instructure_courses_on_account_id             (account_id)
#  index_canvas_instructure_courses_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
# spec/models/canvas_instructure/course_spec.rb
require 'rails_helper'

RSpec.describe CanvasInstructure::Course, type: :model, skip: 'skip' do
  pending 'pending'
  let(:course) { create(:canvas_instructure_course) }

  describe 'validations' do
    it { should validate_presence_of(:lms_id) }
    it { should validate_presence_of(:lms_data) }
    it { should validate_presence_of(:account) }
  end

  describe 'associations' do
    it { should belong_to(:account) }
  end

  describe 'instance methods' do
    # Add your instance method tests here
  end

  describe 'class methods' do
    # Add your class method tests here
  end
end
