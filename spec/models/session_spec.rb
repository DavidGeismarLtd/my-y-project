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
end
