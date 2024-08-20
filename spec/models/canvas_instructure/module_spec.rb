# spec/models/canvas_instructure/module_spec.rb
require 'rails_helper'

RSpec.describe CanvasInstructure::Module, type: :model do
  let(:module) { create(:canvas_instructure_module) }

  describe 'validations' do
    it { should validate_presence_of(:lms_id) }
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
