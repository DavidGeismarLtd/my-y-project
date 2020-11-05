# Finds or create a Sellsy Contact given a ZeDental user
class Sellsy::ContactFromUser
  include Sellsy

  def initialize(user)
    @user = user
    @sellsy_contact = nil
  end

  def perform
    update_user(create_sellsy_contact) unless @user.sellsy_contact_id.present?
    @sellsy_contact = fetch_sellsy_contact(@user.sellsy_contact_id)
  end

  class << self
    def perform(*args)
      new(*args).perform
    end
  end

  private

  def fetch_sellsy_contact(sellsy_contact_id)
    send_request(
      'Peoples.getOne',
      {
        id: sellsy_contact_id
      }
    )['response']
  end

  def create_sellsy_contact
    send_request(
      'Peoples.create',
      people:
        {
          name: @user.full_name,
          email: @user.email
        }
    )['response']['id']
  end

  def update_user(sellsy_contact_id)
    @user.update!(
      sellsy_contact_id: sellsy_contact_id
    )
  end
end
