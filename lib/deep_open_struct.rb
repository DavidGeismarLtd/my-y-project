require 'ostruct'

class DeepOpenStruct < OpenStruct
  def initialize(hash = nil)
    @table = {}
    @hash_table = {}

    if hash
      hash.each do |k, v|
        sym_key = k.to_sym
        @table[sym_key] = (v.is_a?(Hash) ? self.class.new(v) : v)
        define_singleton_method(sym_key) { @table[sym_key] }
        define_singleton_method("#{sym_key}=") { |value| @table[sym_key] = value }
      end
    end
  end

  def to_h
    @table.each_with_object({}) do |(k, v), h|
      h[k] = v.is_a?(DeepOpenStruct) ? v.to_h : v
    end
  end
end