class AddAuthorToPath < ActiveRecord::Migration[6.1]
  def change
    add_reference :paths, :author, index: true
  end
end
