module LearnablesSupport
  extend ActiveSupport::Concern
  included do
    join_association = self.learnable_joined_association

        # prefix all those association with the LMS
    has_many :three_sixty_learning_programs, through: join_association, source: :learning_item, source_type: ThreeSixtyLearning::Program.name,
    class_name: ThreeSixtyLearning::Program.name
    has_many :three_sixty_learning_paths, through: join_association, source: :learning_item,
        source_type: ThreeSixtyLearning::Path.name
    has_many :three_sixty_learning_sessions, through: join_association, source: :learning_item, source_type: ThreeSixtyLearning::Session.name,
            class_name: ThreeSixtyLearning::Session.name
    has_many :three_sixty_learning_path_sessions, through: join_association, source: :learning_item,
                source_type: ThreeSixtyLearning::PathSession.name, class_name: ThreeSixtyLearning::PathSession.name
    has_many :three_sixty_learning_groups, through: join_association, source: :learning_item, source_type: ThreeSixtyLearning::Group.name,
          class_name: ThreeSixtyLearning::Group.name
    has_many :moodle_courses, through: join_association, source: :learning_item,
    source_type: Moodle::Course.name, class_name: Moodle::Course.name
    has_many :rise_up_trainings, through: join_association, source: :learning_item,
    source_type: RiseUp::Training.name, class_name: RiseUp::Training.name
    has_many :rise_up_session_groups, through: join_association, source: :learning_item,
    source_type: RiseUp::SessionGroup.name, class_name: RiseUp::SessionGroup.name
    has_many :rise_up_groups, through: join_association, source: :learning_item,
    source_type: RiseUp::Group.name, class_name: RiseUp::Group.name

    has_many :moodle_groups, through: join_association, source: :learning_item, source_type: Moodle::Group.name
    # INSERT_NEW_LMS_ASSOCIATION
  end
end