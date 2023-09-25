# # frozen_string_literal: true
require 'rails_helper'

describe LearningManagementSystems::Moodle::SyncService do
  context 'resources dont exist' do
    let(:account) { create(:account, :moodle, :with_global_config) }
    let(:moodle_courses) do
      [{
        'id' => '1',
        'displayname' => 'course 1'
      }]
    end
    before do
      allow(account)
        .to receive(:lms_client)
        .and_return(
          double(
            courses: double(
              index: moodle_courses,
              contents: []
            ),
            competencies: double(
              list_course_competencies: [],
              show: {}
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
