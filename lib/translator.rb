class Translator
  def initialize(key, &block)
    self.key = key
    self.block = block
  end

  def to_key
    key
  end

  def to_value
    block.call(key)
  end

  protected

  attr_accessor :key, :block
end
