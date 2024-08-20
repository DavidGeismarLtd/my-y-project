require 'rails_helper'

RSpec.describe LearningManagementSystems::CanvasInstructure::DataMappings::CourseService, type: :service do
  let(:learning_item) { double('LearningItem', lms_data: { 'name' => 'Test Title' }) }
  subject { described_class.new(learning_item:) }

  describe '#initialize' do
    it 'initializes with lms_course' do
      expect(subject.lms_course).to eq(learning_item.lms_data)
    end
  end

  describe '#call' do
    it 'returns a hash with yunoo_title' do
      result = subject.call
      expect(result).to be_a(Hash)
      expect(result[:yunoo_title]).to eq('Test Title')
    end
  end
end
