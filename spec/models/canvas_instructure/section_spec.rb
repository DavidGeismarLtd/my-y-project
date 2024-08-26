# == Schema Information
#
# Table name: canvas_instructure_sections
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE)
#  lifecycle             :string           default("live")
#  lms_data              :jsonb
#  lms_name              :string
#  slug                  :string
#  start_date            :datetime
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  account_id            :bigint           not null
#  course_id             :bigint           not null
#  lms_id                :string
#
# Indexes
#
#  index_can_sections_on_lms_id_and_account_id               (lms_id,account_id) UNIQUE
#  index_canvas_instructure_sections_on_account_id           (account_id)
#  index_canvas_instructure_sections_on_course_id            (course_id)
#  index_canvas_instructure_sections_on_slug_and_account_id  (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (course_id => canvas_instructure_courses.id)
#
# spec/models/canvas_instructure/section_spec.rb
require 'rails_helper'

RSpec.describe CanvasInstructure::Section, type: :model, skip: 'skip' do
  pending 'pending'
  let(:section) { create(:canvas_instructure_section) }

  describe 'validations' do
    it { should validate_presence_of(:lms_id) }
    it { should validate_presence_of(:lms_data) }
    it { should validate_presence_of(:account) }
  end

  describe 'associations' do
    it { should belong_to(:account) }
    it { should belong_to(:course) }
  end

  describe 'instance methods' do
    # Add your instance method tests here
  end

  describe 'class methods' do
    # Add your class method tests here
  end
end
