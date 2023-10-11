class AddForcedRevocationLinkToAccessHistories < ActiveRecord::Migration[7.0]
  def change
    # add_reference :access_histories, :forced_revocation_link, foreign_key: true
  end
end
