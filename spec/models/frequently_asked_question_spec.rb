require 'rails_helper'

RSpec.describe FrequentlyAskedQuestion, type: :model do
  it 'creates a FAQ item in DB' do
    expect { create(:frequently_asked_question) }.to change { described_class.count }.by(1)
  end
end
