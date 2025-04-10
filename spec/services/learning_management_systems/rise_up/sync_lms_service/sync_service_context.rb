RSpec.shared_context 'sync_rise_up_shared', shared_context: :metadata do
  include_context 'rise_up_account_context'
  after { ActsAsTenant.current_tenant = nil }

  let(:rise_up_skills) do
    [
      RiseUp::ApiResource::Skill.new(
        {
          id: 12,
          name: 'skill 2',
          description: 'skill 3 description',
          creationdate: '2019-06-21 17:09:18',
          modificationdate: '2019-06-22 17:09:18'
        }
      )
    ]
  end

  let(:rise_up_partners) do
    [
      RiseUp::ApiResource::Partner.new(
        id: 2_881_300,
        name: 'Rise Up Academy',
        nbusers: 0,
        nbmaxusers: nil,
        fullcontrol: true,
        creationdate: '2023-03-15 15:50:32',
        modificationdate: '2023-03-24 12:26:57',
        nbmaxsubscriptions: nil,
        nbsubscriptions: 0
      )
    ]
  end

  let(:rise_up_trainings) do
    [
      RiseUp::ApiResource::Training.new(
        id: 570_833,
        img: 'https://imgresize.riseup.ai/qukTRa2vQKei_MbDImlfYGMIssc=/0x0:0x0/fit-in/0x0/filters:fill(transparent)/trainings%2F9d51909f5317be49327772c9d46953cc.jpg',
        price: '0.00',
        state: 'validated',
        title: "Présentation de la plateforme d'un apprenant",
        video: nil,
        banner: 'https://imgresize.riseup.ai/KR1Gppr1u2lbgROXeOpqgFTEmfs=/0x0:0x0/fit-in/0x0/filters:fill(transparent)/trainings%2F586fecdf2c84e15ef9803a8a9a5eefaf.jpg',
        iduser: 2_881_300,
        scopes: [{ internal: true }],
        skills: [],
        creators: [2_881_300],
        language: 'fr-FR',
        idpartner: nil,
        objective: "<p>Découvrir la plateforme d'un apprenant&nbsp;</p>",
        reference: nil,
        categories: [39_810, 39_811, 39_812, 39_813],
        sequential: false,
        visibility: false,
        description: "<p>Bienvenue sur cette formation d’introduction à la plateforme Rise Up Academy &nbsp;!</p><p>Au cours des prochains mois nous allons publier sur Rise Up Academy un ensemble de formations e-learning destinées à la prise en main et la maîtrise de votre plateforme au sein de votre société. Elles seront intégrées au fil de l’eau à un parcours de formation plus large ‘Rise Up de A à Z’.<br>Ces formations seront destinées aux administrateurs de la plateforme et aux concepteurs pédagogiques de votre entreprise.<br>Elles vous permettront de découvrir ou redécouvrir les fonctionnalités qu’offre la plateforme Rise Up, pour les apprenants ainsi que les administrateurs, au travers de diverses ressources pédagogiques comme des vidéos, des guides utilisateurs, des fiches récapitulatives, des quiz...<br>Le tout, dans le but de vous permettre de paramétrer votre plateforme, de concevoir du contenu et de suivre la progression de vos apprenants au quotidien.<br><br>Cette 1ère formation a pour but t'introduire la Rise Up Academy ainsi que de présenter la plateforme d'un apprenant.<br>Elle est constituée de diverses activités vous permettant de découvrir ou redécouvrir l’expérience d’apprentissage d’un apprenant.</p><p>N'hésitez pas à vous référer à tout moment de votre formation au <a href=\"https://riseupacademy.fr/Catalog/resources/resource/24007\" rel=\"noopener noreferrer\" target=\"_blank\">glossaire Rise Up</a> présent dans les ressources de votre plateforme Rise Up Academy.</p><p><br>Bonne formation !</p>",
        eduduration: 90,
        creationdate: '2023-03-15 15:50:32',
        trainingtype: 'Blended learning',
        modificationdate: '2023-03-24 12:26:57'
      )
    ]
  end

  let(:rise_up_training_paths) do
    []
  end

  let(:rise_up_modules) do
    [
      RiseUp::ApiResource::Module.new(
        id: 668_944,
        type: 'online',
        title: 'Introduction à Rise Up Academy',
        duration: 3,
        position: 0,
        reference: nil,
        idtraining: 570_833,
        description: 'some crazy description',
        eduduration: 3,
        creationdate: '2023-03-15 15:50:32',
        modificationdate: '2023-03-24 12:33:08'
      )
    ]
  end

  let(:rise_up_training_categories) do
    [
      RiseUp::ApiResource::TrainingCategory.new(
        id: 39_810,
        name: 'Gestion de la plateforme',
        description: nil,
        creationdate: '2019-06-21 17:09:18',
        modificationdate: '2019-06-21 17:09:18'
      )
    ]
  end
  let(:rise_up_groups) do
    [
      RiseUp::ApiResource::Group.new(
        id: 22,
        name: 'Group',
        managercanmanagetrainings: 'none',
        idpartner: nil,
        reference: 'XHE1234',
        creationdate: '2014-11-14 14:35:54',
        modificationdate: '2014-11-14 14:35:54',
        trainings: [
          {
            id: 25,
            name: 'First training'
          },
          {
            id: 26,
            name: 'Second training'
          }
        ]
      )
    ]
  end
  let(:rise_up_sessions) do
    [
      RiseUp::ApiResource::Session.new(
        id: 358_109,
        room: '10',
        enddate: '2023-03-24 13:30:00',
        idtraining: 570_833,
        startdate: '2023-03-24 12:30:00',
        location: 'Paris'
      )
    ]
  end
  let(:rise_up_sessions_groups) do
    [
      RiseUp::ApiResource::SessionGroup.new(
        id: 26_677,
        seats: 12,
        state: 'validated',
        title: 'Session de formation Sur la présentation de la plateforme',
        sessions: [{ id: 358_109,
                     room: '10',
                     enddate: '2023-03-24 13:30:00',
                     idmodule: 678_731,
                     language: nil,
                     location: 'Paris',
                     reference: nil,
                     startdate: '2023-03-24 12:30:00',
                     idtraining: 570_833,
                     description: '<p>Voici une session sympa</p>',
                     eduduration: 240,
                     facilitators: [] }],
        idtraining: 570_833,
        creationdate: '2023-03-24 12:27:06',
        modificationdate: '2023-03-24 12:33:08'
      )
    ]
  end

  let(:rise_up_custom_headers) do
    [
      RiseUp::ApiResource::CustomHeader.new(
        id: 100,
        link_url: 'https://demo-lyes.365talents.com/v2/profile/230',
        link_name: 'My skills',
        parent_id: nil,
        jwt_secret_key: '12',
        user_group_ids: nil
      )
    ]
  end

  def setup_lms_calls_mocks
    allow_any_instance_of(RiseUp::Client).to receive(:authenticate).and_return(true)
    {
      retrieve_all_pages_training_categories: rise_up_training_categories,
      retrieve_all_pages_skills: rise_up_skills,
      retrieve_all_pages_trainings: rise_up_trainings,
      retrieve_all_pages_training_paths: rise_up_training_paths,
      retrieve_all_pages_groups: rise_up_groups,
      retrieve_all_pages_modules: rise_up_modules,
      retrieve_all_pages_session_groups: rise_up_sessions_groups,
      retrieve_all_pages_sessions: rise_up_sessions,
      retrieve_all_pages_partners: rise_up_partners,
      retrieve_all_pages_custom_headers: rise_up_custom_headers
    }.each do |fetch_lms_method, lms_resources|
      allow_any_instance_of(RiseUp::Client)
        .to receive(fetch_lms_method)
        .and_return(lms_resources)
    end
  end
end
