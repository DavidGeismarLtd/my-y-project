# frozen_string_literal: true

require 'rails_helper'

describe Sessions::UpdateSeatsAvailabilityService do
  let(:account) { create(:account, :with_global_config) }
  let(:program) { create(:program, account: account) }
  let(:session) { create(:session, program: program, account: account) }
  context 'lms session has no user limit' do
    before do
      allow(session).to receive(:get_from_lms).and_return(
        OpenStruct.new(
          hasUserLimit: false,
          userLimit: nil
        )
      )
      Sessions::UpdateSeatsAvailabilityService.call(session)
    end
    it "should flag session db has available if there's available space on the lms" do
      expect(session.fully_booked).to eq(false)
    end

    it 'should flag session db available seats as nil' do
      expect(session.available_seats_count).to eq(nil)
    end
  end

  context "lms session has user limit but there's still seats available" do
    before do
      allow(session).to receive(:get_from_lms).and_return(
        OpenStruct.new(
          hasUserLimit: true,
          userLimit: 2
        )
      )
      allow(session).to receive(:learners_from_lms).and_return(
        [
          OpenStruct.new(
            name: 'User from lms'
          )
        ]
      )
      Sessions::UpdateSeatsAvailabilityService.call(session)
    end
    it "should flag session db has available if there's available space on the lms" do
      expect(session.fully_booked).to eq(false)
    end
    it 'should flag session db available seats with the correct number of seats' do
      expect(session.available_seats_count).to eq(1)
    end
  end

  context 'lms session is fully_booked' do
    before do
      allow(session).to receive(:get_from_lms).and_return(
        OpenStruct.new(
          hasUserLimit: true,
          userLimit: 1
        )
      )
      allow(session).to receive(:learners_from_lms).and_return(
        [
          OpenStruct.new(
            name: 'User from lms'
          )
        ]
      )
      Sessions::UpdateSeatsAvailabilityService.call(session)
    end
    it "should flag session db has available if there's available space on the lms" do
      expect(session.fully_booked).to eq(true)
    end
    it 'should flag session db available seats with the correct number of seats' do
      expect(session.available_seats_count).to eq(0)
    end
  end
end
