class AddStatusToPrograms < ActiveRecord::Migration[6.0]
  def up
    add_column :programs, :publication_status, :string, default: 'draft'

    # Program.find_each do |program|
    #   status = program.published ? :published : :draft
    #   program.publication_status = status
    #   program.save!
    # end
  end

  def down
    remove_column :programs, :publication_status
  end
end
