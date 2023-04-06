class MovePrices < ActiveRecord::Migration[6.0]
  def up
    # Program.unscoped.all.each { |p| p.products.create(price_in_cents: p.attributes['price_in_cents']) }
  end

  def down
    # Program.unscoped.all.each { |p| p.update!(price_in_cents: p.products.last.price_in_cents) }
  end
end
