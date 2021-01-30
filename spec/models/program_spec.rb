# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Program, type: :model do

  describe '#open_for_registrations_session' do
    it 'returns the earliest unstarted session' do
      program_with_sessions = create(:program)
      create(
        :session,
        program: program_with_sessions,
        start_date_time: DateTime.parse('2021-12-31T16:08:37.470Z'),
        end_date_time: DateTime.parse('2022-01-22T16:08:37.470Z'),
        lms_data: {
          '_id' => '123',
          'startDate' => '2021-12-31T16:08:37.470Z'
        }
      )
      create(
        :session,
        program: program_with_sessions,
        start_date_time: DateTime.parse('2021-12-27T16:08:37.470Z'),
        end_date_time: DateTime.parse('2021-12-31T16:08:37.470Z'),
        lms_data: {
          '_id' => '234',
          'startDate' => '2021-12-27T16:08:37.470Z'
        }
      )
      open_session = program_with_sessions.open_for_registrations_session
      expect(open_session._id).to eq '234'
    end
  end
  describe '.create_or_update_from_360' do
    let(:lms_program) do
      Learning360::ProgramTemplate.new({
                                         '_id' => '5f58f89755fcd368997fbcf9',
                                         'name' => "Parodontologie\n",
                                         'description' => 'Un cours de parodonto',
                                         'author' => 'test_author@gmail.com'
                                       })
    end
    before do
      existing_program
      existing_author
      Program.create_or_update_from_360(lms_program)
    end
    context('with existing program') do
      let(:existing_program) do
        create(
          :program,
          lms_data: {
            '_id' => '5f58f89755fcd368997fbcf9'
          }
        )
      end
      let(:existing_author) { nil }
      it 'updates the program lms_data' do
        expect(Program.first.lms_data['name']).to eq "Parodontologie\n"
      end
    end

    context('without existing program') do
      let(:existing_program) do
        nil
      end
      let(:existing_author) { nil }
      it 'creates the program' do
        expect(Program.first.title).to eq "Parodontologie\n"
      end
    end

    context('without an existing author') do
      let(:existing_program) do
        nil
      end
      let(:existing_author) { nil }
      it 'creates the author' do
        expect(Author.first.email).to eq 'test_author@gmail.com'
      end

      it 'associates the author with the program' do
        expect(Program.first.author.id).to eq Author.first.id
      end
    end

    context('with an existing author') do
      let(:existing_program) do
        nil
      end
      let(:existing_author) do
        create(
          :author,
          email: 'test_author@gmail.com'
        )
      end
      it 'associates the author with the program' do
        expect(Program.first.author.email).to eq 'test_author@gmail.com'
      end
    end
  end
end
