program_dashboard_config = {
  collection: {
      basic: %w[
        title
        author
        goals
        program_recommandation
        publication_status
        session_subscription_mode
        upcoming_date
        position
      ],
      essential: %w[
        title
        author
        goals
        program_recommandation
        publication_status
        session_subscription_mode
        upcoming_date
        position
      ],
      premium: %w[
        title
        author
        goals
        program_recommandation
        publication_status
        session_subscription_mode
        upcoming_date
        position
      ],
      site: %w[
        featured
      ]
    },
  show_page: {
    basic: %w[
      title
      publication_status
      image_cover
      headline
      description
      goals
      argument_ids
      duration_in_hours
      author
      created_at
      updated_at
    ],
    essential: %w[
      title
      publication_status
      image_cover
      headline
      description
      goals
      argument_ids
      duration_in_hours
      author
      created_at
      updated_at
      session_subscription_mode
      upcoming_date
      program_recommandation
    ],
    premium: %w[
      title
      publication_status
      image_cover
      headline
      description
      goals
      argument_ids
      duration_in_hours
      author
      created_at
      updated_at
      session_subscription_mode
      upcoming_date
      program_recommandation
    ],
    site: %w[
      featured
    ],
  },
  form: {
    basic: %w[
      title
      publication_status
      image_cover
      headline
      description
      goals
      argument_ids
      duration_in_hours
      author
    ],
    essential: %w[
      title
      publication_status
      image_cover
      headline
      description
      goals
      argument_ids
      duration_in_hours
      author
      created_at
      updated_at
      session_subscription_mode
      upcoming_date
      program_recommandation
    ],
    premium: %w[
      title
      publication_status
      image_cover
      headline
      description
      goals
      argument_ids
      duration_in_hours
      author
      created_at
      updated_at
      session_subscription_mode
      upcoming_date
      program_recommandation
    ],
    site: %w[
      featured
    ]
  }
}
class DashboardsConfig
  include Singleton
  attr_accessor :entries

  def self.add(dashboard_name, config)
    instance.add dashboard_name, config
    self
  end

  def add(dashboard_name, config)
    entries[dashboard_name] = config
  end

  def find_by_name(dashboard_name)
    entries[dashboard_name]
  end

  def initialize
    self.entries = {}.with_indifferent_access
  end
end


# path = Rails.root.join('app', 'dashboards', 'fields', "program.yml")
# file = File.read(path)
# attributes = YAML.safe_load(file)

DashboardsConfig
  .add(:program, program_dashboard_config)
