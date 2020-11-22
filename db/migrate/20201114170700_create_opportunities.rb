class CreateOpportunities < ActiveRecord::Migration[6.0]
  def change
    create_table :opportunities do |t|
      t.string :sellsy_opportunity_id
      t.string :linkedtype
      t.string :linkedid
      t.string :ident
      t.string :sourceid
      t.string :due_date
      t.string :name
      t.string :potential
      t.string :funnelid
      t.string :stepid
      t.string :proba
      t.string :brief
      t.string :sticky_notestaffs
      t.string :contacts
      t.string :prospectable_type
      t.integer :prospectable_id

      t.timestamps
    end
  end
end
