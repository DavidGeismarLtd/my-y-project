# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Program, type: :model do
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
