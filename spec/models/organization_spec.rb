# == Schema Information
#
# Table name: organizations
#
#  id                                     :bigint           not null, primary key
#  allow_buy_budget                       :boolean          default(FALSE)
#  create_collaborator_on_lms_from_import :boolean          default(FALSE)
#  enable_collaborator_upload             :boolean          default(FALSE)
#  learners_count                         :string
#  management_mode                        :string           default("buy")
#  message                                :text
#  name                                   :string
#  phone                                  :string
#  tax_number                             :string
#  created_at                             :datetime         not null
#  updated_at                             :datetime         not null
#  account_id                             :bigint
#  organization_owner_id                  :bigint
#
# Indexes
#
#  index_organizations_on_account_id             (account_id)
#  index_organizations_on_organization_owner_id  (organization_owner_id)
#
require 'rails_helper'

RSpec.describe Organization, type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:organization) { create(:organization, account:) }
  let(:learning_item) do
    create(
      :three_sixty_learning_program,
      account:
    )
  end
end
