# app/validators/three_sixty_learning_sessions_selection_mode_validator.rb
module ThreeSixtyLearning
  class SessionsSelectionModeValidator < ActiveModel::Validator
    def validate(record)
      if record.learning_item.is_a?(ThreeSixtyLearning::Group) && record.sessions_selection_mode.present?
        record.errors.add(:sessions_selection_mode,
                          I18n.t('errors.invalid_sessions_selection_mode', lms_type: 'ThreeSixtyLearning::Group'))
      elsif (record.learning_item.is_a?(ThreeSixtyLearning::Path) || record.learning_item.is_a?(ThreeSixtyLearning::Program)) && record.sessions_selection_mode.nil?
        record.errors.add(:sessions_selection_mode,
                          I18n.t('errors.missing_sessions_selection_mode',
                                 lms_type: 'ThreeSixtyLearning::Path or ThreeSixtyLearning::Program'))
      end
    end
  end
end
