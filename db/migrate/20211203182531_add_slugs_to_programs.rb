class AddSlugsToPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :programs, :slug, :string
    add_index :programs, [:slug, :account_id], unique: true
    # Program.find_each do |program|
    #   program.save(validate: false)
    # end
  end
end
