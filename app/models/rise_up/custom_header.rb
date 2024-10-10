# == Schema Information
#
# Table name: rise_up_custom_headers
#
#  id           :bigint           not null, primary key
#  embedded_url :string
#  kind         :string           default("standalone"), not null
#  lifecycle    :string           default("live")
#  lms_data     :jsonb            not null
#  lms_name     :string
#  slug         :string
#  tab_name     :string           not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  account_id   :bigint           not null
#  lms_id       :string           not null
#  parent_id    :bigint
#
# Indexes
#
#  index_rise_up_custom_headers_on_account_id             (account_id)
#  index_rise_up_custom_headers_on_lms_data               (lms_data) USING gin
#  index_rise_up_custom_headers_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_rise_up_custom_headers_on_parent_id              (parent_id)
#  index_rise_up_custom_headers_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (parent_id => rise_up_custom_headers.id) ON DELETE => nullify
#

# require lib custom_header_api
module RiseUp
  class CustomHeader < ApplicationRecord
    include Tenantable
    include Lms::BaseObjectSupport
    include Lms::SlugSupport
    include AssociatedGroupsSupport
    include Lms::RiseUp::CustomHeader
    # # Self-referential associations
    belongs_to :parent, class_name: 'RiseUp::CustomHeader', optional: true
    has_many :children, class_name: 'RiseUp::CustomHeader', foreign_key: :parent_id, dependent: :nullify
    # Validations
    # validates embedded_url with a valid url
    validates :embedded_url, presence: true,
                             format: { with: %r{\A(http|https)://[^\s$.?#].[^\s]*\z}i, message: 'must be a valid URL' }, unless: lambda {
                                                                                                                                   kind_parent?
                                                                                                                                 }
    validates :tab_name, presence: true
    validates :account_id, presence: true
    validates :kind, presence: true
    # Validate lms_id only on update
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }, on: :update
    enum kind: { child: 'child', parent: 'parent', standalone: 'standalone' }, _prefix: :kind
    # Callbacks to interact with the Custom Header API as part of the transaction
    after_save :sync_create_or_update_on_riseup # Handle both create and update
    before_destroy :delete_on_riseup # Handle delete

    present_select_options(:kind)

    def sync_create_or_update_on_riseup
      if lms_id.present?
        update_on_riseup  # Update if lms_id exists
      else
        create_on_riseup  # Otherwise, create
      end
    end

    def create_on_riseup
      return if lms_id.present? # Prevent duplicate creation

      response = rise_up_client.create_custom_header(
        custom_header_params
      )

      if response
        update_columns(
          lms_id: response.id,
          lms_name: response.link_name
        ) # Store the lms_id from the API response
      else
        Rails.logger.error 'Error creating custom header on RiseUp'
      end
    end

    def custom_header_params
      {
        link_name: tab_name || embedded_url,
        link_url: kind_parent? ? nil : embedded_url,
        user_group_ids: groups.pluck(:lms_id),
        parent_id: parent&.lms_id,
        jwt_secret_key: account.rise_up_sso_secret,
        external: false
      }
    end

    # Method to handle the update of a custom header on the RiseUp API
    def update_on_riseup
      return unless lms_id.present? # Only update if lms_id exists

      response = rise_up_client.update_custom_header(
        lms_id,
        custom_header_params
      )

      if response
        update_columns(
          lms_name: response.link_name
        )
        return
      end
      Rails.logger.error 'Error updating custom header on RiseUp'
    end

    # Method to handle the deletion of a custom header on the RiseUp API
    def delete_on_riseup
      response = rise_up_client.delete_custom_header(lms_id)

      return unless response.nil?

      Rails.logger.error 'Error deleting custom header on RiseUp'
      raise ActiveRecord::Rollback # Abort transaction if API call fails
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end

    private

    def rise_up_client
      @rise_up_client ||= ::LearningManagementSystems::RiseUp::ClientService.call(global_config: account.global_config)
    end
  end
end
