require 'rails_helper'

RSpec.describe LearningManagementSystems::Moodle::DataMappings::CourseService do
  describe '.call' do
    let(:account) { create(:account, :moodle) }
    let(:moodle_course) { create(:moodle_course, account:) }
    it 'returns a hash' do
      expect(described_class.call(learning_item: moodle_course)).to eq({})
    end
  end
end
