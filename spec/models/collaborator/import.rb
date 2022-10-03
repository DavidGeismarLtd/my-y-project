require 'rails_helper'

RSpec.describe Collaborator::Import, type: :model do
  describe 'save' do
    let(:account) { create(:account) }
    let(:import_job) { create(:import_job) }
    let(:organization) { create(:organization, account: account) }
    let(:expected_csv_string) do
      "first_name;last_name;email;organization;title;language;Country;City;Office;Department;Tech/Non-tech;Area;Role\r\nŁukasz;Prabhune;dageismar+1stwojciech@gmail.com;;;en;;;;;;;\r\nMałgorzata;Spierling;dageismar+2stwojciech@gmail.com;;;en;;;;;;;\r\nAnant;Świątek;dageismar+3stwojciech@gmail.com;;;en;;;;;;;\r\nAndrew Butler;Damięcki;dageismar+4stwojciech@gmail.com;;;en;;;;;;;"
    end
    subject { Collaborator::Import.new(import_job_id: import_job.id, organization_id: organization.id) }
    context 'numbers UTF-8 extract' do
      allow(import_job).to receive(:csv_file).and_return(double(url: '/numbers.csv'))
      it 'should render a correct string' do
        expect(subject.csv_file).to eq(expected_csv_string)
      end
    end

    context 'excel UTF-8 extract' do
      it 'should render a correct string' do
        expect(subject.csv_file).to eq(expected_csv_string)
      end
    end
  end
end
