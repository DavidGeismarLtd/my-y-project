class CreateRiseUpTrainingsTrainingPaths < ActiveRecord::Migration[7.0]
  def change
    #  id                :bigint           not null, primary key
    #  position          :integer
    #  preview_video_url :string
    #  visible           :boolean          default(TRUE), not null
    #  created_at        :datetime         not null
    #  updated_at        :datetime         not null
    #  account_id        :bigint           not null
    #  course_id         :bigint           not null
    #  program_id        :bigint           not null
    #
    create_table :rise_up_trainings_training_paths do |t|
      t.belongs_to :account, null: false, index: true
      t.boolean :visible, default: true, null: false
      t.belongs_to :training, null: false, index: true
      t.belongs_to :training_path, null: false, index: true
      t.integer :position
      t.timestamps
    end
  end
end
