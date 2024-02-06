class CreateAuthorAuthorables < ActiveRecord::Migration[7.0]
  def change
    create_table :authors_authorables do |t|
      t.references :author, null: false, foreign_key: true, index: { name: 'index_author_authorables_on_author' }
      t.references :authorable, polymorphic: true, null: false, index: { name: 'index_author_authorables_on_authorable' }

      t.timestamps
    end
  end
end
