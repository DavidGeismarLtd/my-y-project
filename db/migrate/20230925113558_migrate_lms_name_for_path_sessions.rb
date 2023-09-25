class MigrateLmsNameForPathSessions < ActiveRecord::Migration[7.0]
  def change
    ThreeSixtyLearning::PathSession.find_each do |path_session|
      if path_session.lms_name.blank?
        path_session.update(lms_name: path_session.sessionName)
      end
    end
  end
end
