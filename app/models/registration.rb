# == Schema Information
#
# Table name: registrations
#
#  id                             :bigint           not null, primary key
#  access_status                  :string
#  closed_at                      :datetime
#  last_granted_at                :datetime
#  last_revoked_at                :datetime
#  learning_item_type             :string
#  lifecycle                      :string           default("live"), not null
#  lms_data                       :jsonb            not null
#  source                         :string           default("rum"), not null
#  stripe_subscription_status     :string
#  created_at                     :datetime
#  updated_at                     :datetime
#  account_id                     :bigint           not null
#  invoice_id                     :bigint
#  learning_item_id               :bigint
#  lms_id                         :string
#  organization_credit_id         :bigint
#  organization_id                :bigint
#  payment_transaction_id         :bigint
#  product_id                     :bigint
#  registration_request_id        :bigint
#  stripe_revocation_event_id     :bigint
#  stripe_subscription_id         :string
#  subscription_id                :bigint
#  training_budget_transaction_id :bigint
#  user_id                        :bigint           not null
#
# Indexes
#
#  index_registrations_on_account_id                      (account_id)
#  index_registrations_on_account_id_and_lms_id           (account_id,lms_id) UNIQUE WHERE (lms_id IS NOT NULL)
#  index_registrations_on_invoice_id                      (invoice_id)
#  index_registrations_on_learning_item                   (learning_item_type,learning_item_id)
#  index_registrations_on_organization_credit_id          (organization_credit_id)
#  index_registrations_on_organization_id                 (organization_id)
#  index_registrations_on_payment_transaction_id          (payment_transaction_id)
#  index_registrations_on_product_id                      (product_id)
#  index_registrations_on_registration_request_id         (registration_request_id)
#  index_registrations_on_stripe_revocation_event_id      (stripe_revocation_event_id)
#  index_registrations_on_subscription_id                 (subscription_id)
#  index_registrations_on_training_budget_transaction_id  (training_budget_transaction_id)
#  index_registrations_on_user_and_learning_item          (user_id,learning_item_type,learning_item_id)
#  index_registrations_on_user_id                         (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (invoice_id => invoices.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (registration_request_id => registration_requests.id)
#  fk_rails_...  (stripe_revocation_event_id => stripe_events.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#  fk_rails_...  (user_id => users.id)
#
class Registration < ApplicationRecord
  include Learnable
  include Tenantable
  include LifecycleSupport

  # associations
  belongs_to :user
  belongs_to :product, optional: true
  belongs_to :organization, optional: true
  belongs_to :payment_transaction, optional: true
  belongs_to :organization_credit, optional: true
  belongs_to :registration_request, optional: true
  belongs_to :training_budget_transaction, optional: true
  has_many :stripe_events
  has_many :access_histories, dependent: :destroy
  belongs_to :subscription, optional: true
  belongs_to :invoice, optional: true

  # enums
  enum access_status: { granted: 'granted', revoked: 'revoked', canceled: 'canceled', refused: 'refused', archived: 'archived', validated: 'validated '}, _prefix: :access_status
  # validations
  validates :user_id, uniqueness: {
    scope: %i[learning_item_id learning_item_type access_status],
    conditions: -> { access_status_granted }
  }
  validates :lms_id, uniqueness: { scope: :account_id }, allow_blank: true
  # validate :only_one_granted_user_learning_item
  # scopes
  scope :with_subcriptions, -> { where.not(subscription_id: nil) }

  # def only_one_granted_user_learning_item
  #   candidate_id = self.class.find_by(user_id:, learning_item_id:, learning_item_type:, access_status: 'granted')&.id

  #   return if candidate_id.nil?

  #   return unless access_status == 'granted' && candidate_id != id

  #   errors.add(:status, 'Only one user learning item can have a status of granted at a time.')
  # end
  #
  def state
    case learning_item_type
    when 'RiseUp::Session', 'RiseUp::TrainingPath', 'RiseUp::Training'
      learning_item.lms_data['state'] || 'unknown'
    else
      'unknown'
    end
  end

  def get_user_stats
    LmsType.namespace_for(account.lms_type)::FetchRegistrationStatsService.call(registration: self)
  end

  def revoke_access!(rationale:, stripe_event: nil, forced_revocation_link: nil)
    ActiveRecord::Base.transaction do
      access_histories.create!(
        account:,
        status: 'revoked',
        stripe_event:,
        rationale:,
        forced_revocation_link:
      )
      update!(
        access_status: 'revoked',
        last_revoked_at: Time.now
      )
      remove_from_learning_item
    end
  end

  def swap!
    raise 'Exceptions::NotSwappableError' unless swappable?

    if access_status_granted?
      swap_from_granted_to_revoke!
    else
      swap_from_revoked_to_granted!
    end
  end

  def swap_from_revoked_to_granted!
    ActiveRecord::Base.transaction do
      # TODO: add rationale to access history
      # swap
      access_histories.create!(
        account:,
        status: 'granted',
        rationale: 'credit_swap'
      )
      # registration granted_at should be last_revoked_at
      update!(
        access_status: 'granted',
        last_granted_at: Time.now
      )
      organization_credit.update!(
        status: 'used',
        used_at: Time.now
      )
      add_user_to_learning_item_on_lms
    end
  end

  def swap_from_granted_to_revoke!
    ActiveRecord::Base.transaction do
      # TODO: add rationale to access history
      # swap
      access_histories.create!(
        account:,
        status: 'revoked',
        rationale: 'credit_swap'
      )

      update!(
        access_status: 'revoked',
        last_revoked_at: Time.now
      )
      organization_credit.update!(
        status: 'valid'
      )
      remove_from_learning_item
    end
  end

  def swappable?
    organization_credit&.swappable?
  end

  def grant_access!(rationale: 'item_purchased', stripe_event: nil)
    Rails.logger.info "Access History rationale: #{rationale}"
    ActiveRecord::Base.transaction do
      access_histories.create!(
        account:,
        status: 'granted',
        stripe_event:,
        rationale:
      )
      update!(
        last_granted_at: Time.now,
        access_status: 'granted'
      )
      add_user_to_learning_item_on_lms
    end
  end


  # this is triggered by the webhook
  def archive!
    return if access_status_archived?

    ActiveRecord::Base.transaction do
      access_histories.create!(
        account:,
        status: 'archived',
        rationale: 'archived_on_rise_up'
      )
      update!(
        access_status: 'archived',
        closed_at: Time.now
      )
    end
  end

  # this is triggered by the webhook
  def cancel!
    return if access_status_canceled?

    ActiveRecord::Base.transaction do
      access_histories.create!(
        account:,
        status: 'canceled',
        rationale: 'canceled_on_rise_up'
      )
      update!(
        access_status: 'canceled',
        closed_at: Time.now
      )
    end
  end

  # this is triggered by the webhook
  def delete!
    return if access_histories.last.rationale == 'deleted_on_rise_up'

    ActiveRecord::Base.transaction do
      access_histories.create!(
        account:,
        status: 'archived',
        rationale: 'deleted_on_rise_up'
      )
      update!(
        access_status: 'archived',
        closed_at: Time.now
      )
    end
  end

  # this is triggered by the webhook
  def refused!
    return if access_status_refused?

    ActiveRecord::Base.transaction do
      access_histories.create!(
        account:,
        status: 'refused',
        rationale: 'refused_on_rise_up'
      )
      update!(
        access_status: 'refused',
        closed_at: Time.now
      )
    end
  end

  def validated!
    return if access_status_validated?
    ActiveRecord::Base.transaction do
      access_histories.create!(
        account:,
        status: 'validated',
        rationale: 'validated_on_rise_up'
      )
      update!(
        access_status: 'validated',
        closed_at: Time.now
      )
    end
  end

  def is_for_a_fully_booked_learning_item?
    learning_item.is_a?(::ThreeSixtyLearning::Session) && three_sixty_learning_session.fully_booked_on_lms?
  end

  private

  def remove_from_learning_item
    Rails.logger.info "Removing user #{user.lms_id} from learning item #{learning_item.lms_id} on LMS"
    case learning_item_type
    when 'ThreeSixtyLearning::Group'
      remove_user_from_three_sixty_learning_group
    when 'ThreeSixtyLearning::Session'
      remove_user_from_three_sixty_learning_session
    when 'RiseUp::Training'
      remove_user_from_rise_up_training
    when 'RiseUp::TrainingPath'
      remove_user_from_rise_up_training_path
    when 'RiseUp::Group'
      remove_user_from_rise_up_group
    when 'RiseUp::SessionGroup'
      remove_user_from_rise_up_session_group
    when 'RiseUp::Session'
      remove_user_from_rise_up_session
    when 'Moodle::Group'
      remove_user_from_moodle_group
    when 'Moodle::Course'
      remove_user_from_moodle_course
    when 'Moodle::Tenant'
      remove_user_from_moodle_tenant
    when 'CanvasInstructure::Course'
      remove_user_from_canvas_instructure_course
    when 'CanvasInstructure::Section'
      remove_user_from_canvas_instructure_section
      # INSERT_ADDITIONAL_LMS_CASE_FOR_remove_user_from_learning_item
    end
  end

  def remove_user_from_moodle_course
    lms_client.enrolments.destroy(
      user_id: user.lms_id,
      course_id: learning_item.lms_id
    )
  end

  def remove_user_from_moodle_tenant
    lms_client.tenants.suspend_users(
      user_ids: [user.lms_id]
    )
  end

  def remove_user_from_rise_up_session_group
    lms_client.delete_session_group_subscription(lms_id)
  end

  def remove_user_from_rise_up_session
    lms_client.delete_classroom_session_registrations(lms_id)
  end

  def remove_user_from_rise_up_group
    lms_client.unregister_users_to_group(
      rise_up_group.lms_id,
      [
        { id: user.lms_id }
      ]
    )
  end

  def remove_user_from_rise_up_training
    lms_client.delete_course_registration(lms_id)
  end

  def remove_user_from_rise_up_training_path
    lms_client.delete_training_path_subscription(lms_id)
  end

  def remove_user_from_three_sixty_learning_group
    lms_client.remove_user_from_group(
      three_sixty_learning_group.lms_id,
      ERB::Util.url_encode(user.email)
    )
  end

  def remove_user_from_three_sixty_learning_session
    lms_client.remove_user_from_session(
      three_sixty_learning_session._id,
      ERB::Util.url_encode(user.email)
    )
  end

  def remove_user_from_moodle_group; end

  def remove_user_from_canvas_instructure_course
    lms_client.delete_course_enrollment(
      learning_item.lms_id,
      lms_id
    )
  end

  def remove_user_from_canvas_instructure_section
    # Logic to remove user from CanvasInstructure::Section
  end
  # INSERT_NEW_METHOD_remove_user_from_learning_item_method

  def add_user_to_learning_item_on_lms
    # raise error if learning item or user has no lms_id
    raise 'Learning item has no LMS ID' unless learning_item.lms_id.present?
    raise 'User has no LMS ID' unless user.lms_id.present?

    case learning_item_type
    when 'ThreeSixtyLearning::Group'
      add_user_to_three_sixty_learning_group
    when 'ThreeSixtyLearning::Session'
      add_user_to_three_sixty_learning_session
    when 'ThreeSixtyLearning::PathSession'
      add_user_to_three_sixty_learning_path_session
    when 'RiseUp::Training'
      add_user_to_rise_up_training
    when 'RiseUp::Group'
      add_user_to_rise_up_group
    when 'RiseUp::SessionGroup'
      add_user_to_rise_up_session_group
    when 'RiseUp::Session'
      add_user_to_rise_up_session
    when 'RiseUp::TrainingPath'
      add_user_to_rise_up_training_path
    when 'Moodle::Group'
      add_user_to_moodle_group
    when 'Moodle::Course'
      add_user_to_moodle_course
    when 'Moodle::Tenant'
      add_user_to_moodle_tenant
    when 'Yunoo::Path'
      add_user_to_yunoo_path
    when 'CanvasInstructure::Course'
      add_user_to_canvas_instructure_course
    when 'CanvasInstructure::Section'
      add_user_to_canvas_instructure_section
      # INSERT_ADDITIONAL_LMS_CASE_FOR_add_user_to_learning_item
    end
  end

  def add_user_to_moodle_tenant
    lms_client.tenants.allocate_users(
      user_id: user.lms_id,
      tenant_id: learning_item.lms_id
    )
  end

  def add_user_to_yunoo_path
    RegistrationMailer.with(
      registration: self
    ).notify_access_granted_to_yunoo_path.deliver_later
  end

  # TODO: store the result of this call in db for debug
  # {"status"=>"unable to invite user using this email"}
  def add_user_to_three_sixty_learning_session
    lms_client.add_user_to_session(
      three_sixty_learning_session.lms_id,
      ERB::Util.url_encode(user.lms_email)
    )
  end

  def add_user_to_three_sixty_learning_group
    lms_client.add_user_to_group(
      three_sixty_learning_group.lms_id,
      ERB::Util.url_encode(user.lms_email)
    )
  end

  def add_user_to_three_sixty_learning_path_session
    lms_client.add_users_to_path_session(
      three_sixty_learning_path_session.lms_id,
      {
        userIds: [user.lms_id]
      }
    )
  end

  def add_user_to_moodle_course
    Rails.logger.info "Adding user #{user.lms_id} to Moodle course #{learning_item.lms_id}"
    lms_client.enrolments.create(
      user_id: user.lms_id,
      course_id: learning_item.lms_id
    )
  end

  def rise_up_course_registration_params
    base_params = { sendemail: true }
    base_params[:iduserregister] = user.lms_id if user.is_a?(Customer)
    Rails.logger.info("rise_up_course_registration_params  user #{user.lms_id} base_params = #{base_params}")
    base_params
  end

  def add_user_to_rise_up_training
    response = lms_client.create_course_registration(
      user.lms_id,
      learning_item.lms_id,
      rise_up_course_registration_params
    )

    update!(lms_data: response, lms_id: response.id)
  end

  def add_user_to_rise_up_training_path
    begin
      response = lms_client.create_training_path_subscription(
        user.lms_id,
        learning_item.lms_id
      )
    rescue RiseUp::ApiResponseError => e
      raise e unless e.message.include?('Training path subscription already exists')

      response = lms_client.retrieve_training_path_subscriptions({ iduser: user.lms_id,
                                                                   idpath: learning_item.lms_id })
      raise e unless response.present?

      response = response.first
    end
    update!(lms_data: response, lms_id: response.id)
  end

  def add_user_to_rise_up_session_group
    response = lms_client.create_course_registration(
      user.lms_id,
      learning_item.training.lms_id,
      rise_up_course_registration_params
    )
    response = lms_client.create_session_group_subscription(
      user.lms_id,
      learning_item.lms_id
    )
    update(lms_data: response, lms_id: response.id)
  end

  def add_user_to_rise_up_session
    response = lms_client.create_course_registration(
      user.lms_id,
      learning_item.training.lms_id,
      rise_up_course_registration_params
    )

     response = lms_client.create_classroom_session_registrations(
      user.lms_id,
      learning_item.lms_id,
      { sendemail: true }
    )
    update(lms_data: response, lms_id: response.id)
  end

  def add_user_to_rise_up_group
    response = lms_client.register_users_to_group(
      learning_item.lms_id,
      [{
        id: user.lms_id
      }]
    )
  end

  def add_user_to_moodle_group
    # Logic to add user to Moodle::Group
  end

  def add_user_to_canvas_instructure_course
    response = lms_client.create_course_enrollment(
      user.lms_id,
      learning_item.lms_id
    )
    update(lms_data: response, lms_id: response.id)
  end

  def add_user_to_canvas_instructure_section
    response = lms_client.create_section_enrollment(
      user.lms_id,
      learning_item.lms_id
    )
    update(lms_data: response, lms_id: response.id)
  end
  # INSERT_NEW_METHOD_add_user_to_learning_item_method

  def lms_client
    user.account.lms_client
  end
end
