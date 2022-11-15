module Learnable
  extend ActiveSupport::Concern
  included do
    belongs_to :learning_item, polymorphic: true
    has_one :self_ref, class_name: to_s, foreign_key: :id
    has_one :program, through: :self_ref, source: :learning_item, source_type: 'Program'
    has_one :path, through: :self_ref, source: :learning_item, source_type: 'Path'
    has_one :session, through: :self_ref, source: :learning_item, source_type: 'Session'
    has_one :path_session, through: :self_ref, source: :learning_item, source_type: 'PathSession'
    has_one :group, through: :self_ref, source: :learning_item, source_type: 'Group'
  end
end
