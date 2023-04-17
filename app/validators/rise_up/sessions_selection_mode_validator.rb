module RiseUp
  class SessionsSelectionModeValidator < ActiveModel::Validator
    def validate(record)
      return unless record.learning_item.is_a?(RiseUp::Group) && record.sessions_selection_mode.present?

      record.errors.add(:sessions_selection_mode,
                        I18n.t('errors.invalid_sessions_selection_mode', lms_type: 'RiseUp::Group'))
    end
  end
end
