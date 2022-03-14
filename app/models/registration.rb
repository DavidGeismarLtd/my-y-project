# == Schema Information
#
# Table name: registrations
#
#  id                     :bigint           not null, primary key
#  closed_at              :datetime
#  learning_item_type     :string
#  created_at             :datetime
#  updated_at             :datetime
#  account_id             :bigint           not null
#  learning_item_id       :bigint
#  payment_transaction_id :bigint
#  product_id             :bigint
#  user_id                :bigint           not null
#
# Indexes
#
#  index_registrations_on_account_id              (account_id)
#  index_registrations_on_learning_item           (learning_item_type,learning_item_id)
#  index_registrations_on_payment_transaction_id  (payment_transaction_id)
#  index_registrations_on_product_id              (product_id)
#  index_registrations_on_user_id                 (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
class Registration < ApplicationRecord
  include Learnable
  acts_as_tenant(:account)
  belongs_to :user
  belongs_to :product
  belongs_to :account
  belongs_to :payment_transaction

  def session_start_date
    session&.startDate
  end

  def session_end_date
    session&.endDate
  end

  def self.create_with_360(args)
    create!(args).tap do |registration|
      registration.add_user_to_session if registration.session
    end
  end

  def program_presenter
    program&.yunoo_title
  end

  def mark_as_closed!
    update(closed_at: Time.current)
  end

  # TODO: store the result of this call in db for debug
  # {"status"=>"unable to invite user using this email"}
  def add_user_to_session
    lms_client.add_user_to_session(
      session._id,
      ERB::Util.url_encode(user.lms_email)
    )
  end

  def remove_user_from_group
    lms_client.remove_user_from_group(
      group._id,
      ERB::Util.url_encode(user.email)
    )
  end

  def remove_user_from_session
    lms_client.remove_user_from_session(
      session._id,
      ERB::Util.url_encode(user.email)
    )
  end

  def add_user_to_group
    group_item = GroupItem.find_by(
      item_type: 'Session',
      item_id: session.id
    ) || GroupItem.find_by(
      item_type: 'Program',
      item_id: session.program.id
    )

    return unless group_item

    lms_client.add_user_to_group(
      group_item.group._id,
      ERB::Util.url_encode(user.email)
    )
  end

  def mark_as_canceled!
    case learning_item_type
    when 'Group'
      remove_user_from_group
    when 'Session'
      remove_user_from_session
    end
  end

  private

  def lms_client
    user.account.lms_client
  end
end
