module Learnable
  extend ActiveSupport::Concern
  included do
    belongs_to :learning_item, polymorphic: true
    has_one :self_ref, class_name: name.split('::').last, foreign_key: :id
    has_one :program, through: :self_ref, source: :learning_item, source_type: ThreeSixtyLearning::Program.name,
                      class_name: ThreeSixtyLearning::Program.name
    has_one :path, through: :self_ref, source: :learning_item, source_type: ThreeSixtyLearning::Path.name
    has_one :session, through: :self_ref, source: :learning_item, source_type: ThreeSixtyLearning::Session.name,
                      class_name: ThreeSixtyLearning::Session.name
    has_one :path_session, through: :self_ref, source: :learning_item,
                           source_type: ThreeSixtyLearning::PathSession.name, class_name: ThreeSixtyLearning::PathSession.name
    has_one :group, through: :self_ref, source: :learning_item, source_type: ThreeSixtyLearning::Group.name,
                    class_name: ThreeSixtyLearning::Group.name
  end
end
