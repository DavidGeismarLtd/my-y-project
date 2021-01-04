class AddLegalNoticeAcceptanceToCurrentUsers < ActiveRecord::Migration[6.0]
  def change
    User.all.each do |u|
      next if u.legal_notice_acceptances.any?

      u.legal_notice_acceptances.create!
    end
  end
end
