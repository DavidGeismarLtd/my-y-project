# == Schema Information
#
# Table name: authors_authorables
#
#  id              :bigint           not null, primary key
#  authorable_type :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  author_id       :bigint           not null
#  authorable_id   :bigint           not null
#
# Indexes
#
#  index_author_authorables_on_author      (author_id)
#  index_author_authorables_on_authorable  (authorable_type,authorable_id)
#
# Foreign Keys
#
#  fk_rails_...  (author_id => authors.id)
#
class AuthorsAuthorable < ApplicationRecord
  belongs_to :authorable, polymorphic: true
  belongs_to :author
end
