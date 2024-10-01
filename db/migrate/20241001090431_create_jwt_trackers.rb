class CreateJwtTrackers < ActiveRecord::Migration[7.0]
  def change
    create_table :jwt_trackers do |t|
      t.string :jti
      t.datetime :used_at

      t.timestamps
    end
  end
end
