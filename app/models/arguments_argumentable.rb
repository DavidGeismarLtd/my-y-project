# == Schema Information
#
# Table name: arguments_argumentables
#
#  id                :bigint           not null, primary key
#  argumentable_type :string           not null
#  argument_id       :bigint           not null
#  argumentable_id   :bigint           not null
#
# Indexes
#
#  index_arguments_programs_on_argumentable  (argumentable_type,argumentable_id)
#
class ArgumentsArgumentable < ApplicationRecord
  belongs_to :argument
  belongs_to :argumentable, polymorphic: true
end
