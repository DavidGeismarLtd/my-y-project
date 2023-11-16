module Billable
  extend ActiveSupport::Concern
  included do
    belongs_to :billable, polymorphic: true, optional: true
    has_one :self_ref, class_name: name, foreign_key: :id

    has_one :user, through: :self_ref, source: :billable, source_type: Organization,
                   class_name: User.name
    has_one :organization, through: :self_ref, source: :billable, source_type: Organization,
                           class_name: Organization.name
  end
end
