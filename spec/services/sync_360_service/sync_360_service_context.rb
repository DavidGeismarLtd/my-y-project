RSpec.shared_context 'sync_360_shared', shared_context: :metadata do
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
