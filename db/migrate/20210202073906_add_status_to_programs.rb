class AddStatusToPrograms < ActiveRecord::Migration[6.0]
  def up
    execute <<-SQL
      CREATE TYPE publication_status AS ENUM ('published', 'upcoming', 'draft');
    SQL
    add_column :programs, :publication_status, :publication_status, default: 'draft'
    add_index :programs, :publication_status

    Program.find_each do |program|
      status = program.published ? :published : :draft
      program.publication_status = status
      program.save!
    end
  end

  def down
    remove_column :programs, :publication_status
    execute <<-SQL
      DROP TYPE publication_status;
    SQL
  end
end
