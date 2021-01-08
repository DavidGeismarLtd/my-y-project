require 'rails_helper'

RSpec.describe Category, type: :model do
  let(:dpc) { create(:category, :dpc) }
  let(:masterclass) { create(:category, :masterclass) }
  let(:university) { create(:category, :university) }

  it 'should respond true to its name' do
    expect(dpc.dpc?).to be true
    expect(masterclass.masterclass?).to be true
    expect(university.university_certification?).to be true
  end

  it 'should respond false to others namese' do
    expect(dpc.masterclass?).to be false
    expect(dpc.university_certification?).to be false
    expect(masterclass.dpc?).to be false
    expect(masterclass.university_certification?).to be false
    expect(university.dpc?).to be false
    expect(university.masterclass?).to be false
  end
end
