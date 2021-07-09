# frozen_string_literal: true

require 'rails_helper'
describe Sync360Service do
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_shop,
      subdomain: 'test-program'
    )
  end
  def setup_lms_calls_mocks
    allow(ActsAsTenant).to receive(:current_tenant).and_return
    allow_any_instance_of(Learning360::Client).to receive(:program_templates)
      .and_return(
        [
          Learning360::ProgramTemplate.new(
            _id: '5f58f89755fcd368997fbcf9',
            name: "Parodontologie\n",
            description: 'Un cours de parodonto',
            author: 'test_author@gmail.com'
          )
        ]
      )
    allow_any_instance_of(Learning360::Client).to receive(:groups)
      .and_return(
        [
          Learning360::Group.new(
            _id: '5f760c123b0aa8974e155335',
            name: 'Les auteurs  de yunoo',
            public: false,
            parent: '5e3fcc75ed7c2c8812bfaf97'
          )
        ]
      )

    allow_any_instance_of(Learning360::Client).to receive(:retrieve_sessions)
      .and_return(
        [
          Learning360::ProgramSession.new(
            _id: '5ff5787ad215535086122c48',
            author: 'cath.djian1@gmail.com',
            endDate: '2021-01-31T08:44:00.000Z',
            hasUserLimit: false,
            name: 'parcours test',
            programTemplate: '5f58f89755fcd368997fbcf9',
            skills: [],
            startDate: '2021-01-06T08:44:00.000Z',
            tutors: ['cath.djian1@gmail.com'],
            description: '',
            programDuration: nil,
            sessionCustom: '',
            templateCustom: '',
            validateRegistrations: false
          )
        ]
      )
    allow_any_instance_of(Learning360::Client).to receive(:retrieve_group_program_sessions)
      .and_return(
        [
          Learning360::ProgramSession.new(
            _id: '5ff5787ad215535086122c48',
            author: 'cath.djian1@gmail.com',
            endDate: '2021-01-31T08:44:00.000Z',
            hasUserLimit: false,
            name: 'parcours test',
            programTemplate: '5f58f89755fcd368997fbcf9',
            skills: [],
            startDate: '2021-01-06T08:44:00.000Z',
            tutors: ['cath.djian1@gmail.com'],
            description: '',
            programDuration: nil,
            sessionCustom: '',
            templateCustom: '',
            validateRegistrations: false
          )
        ]
      )
  end
  context 'resources dont exist' do
    before do
      setup_lms_calls_mocks(account)
      described_class.call
    end
    it 'creates the programs' do
      expect(Program.first.lms_data['_id']).to eq '5f58f89755fcd368997fbcf9'
    end

    it 'creates an author' do
      expect(Author.first.email).to eq 'test_author@gmail.com'
    end

    it 'creates the groups' do
      expect(Group.first.lms_data['_id']).to eq '5f760c123b0aa8974e155335'
    end

    it 'associates the group with the right Program' do
      group_program = Group.first.program
      expect(group_program.lms_data['_id']).to eq '5f58f89755fcd368997fbcf9'
    end
  end

  context 'resources exist already' do
    before do
      create(
        :group,
        lms_data: {
          _id: '5f760c123b0aa8974e155335',
          name: 'Les auteurs yunoo avant update'
        }
      )
      create(
        :program,
        :with_group,
        lms_data: {
          _id: '5f58f89755fcd368997fbcf9',
          name: 'La Parodontologie avant update'
        }
      )
      setup_lms_calls_mocks
      described_class.call
    end
    it 'updates the program lms_data' do
      expect(Program.first.lms_data['name']).to eq "Parodontologie\n"
    end

    it 'updates the program group association' do
      expect(Program.first.group.lms_data['_id']).to eq '5f760c123b0aa8974e155335'
    end

    it 'updates the group' do
      expect(Group.first.lms_data['name']).to eq 'Les auteurs  de yunoo'
    end
  end
end
