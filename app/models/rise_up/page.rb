# == Schema Information
#
# Table name: rise_up_pages
#
#  id         :bigint           not null, primary key
#  path       :string           not null
#  tab_name   :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  rise_up_id :string
#
# Indexes
#
#  index_rise_up_pages_on_account_id  (account_id)
#  index_rise_up_pages_on_rise_up_id  (rise_up_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#

# require lib custom_header_api
module RiseUp
  class Page < ApplicationRecord
    include Tenantable
    # Validations
    validates :path, presence: true
    validates :tab_name, presence: true
    validates :account_id, presence: true
    validates :rise_up_id, uniqueness: true, allow_nil: true # Ensures rise_up_id is unique

    # Callbacks for interacting with the Custom Header API on RiseUp
    after_commit :create_on_riseup, on: :create
    after_commit :update_on_riseup, on: :update
    after_commit :delete_on_riseup, on: :destroy

    def create_on_riseup
      return if rise_up_id.present? # Prevent duplicate creation

      response = rise_up_client.create_custom_header(
        link_name: tab_name || path,  # Use tab_name if available, otherwise use path
        link_url: path,
        user_group_ids: [],           # Adjust if needed
        jwt_secret_key: account.rise_up_sso_secret, # Replace with actual JWT key
        external: true # Adjust if needed
      )

      if response
        update_column(:rise_up_id, response.id) # Store the rise_up_id from the API response
      else
        Rails.logger.error 'Error creating custom header on RiseUp'
      end
    end

    # Method to handle the update of a custom header on the RiseUp API
    def update_on_riseup
      return unless rise_up_id.present? # Only update if rise_up_id exists

      response = rise_up_client.update_custom_header(
        rise_up_id,
        {
          link_name: tab_name || path,
          link_url: path,
          user_group_ids: [],
          jwt_secret_key: account.rise_up_sso_secret,
          external: true
        }
      )

      return if response

      Rails.logger.error 'Error updating custom header on RiseUp'
    end

    # Method to handle the deletion of a custom header on the RiseUp API
    def delete_on_riseup
      return unless rise_up_id.present?  # Only delete if rise_up_id exists

      response = rise_up_client.delete_custom_header(rise_up_id)

      return if response

      Rails.logger.error 'Error deleting custom header on RiseUp'
    end

    private

    def rise_up_client
      @rise_up_client ||= ::LearningManagementSystems::RiseUp::ClientService.call(global_config: account.global_config)
    end
  end
end
