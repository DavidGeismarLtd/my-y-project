# # frozen_string_literal: true
require 'rails_helper'

describe LearningManagementSystems::Moodle::SyncService do
  context 'resources dont exist' do
    let(:account) { create(:account, :moodle, :with_global_config) }
    let(:moodle_courses) do
      [{
        'id' => '1'
      }]
    end
    before do
      allow(account)
        .to receive(:lms_client)
        .and_return(
          double(
            courses: double(
              index: moodle_courses
            )
          )
        )
    end
    subject { described_class.call(account:) }

    it 'creates the moodle courses' do
      expect { subject }.to change { Moodle::Course.count }.from(0).to(1)
    end
  end
end
