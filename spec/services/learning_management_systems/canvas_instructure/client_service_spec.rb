require 'rails_helper'

RSpec.describe LearningManagementSystems::CanvasInstructure::ClientService, type: :service, skip: 'skip' do
  pending 'Pending tests'
  let(:global_config) { double('GlobalConfig') }
  subject { described_class.new(global_config:) }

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
