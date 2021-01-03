class CreateLegalNoticeAcceptances < ActiveRecord::Migration[6.0]
  def up
    create_table :legal_notice_acceptances do |t|
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end

    remove_column :users, :accepted_legal_notice_at, :datetime
  end

  def down
    drop_table :legal_notice_acceptances
    add_column :users, :accepted_legal_notice_at, :datetime
  end
end
