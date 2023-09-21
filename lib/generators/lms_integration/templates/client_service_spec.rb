require 'rails_helper'

RSpec.describe LearningManagementSystems::<%= @lms_name.camelize %>::ClientService, type: :service do
  let(:global_config) { double('GlobalConfig') }
  subject { described_class.new(global_config: global_config) }

  describe '#initialize' do
    it 'initializes with global_config' do
      expect(subject.global_config).to eq(global_config)
    end
  end

  describe '#call' do
    # Replace this with your actual test logic
    it 'executes the client authentication logic' do
      pending 'Add your test logic here'
    end
  end
end
