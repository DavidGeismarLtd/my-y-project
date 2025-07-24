class AddLifecycleToCanvasInstructureModules < ActiveRecord::Migration[7.2]
  def change
    add_column :canvas_instructure_modules, :lifecycle, :string, null: false, default: 'live'
  end
end
