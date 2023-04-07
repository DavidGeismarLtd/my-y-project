# frozen_string_literal: true

require 'rails_helper'

describe LearningManagementSystems::RiseUp::UpdateSeatsAvailabilityService do
  let(:account) { create(:account, :with_global_config) }
  let(:training) { create(:rise_up_training, account:) }
  let(:session) { create(:rise_up_session_group, training:, account:) }
  let(:learners_from_lms) do
    [
      OpenStruct.new(
        id: 'lms-id-1'
      )
    ]
  end
  let(:session_from_lms) do
    OpenStruct.new(
      seats:
    )
  end
  context 'without errors' do
    before do
      allow(session).to receive(:retrieve_from_lms).and_return(
        session_from_lms
      )
      allow(session).to receive(:learners_from_lms).and_return(
        learners_from_lms
      )
      LearningManagementSystems::RiseUp::UpdateSeatsAvailabilityService.call(session)
    end
    context 'lms session has no user limit', :no_user_limit do
      let(:seats) { nil }
      it "should flag session db has available if there's available space on the lms" do
        expect(session.fully_booked).to eq(false)
      end

      it 'should flag session db available seats as nil' do
        expect(session.reload.available_seats_count).to eq(nil)
      end
    end

    context "lms session has user limit but there's still seats available", :user_limit_available_seats do
      let(:seats) { 2 }
      it "should flag session db has available if there's available space on the lms" do
        expect(session.fully_booked).to eq(false)
      end
      it 'should flag session db available seats with the correct number of seats' do
        expect(session.available_seats_count).to eq(1)
      end
    end

    context 'lms session is fully_booked', :fully_booked do
      let(:seats) { 1 }
      it "should flag session db has available if there's available space on the lms" do
        expect(session.fully_booked).to eq(true)
      end
      it 'should flag session db available seats with the correct number of seats' do
        expect(session.available_seats_count).to eq(0)
      end
    end
  end

  context 'lms session doesnt exist anymore' do
    before do
      allow(session).to receive(:retrieve_from_lms).and_raise(
        RiseUp::ApiResponseError,
        'not_found'
      )
    end
    it 'destroy the session locally' do
      expect do
        LearningManagementSystems::RiseUp::UpdateSeatsAvailabilityService.call(session)
      end.to change { RiseUp::SessionGroup.count }.from(1).to(0)
    end
  end
end
