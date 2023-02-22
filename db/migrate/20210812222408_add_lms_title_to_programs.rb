class AddLmsTitleToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :lms_title, :string

    # Program.find_each do |program|
    #   program.lms_title = program.lms_data['name']
    #   program.save(validate: false)
    # end
  end
end
