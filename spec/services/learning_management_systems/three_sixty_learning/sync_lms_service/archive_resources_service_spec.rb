require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::ArchiveResourcesService, type: :service do
  let(:account) { create(:account, :with_global_config, lms_type: 'three_sixty_learning') }
  let(:service) { described_class.new(account:, plural_resource_name:, remote_data:) }

  describe '#call' do
    context 'when three_sixty_learning/path_session' do
      let(:plural_resource_name) { 'three_sixty_learning_path_sessions' }
      let(:remote_data) { [double('ThreeSixtyLearning::PathSession', sessionId: 'remote_id_1')] }
      let(:path) { create(:three_sixty_learning_path, account:) }
      before do
        create(:three_sixty_learning_path_session, account:, path:, lms_id: 'remote_id_1')
        create(:three_sixty_learning_path_session, account:, path:, lms_id: 'remote_id_2')
        allow(service).to receive(:remote_data).and_return(remote_data)
      end

      it 'archives resources absent from LMS' do
        # expect three sisxtylearning path session where archived to change from 0 to 1
        service.call
        expect(ThreeSixtyLearning::PathSession.where(lifecycle: 'archived').count).to eq(1)
        expect(ThreeSixtyLearning::PathSession.where(lifecycle: 'live').count).to eq(1)
      end
    end

    context 'when three_sixty_learning/session' do
      let(:plural_resource_name) { 'three_sixty_learning_sessions' }
      let(:remote_data) { [double('ThreeSixtyLearning::Session', _id: 'remote_id_1')] }
      let(:program) { create(:three_sixty_learning_program, account:) }
      before do
        create(:three_sixty_learning_session, program:, account:, lms_id: 'remote_id_1')
        create(:three_sixty_learning_session, program:, account:, lms_id: 'remote_id_2')
        allow(service).to receive(:remote_data).and_return(remote_data)
      end

      it 'archives resources absent from LMS' do
        service.call
        expect(ThreeSixtyLearning::Session.where(lifecycle: 'archived').count).to eq(1)
        expect(ThreeSixtyLearning::Session.where(lifecycle: 'live').count).to eq(1)
      end
    end
  end
end
