module Learnable
  extend ActiveSupport::Concern
  included do
    belongs_to :learning_item, polymorphic: true, optional: true
    has_one :self_ref, class_name: name.split('::').last, foreign_key: :id
    # prefix all those association with the LMS
    has_one :three_sixty_learning_program, through: :self_ref, source: :learning_item, source_type: ThreeSixtyLearning::Program.name,
                                           class_name: ThreeSixtyLearning::Program.name
    has_one :three_sixty_learning_path, through: :self_ref, source: :learning_item,
                                        source_type: ThreeSixtyLearning::Path.name
    has_one :three_sixty_learning_session, through: :self_ref, source: :learning_item, source_type: ThreeSixtyLearning::Session.name,
                                           class_name: ThreeSixtyLearning::Session.name
    has_one :three_sixty_learning_path_session, through: :self_ref, source: :learning_item,
                                                source_type: ThreeSixtyLearning::PathSession.name, class_name: ThreeSixtyLearning::PathSession.name
    has_one :three_sixty_learning_group, through: :self_ref, source: :learning_item, source_type: ThreeSixtyLearning::Group.name,
                                         class_name: ThreeSixtyLearning::Group.name
    has_one :moodle_course, through: :self_ref, source: :learning_item,
                            source_type: Moodle::Course.name, class_name: Moodle::Course.name
    has_one :rise_up_training, through: :self_ref, source: :learning_item,
                               source_type: RiseUp::Training.name, class_name: RiseUp::Training.name
    has_one :rise_up_session_group, through: :self_ref, source: :learning_item,
                                    source_type: RiseUp::SessionGroup.name, class_name: RiseUp::SessionGroup.name
    has_one :rise_up_group, through: :self_ref, source: :learning_item,
                            source_type: RiseUp::Group.name, class_name: RiseUp::Group.name
    has_one :rise_up_training_path, through: :self_ref, source: :learning_item, source_type: RiseUp::TrainingPath.name,
                                    class_name: RiseUp::TrainingPath.name

    has_one :moodle_group, through: :self_ref, source: :learning_item, source_type: Moodle::Group.name
    has_one :yunoo_path, through: :self_ref, source: :learning_item, source_type: Yunoo::Path.name
    has_one :yunoo_course, through: :self_ref, source: :learning_item, source_type: Yunoo::Course.name
    has_one :canvas_instructure_course, through: :self_ref, source: :learning_item,
                                        source_type: CanvasInstructure::Course.name
    has_one :canvas_instructure_section, through: :self_ref, source: :learning_item,
                                         source_type: CanvasInstructure::Section.name
    # INSERT_NEW_LMS_ASSOCIATION
  end
end
