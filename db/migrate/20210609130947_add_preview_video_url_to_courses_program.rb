class AddPreviewVideoUrlToCoursesProgram < ActiveRecord::Migration[6.0]
  def change
    add_column :courses_programs, :preview_video_url, :string
  end
end
