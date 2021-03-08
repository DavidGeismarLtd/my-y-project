require 'rails_helper'

RSpec.describe Session, type: :model do
  describe 'Session.default_duration' do
    let(:dpc) { create(:program, :dpc) }
    let(:anything) { create(:program, %i[university masterclass].sample) }

    context 'when programs is dpc' do
      subject { Session.default_duration(dpc) }
      it { is_expected.to eq 1.month }
    end

    context 'when program is anything else' do
      subject { Session.default_duration(anything) }
      it { is_expected.to eq 6.month }
    end
  end

  describe 'Session.create_with_360' do
    subject do
      Session.create_with_360(
        start_date: Time.current,
        end_date: 6.months.from_now,
        program: program
      )
    end

    let(:program) { create(:program, :with_lms_data) }

    context 'when 360Learning session creation succeed' do
      it 'returns a session', vcr: { record: :new_episodes } do
        expect(subject).to be_a Session
      end

      it 'returns a session with lms_data', vcr: { record: :new_episodes, match_requests_on: %i[path method] } do
        expect(subject.lms_data).not_to eq '{}'
        expect(subject.lms_data['author']).to eq 'jp.djian@ecommerce-premium.com'
      end
    end

    context 'when 360Learning session creation fails' do
      it 'notifies Sentry' do
        expect(Sentry).to receive(:capture_message).once
        allow(LMS_CLIENT).to receive(:create_session).and_return({ error: 'something went wrong' })
        subject
      end
    end
  end
end
