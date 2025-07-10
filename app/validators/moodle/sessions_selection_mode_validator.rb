module Moodle
  class SessionsSelectionModeValidator < ActiveModel::Validator
    def validate(record)
      return unless record.sessions_selection_mode.present?

      record.errors.add(:sessions_selection_mode,
                        I18n.t('errors.messages.invalid_sessions_selection_mode', lms_type: 'Moodle'))
    end
  end
end
