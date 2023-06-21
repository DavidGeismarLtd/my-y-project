# frozen_string_literal: true

require 'rails_helper'

describe LearningManagementSystems::ThreeSixtyLearning::UpdateSeatsAvailabilityService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:program) { create(:three_sixty_learning_program, account:) }
  let(:session) { create(:three_sixty_learning_session, program:, account:) }
  let(:learners_from_lms) do
    [
      OpenStruct.new(
        name: 'User from lms'
      )
    ]
  end
  let(:session_from_lms) do
    OpenStruct.new(
      hasUserLimit:,
      userLimit:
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
      LearningManagementSystems::ThreeSixtyLearning::UpdateSeatsAvailabilityService.call(session)
    end
    context 'lms session has no user limit', :no_user_limit do
      let(:hasUserLimit) { false }
      let(:userLimit) { nil }
      it "should flag session db has available if there's available space on the lms" do
        expect(session.fully_booked).to eq(false)
      end

      it 'should flag session db available seats as nil' do
        expect(session.reload.available_seats_count).to eq(nil)
      end
    end

    context "lms session has user limit but there's still seats available", :user_limit_available_seats do
      let(:hasUserLimit) { true }
      let(:userLimit) { 2 }
      it "should flag session db has available if there's available space on the lms" do
        expect(session.fully_booked).to eq(false)
      end
      it 'should flag session db available seats with the correct number of seats' do
        expect(session.available_seats_count).to eq(1)
      end
    end

    context 'lms session is fully_booked', :fully_booked do
      let(:hasUserLimit) { true }
      let(:userLimit) { 1 }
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
        Learning360::ApiResponseError,
        'programSession_not_found'
      )
    end
    it "should flag session db has available if there's available space on the lms" do
      expect do
        LearningManagementSystems::ThreeSixtyLearning::UpdateSeatsAvailabilityService.call(session)
      end.to change { ThreeSixtyLearning::Session.count }.from(1).to(0)
    end
  end
end
