class AddAcceptedLegalNoticeAtOnUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :accepted_legal_notice_at, :datetime
  end
end
