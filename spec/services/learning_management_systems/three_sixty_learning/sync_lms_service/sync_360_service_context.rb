RSpec.shared_context 'sync_360_shared', shared_context: :metadata do
  before { ActsAsTenant.current_tenant = account }
  after { ActsAsTenant.current_tenant = nil }

  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur, :with_default_language_fr, :with_en_language,
      :with_shop,
      lms_type: 'three_sixty_learning',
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
                   6047c9748dc7dd38d09799f7 6047c9748dc7dd38d09799f7],
        elements: [
          { 'type' => 'email', 'subject' => 'Email introductif' },
          { 'type' => 'classroom',
            'title' => 'Une classe sur le trading' },
          { 'type' => 'assessment',
            'title' => 'Les actions binaires' },
          { '_id' => '603d7574f9b3a76aaf11f174', 'type' => 'course',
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
        courseDuration: 40,
        description: 'Some description',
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

  let(:lms_custom_fields) do
    [
      Learning360::UserCustomField.new(
        _id: '626a531ad998550c164a2d06',
        name: 'Tribu',
        authorizedValues: ['theTribe Nantes', 'theTribe Paris', 'theTribe Mobile', 'theTribe LIlle',
                           'theTribe Support'],
        targetCollection: 'users'
      )
    ]
  end

  let(:lms_paths) do
    [
      Learning360::Path.new(
        _id: '62a9708e88e49fd38d8d099b',
        name: 'Open RAN Associate',
        groupId: '61c430d1fdfc987b522578b9',
        authorId: '625e787cffdd8a6837b58449',
        skillIds: [],
        modifiedAt: '2022-10-20T06:53:05.900Z',
        sessionIds: ['63860a4223f83890304ba723'],
        sourceLang: 'en',
        defaultLang: 'en',
        translationsLangs: [],
        steps: [
          { '_id' => '64896a85d100855c19857d11', 'type' => 'classroom',
            'title' => 'Onboarding : Développement xDI - Socle ' },
          { '_id' => '61f2cc83e414bb6d611a00c1', 'type' => 'course',
            'title' => 'XDI_DEV_FR_010_Welcome to Semarchy xDI Dev Training' },
          { '_id' => '620e2acf81ed763019f44225', 'type' => 'course',
            'title' => 'XDI_DEV_FR_020_Introduction to Semarchy xDI' },
          { '_id' => '62de91ea4c9da498ca5842c5', 'type' => 'course',
            'title' => 'XDI_DEV_FR_030_Semarchy xDI Architecture' }
        ]
      )
    ]
  end

  let(:lms_path_sessions) do
    [
      Learning360::PathSession.new(
        lang: 'fr',
        steps: [{ '_id' => '638609bfb0bb1485fb1e8aea', 'type' => 'classroom' }],
        linear: true,
        pathId: '62a9708e88e49fd38d8d099b',
        skills: [],
        endDate: '2023-01-17T22:00:00.000Z',
        pathName: 'Face-to-Face Training - Developers',
        sessionId: '63860a4223f83890304ba723',
        startDate: '2023-01-16T23:00:00.000Z',
        sourceLang: 'fr',
        authorsMail: ['kim.nguyen#yunoo@360learning.com'],
        description: "<h1>Bienvenue dans ce parcours complet !</h1>\n<p>&nbsp;🎯 Vous allez retrouver plusieurs cr&eacute;neaux dans ce parcours :</p>\n<p>👥 un temps d'&eacute;change en synchrone (en pr&eacute;sentielle ou &agrave; distance)<br /><br />Excellent parcours de formation ! 💻<br />&nbsp;<br />Votre &eacute;quipe p&eacute;dagogique.</p>",
        sessionName: 'Session 2',
        enrolledGroups: [],
        pathModifiedAt: '2022-11-29T13:31:47.580Z',
        pathOwnerGroup: '607ecb15ebd1d0760267ae3c',
        instructorsMails: ['kim.nguyen#yunoo@360learning.com'],
        sessionCreatedAt: '2022-11-29T13:33:54.000Z',
        sessionModifiedAt: '2022-11-29T13:34:21.649Z',
        sessionOwnerGroup: '607ecb15ebd1d0760267ae3c',
        translationsLangs: []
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
      retrieve_courses: lms_courses,
      retrieve_custom_fields: lms_custom_fields,
      retrieve_paths: lms_paths,
      retrieve_path_sessions: lms_path_sessions
    }.each do |fetch_lms_method, lms_resources|
      allow_any_instance_of(Learning360::Client)
        .to receive(fetch_lms_method)
        .and_return(lms_resources)
    end
    allow(::ThreeSixtyLearning::UpsertResourceJob).to receive(:perform_later).and_return(true)
    allow(FastImage).to receive(:size).and_return([20, 30])
  end
end
