require 'rails_helper'

RSpec.describe Argument, type: :model do
  it 'creates a new argument item in DB' do
    expect { create(:argument) }.to change { described_class.count }.by(1)
  end
end
