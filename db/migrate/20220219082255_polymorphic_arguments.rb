class PolymorphicArguments < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods

  def change
    add_reference :arguments_programs, :argumentable, polymorphic: true, index: true
  end
end
