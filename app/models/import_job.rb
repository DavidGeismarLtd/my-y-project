# == Schema Information
#
# Table name: import_jobs
#
#  id              :bigint           not null, primary key
#  status          :string
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  organization_id :bigint           not null
#  user_id         :bigint           not null
#
# Indexes
#
#  index_import_jobs_on_organization_id  (organization_id)
#  index_import_jobs_on_user_id          (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (user_id => users.id)
#
class ImportJob < ApplicationRecord
  # associations
  belongs_to :user
  belongs_to :organization
  has_one_attached :csv_file, dependent: :detach

  # validations
  validate :correct_document_mime_type

  private

  def correct_document_mime_type
    errors.add(:document, 'Must be a CSV file') if csv_file.attached? && !csv_file.content_type.in?(%w[text/csv])
  end
end
