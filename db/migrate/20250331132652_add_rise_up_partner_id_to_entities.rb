class AddRiseUpPartnerIdToEntities < ActiveRecord::Migration[7.0]
  def change
    add_reference :entities, :rise_up_partner, foreign_key: true, type: :bigint
  end
end
