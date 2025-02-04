# == Schema Information
#
# Table name: rise_up_custom_headers
#
#  id                  :bigint           not null, primary key
#  embedded_url        :string
#  full_width          :boolean          default(FALSE)
#  hide_breadcrumb     :boolean          default(FALSE)
#  jwt_secret_key_kind :string           default("rise_up")
#  kind                :string           default("standalone"), not null
#  lifecycle           :string           default("live")
#  lms_data            :jsonb            not null
#  lms_name            :string
#  open_in_new_window  :boolean          default(FALSE)
#  slug                :string
#  tab_name            :string           not null
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#  lms_id              :string           not null
#  parent_id           :bigint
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
    enum kind: { child: 'child', parent: 'parent', standalone: 'standalone' }, _prefix: :kind
    enum jwt_secret_key_kind: { rise_up: 'rise_up', yunoo: 'yunoo' }, _prefix: :jwt_secret_key
    # Callbacks to interact with the Custom Header API as part of the transaction
    before_create :create_on_riseup # Move the creation API call to before_create
    before_update :update_on_riseup  # Update API call before updating the record
    before_destroy :delete_on_riseup # Handle delete

    present_select_options(:kind)

    def create_on_riseup
      return if lms_id.present? # Prevent duplicate creation

      response = rise_up_client.create_custom_header(
        custom_header_params
      )

      if response.id
        # Directly set lms_id and lms_name without validation
        self.lms_id = response.id
        self.lms_name = response.link_name
      else
        Rails.logger.error 'Error creating custom header on RiseUp'
        throw(:abort) # Abort the creation if API fails
      end
    end

    # Updates the custom header on RiseUp before saving the updated record in DB
    def update_on_riseup
      return unless lms_id.present? # Ensure lms_id exists before updating

      response = rise_up_client.update_custom_header(
        lms_id,
        custom_header_params
      )

      if response.link_name
        # Update local attributes from the API response if needed
        update_columns(lms_name: response.link_name)
      else
        Rails.logger.error 'Error updating custom header on RiseUp'
        throw(:abort) # Abort the update if API call fails
      end
    end

    def custom_header_params
      {
        link_name: tab_name || embedded_url,
        link_url: kind_parent? ? nil : embedded_url,
        user_group_ids: groups.map(&:lms_id),
        parent_id: parent&.lms_id,
        jwt_secret_key:,
        full_width:,
        hide_breadcrumb:,
        open_in_new_window:,
        external: false
      }
    end

    def jwt_secret_key
      if jwt_secret_key_kind == 'rise_up'
        account.rise_up_sso_secret
      else
        ENV.fetch('YUNOO_SSO_SECRET')
      end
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
