class CreateRiseUpPartnersTrainings < ActiveRecord::Migration[7.0]
  def change
    create_table :rise_up_partners_trainings do |t|
      t.belongs_to :account, null: false, index: true
      t.belongs_to :partner, null: false, index: true
      t.belongs_to :training, null: false, index: true
      t.timestamps
    end
  end
end
