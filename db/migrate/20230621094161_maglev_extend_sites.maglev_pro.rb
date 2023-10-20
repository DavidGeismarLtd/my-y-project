# This migration comes from maglev_pro (originally 20211223201810)
class MaglevExtendSites < ActiveRecord::Migration[6.1]
  def change
    change_table :maglev_sites do |t|
      t.references :siteable, polymorphic: true
      t.string :handle
      t.string :theme_id
      t.string :domain
    end
  end
end
