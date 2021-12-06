class DropFlipperGates < ActiveRecord::Migration[6.1]
  def change
    drop_table :flipper_gates
    drop_table :flipper_features
  end
end
