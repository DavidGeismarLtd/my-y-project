require 'rails_helper'

RSpec.describe Organizations::EnrollCollaboratorWizard::CheckConsiderationForOperationService do
  describe '.call' do
    let(:subject) do
      described_class.call(
        organization:,
        products:
      )
    end
    context 'organization is managed with budget' do
      let(:management_mode) { 'budget' }
      context 'with enough budget for the operation' do
        it 'should return true' do
          expect(subject).to_be(true)
        end
      end
      context 'with enough budget for the operation' do
        it 'should return false' do
          expect(subject).to_be(false)
        end
      end
    end

    context 'organization is managed with credits' do
      let(:management_mode) { 'buy' }
      context 'with enough budget for the operation' do
        it 'should return true' do
          expect(subject).to_be(true)
        end
      end
      context 'with enough budget for the operation' do
        it 'should return false' do
          expect(subject).to_be(false)
        end
      end
    end
  end
end
