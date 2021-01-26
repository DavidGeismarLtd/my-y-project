class RenameSellsyIdOnInvoices < ActiveRecord::Migration[6.0]
  def change
    rename_column :invoices, :sellsy_id, :sellsy_doc_id
  end
end
