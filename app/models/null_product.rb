class NullProduct
  attr_reader :price_in_euros, :price_in_cents

  def initialize
    self.price_in_euros = 0
    self.price_in_cents = 0
  end

  private

  attr_writer :price_in_euros, :price_in_cents
end
