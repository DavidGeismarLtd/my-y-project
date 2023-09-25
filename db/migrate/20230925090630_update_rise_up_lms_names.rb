class UpdateRiseUpLmsNames < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_sessions, :lms_name, :string
    RiseUp::Training.find_each do |training|
      if training.lms_name.blank?
        training.update!(lms_name: training.lms_data["title"])
      end
    end
    RiseUp::SessionGroup.find_each do |session_group|
      if session_group.lms_name.blank?
        session_group.update!(lms_name: session_group.lms_data["title"])
      end
    end
    RiseUp::Session.find_each do |session|
      if session.lms_name.blank?
        session.update!(lms_name: session.build_lms_name)
      end
    end
    RiseUp::TrainingPath.find_each do |training_path|
      if training_path.lms_name.blank?
        training_path.update!(lms_name: training_path.lms_data['title'])
      end
    end

    RiseUp::Group.find_each do |group|
      if group.lms_name.blank?
        group.update!(lms_name: group.lms_data['name'])
      end
    end

    RiseUp::Module.find_each do |module_|
      if module_.lms_name.blank?
        module_.update!(lms_name: module_.lms_data["title"])
      end
    end
  end
end
