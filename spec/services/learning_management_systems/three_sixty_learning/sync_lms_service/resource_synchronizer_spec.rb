require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::SyncService::ResourceSynchronizer, type: :service do
  let(:account) { create(:account, :with_global_config, lms_type: 'three_sixty_learning') }
  let(:service) { described_class.new(account, 'three_sixty_learning/path_session') }
  let(:remote_data) do
    [double('ThreeSixtyLearning::PathSession', sessionId: 'remote_id_1'),
     double('ThreeSixtyLearning::PathSession', sessionId: 'remote_id_2')]
  end

  before do
    allow(service).to receive(:remote_data).and_return(remote_data)
    allow(::ThreeSixtyLearning::UpsertResourceJob).to receive(:perform_now).and_return(true)
  end

  describe 'synchronize!' do
    it 'archives resources absent from LMS' do
      expect(::LearningManagementSystems::ThreeSixtyLearning::ArchiveResourcesService).to receive(:call).with(
        account:, plural_resource_name: 'three_sixty_learning_path_sessions', remote_data:
      )
      service.synchronize!
    end

    it 'upserts resources' do
      expect(::ThreeSixtyLearning::UpsertResourceJob).to receive(:perform_now).twice
      service.synchronize!
    end
  end
end
