# == Schema Information
#
# Table name: registration_requests
#
#  id                       :bigint           not null, primary key
#  billable_kind            :string           default("individual")
#  billable_type            :string
#  data                     :jsonb            not null
#  rejection_reason         :text
#  status                   :string           default("pending"), not null
#  stripe_payment_link_data :jsonb
#  created_at               :datetime         not null
#  updated_at               :datetime         not null
#  account_id               :bigint           not null
#  billable_id              :integer
#  organization_id          :bigint
#  user_id                  :bigint           not null
#
# Indexes
#
#  index_registration_requests_on_account_id                     (account_id)
#  index_registration_requests_on_billable_id_and_billable_type  (billable_id,billable_type)
#  index_registration_requests_on_organization_id                (organization_id)
#  index_registration_requests_on_user_id                        (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :registration_request do
    billable_kind { 'individual' }
    status { 'pending' }
    data { {} }
    stripe_payment_link_data { nil }
    rejection_reason { nil }

    # It’s assumed that you have a factory for User and Account. You can customize the associations as needed.
    association :user
    association :account

    # For the polymorphic association, this example uses the User factory as the default billable.
    # Change the factory if your billable can also be a Company or another model.
    association :billable, factory: :user

    # Optionally, if you need to attach documents using ActiveStorage, you might add a trait:
    trait :with_document do
      after(:build) do |registration_request|
        registration_request.documents.attach(
          io: File.open(Rails.root.join('spec', 'fixtures', 'files', 'example.pdf')),
          filename: 'example.pdf',
          content_type: 'application/pdf'
        )
      end
    end
  end
end