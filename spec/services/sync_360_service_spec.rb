# frozen_string_literal: true

require 'rails_helper'
describe Sync360Service do
  before { ActsAsTenant.current_tenant = account }

  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_shop,
      subdomain: 'test-program'
    )
  end

  let(:lms_program_templates) do
    [
      Learning360::ProgramTemplate.new(
        _id: '5f58f89755fcd368997fbcf9',
        name: "Parodontologie\n",
        description: 'Un cours de parodonto',
        author: 'test_author@gmail.com',
        skills: %w[6047c9e69020ba729781ff77 6047c9e23b18f72fa3a71222
                   6047c9748dc7dd38d09799f7],
        elements: [
          { 'type' => 'email', 'subject' => 'Email introductif' },
          { 'type' => 'classroom',
            'title' => 'Une classe sur le trading' },
          { 'type' => 'assessment',
            'title' => 'Les actions binaires' },
          { '_id' => '604541c85bbec2473a962eeb', 'type' => 'course',
            'title' => "Convertir une variable d'un type à un autre" },
          { 'type' => 'classroom', 'title' => 'hello' },
          { '_id' => '604d26cadb61e238f542f2fa', 'type' => 'course',
            'title' => 'How to SSH using Linux or Mac' },
          { 'type' => 'certificationPDF', 'title' => 'hee' },
          { '_id' => '604541eb0ff9d8387b28828c', 'type' => 'course',
            'title' => 'Le système bancaire et les crypto monnaies' }
        ]
      )
    ]
  end

  let(:lms_groups) do
    [
      Learning360::Group.new(
        _id: '5f760c123b0aa8974e155335',
        name: 'Les auteurs  de yunoo',
        public: false,
        parent: '5e3fcc75ed7c2c8812bfaf97'
      )
    ]
  end

  let(:lms_skills) do
    [
      Learning360::Skill.new(
        _id: '6047c9748dc7dd38d09799f7',
        name: 'programmation',
        author: 'david@fullstack-masters.com',
        isMain: false
      )
    ]
  end

  let(:lms_courses) do
    [
      Learning360::Course.new(
        _id: '603d7574f9b3a76aaf11f174',
        name: 'Comment créer des formations de qualité sur le web',
        author: 'david@fullstack-masters.com',
        skills: [],
        status: 'draft',
        coAuthors: [],
        description: '',
        creationDate: '2021-03-01T23:15:00.000Z',
        modificationDate: '2021-03-01T23:15:45.117Z',
        translationsLangs: []
      )
    ]
  end

  let(:lms_sessions) do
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
  end

  context 'resources dont exist' do
    before do
      setup_lms_calls_mocks
      described_class.call(account.id)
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
      pending 'not sure this logic is still implemented'
      group_program = Group.first.program
      expect(group_program.lms_data['_id']).to eq '5f58f89755fcd368997fbcf9'
    end
  end

  context 'resources exist already' do
    let(:group) do
      create(
        :group,
        account: account,
        lms_id: '5f760c123b0aa8974e155335',
        lms_data: {
          _id: '5f760c123b0aa8974e155335',
          name: 'Les auteurs yunoo avant update'
        }
      )
    end

    let(:program) do
      create(
        :program,
        account: account,
        lms_id: '5f58f89755fcd368997fbcf9',
        lms_data: {
          _id: '5f58f89755fcd368997fbcf9',
          name: 'La Parodontologie avant update'
        }
      )
    end

    before do
      program.groups << group
      setup_lms_calls_mocks
      described_class.call(account.id)

      program.reload
      group.reload
    end

    it 'updates the program lms_data' do
      expect(program.lms_data['name']).to eq "Parodontologie\n"
    end

    it 'updates the program group association' do
      expect(program.groups.first.lms_data['_id']).to eq '5f760c123b0aa8974e155335'
    end

    it 'updates the group' do
      expect(group.lms_data['name']).to eq 'Les auteurs  de yunoo'
    end
  end

  context 'resources were deleted from LMS but still exist in database' do
    let!(:group) do
      create(
        :group,
        account: account,
        lms_id: '5f760c123b0aa8974e155335',
        lms_data: {
          _id: '5f760c123b0aa8974e155335',
          name: 'Les auteurs yunoo avant update'
        }
      )
    end

    let!(:program) do
      create(
        :program,
        account: account,
        lms_id: '5f760c123b0aa8974e155335',
        lms_data: {
          _id: '5f58f89755fcd368997fbcf9',
          name: 'La Parodontologie avant update'
        }
      )
    end

    let!(:skill) do
      create(
        :skill,
        account: account,
        lms_id: '5f760c123b0aa8974e155335',
        lms_data: {
          _id: '5f58f89755fcd368997fbcf9',
          name: 'some skill'
        }
      )
    end

    let!(:course) do
      create(
        :course,
        account: account,
        lms_id: '5f760c123b0aa8974e155335',
        lms_data: {
          _id: '5f58f89755fcd368997fbcf9',
          name: 'some skill'
        }
      )
    end

    let(:lms_program_templates) { [] }

    let(:lms_groups) { [] }

    let(:lms_skills) { [] }

    let(:lms_courses) { [] }

    let(:lms_sessions) { [] }
    before do
      setup_lms_calls_mocks
    end

    it 'removes the program archived on LMS in the current db' do
      expect { described_class.call(account.id) }.to change {
        Program.count
      }.from(1).to(0)
    end

    it 'removes the group archived on LMS in the current db' do
      expect { described_class.call(account.id) }.to change {
        Group.count
      }.from(1).to(0)
    end

    it 'removes the skill archived on LMS in the current db' do
      expect { described_class.call(account.id)  }.to change {
        Skill.count
      }.from(1).to(0)
    end

    it 'removes the course archived on LMS in the current db' do
      expect { described_class.call(account.id) }.to change {
        Course.count
      }.from(1).to(0)
    end
  end

  context 'with too many remote program templates' do
    let(:lms_program_templates) do
      build_list(
        :lms_program_template,
        350
      )
    end
    before do
      setup_lms_calls_mocks
    end
    it 'raises an error' do
      expect { described_class.call(account.id) }.to raise_error(Lms::Resources::ExceededProcessableRemoteProgramsLimit)
    end
  end

  context 'with too many remote skills' do
    let(:lms_skills) do
      build_list(
        :lms_skill,
        350
      )
    end
    before do
      setup_lms_calls_mocks
    end
    it 'raises an error' do
      expect { described_class.call(account.id) }.to raise_error(Lms::Resources::ExceededProcessableRemoteSkillsLimit)
    end
  end

  def setup_lms_calls_mocks
    {
      retrieve_programs: lms_program_templates,
      retrieve_groups: lms_groups,
      retrieve_sessions: lms_sessions,
      retrieve_skills: lms_skills,
      retrieve_group_program_sessions: lms_sessions,
      retrieve_courses: lms_courses
    }.each do |fetch_lms_method, lms_resources|
      allow_any_instance_of(Learning360::Client)
        .to receive(fetch_lms_method)
        .and_return(lms_resources)
    end
    allow(FastImage).to receive(:size).and_return([20, 30])
  end
end
