require 'rails_helper'

RSpec.describe LearningManagementSystems::<%= @lms_name.classify %>::DataMappings::<%= name.classify %>Service, type: :service do
  let(:learning_item) { double('LearningItem', lms_data: { 'name' => 'Test Title' }) }
  subject { described_class.new(learning_item: learning_item) }

  describe '#initialize' do
    it 'initializes with lms_<%= name.underscore %>' do
      expect(subject.lms_<%= name.underscore %>).to eq(learning_item.lms_data)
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
