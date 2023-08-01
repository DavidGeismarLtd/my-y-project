class AddForcedRevokationLinkToAccessHistories < ActiveRecord::Migration[7.0]
  def change
    add_reference :access_histories, :forced_revokation_link, foreign_key: true
  end
end
