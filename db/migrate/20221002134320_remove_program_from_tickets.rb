class RemoveProgramFromTickets < ActiveRecord::Migration[6.1]
  def change
    remove_reference :tickets, :program, index: true, foreign_key: true
    add_reference :tickets, :product, index: true, foreign_key: true
  end
end
