# Finds or create a Sellsy Client given a ZeDental user
class Sellsy::ClientFromUser
  include Sellsy

  def initialize(user)
    @user = user
    @sellsy_client = nil
  end

  def perform
    update_user(create_sellsy_client) unless @user.sellsy_client_id.present?
    @sellsy_client = fetch_sellsy_client(@user.sellsy_client_id)
  rescue StandardError => e
    # TODO, remove this when sentry is fixed
    Sentry.capture_exception(e)
  end

  class << self
    def perform(*args)
      new(*args).perform
    end
  end

  private

  def fetch_sellsy_client(sellsy_client_id)
    send_request(
      'Client.getOne',
      {
        clientid: sellsy_client_id
      }
    )['response']
  end

  def create_sellsy_client
    send_request(
      'Client.create',
      sellsy_client_params
    )['response']['client_id']
  end

  def update_user(sellsy_client_id)
    @user.update!(
      sellsy_client_id: sellsy_client_id
    )
  end

  def type_of_client
    company_name.present? ? 'corporation' : 'person'
  end

  def contact_name
    company_name.present? ? company_name : user_full_name
  end

  def company_name
    @user.address&.company_name
  end

  def user_full_name
    @user.full_name
  end

  def sellsy_client_params
    params = {}
    params[:third] = sellsy_third_params
    params[:contact] = sellsy_contact_params
    params[:address] = sellsy_address_params if @user.address.present?
    params
  end

  def sellsy_third_params
    {
      name: contact_name,
      type: type_of_client,
      email: @user.email
      # tel: '',
      # mobile: '',
      # web: '',
      # siret: '',
      # siren: '',
      # vat: '',
      # rcs: '',
      # apenaf: '',
      # capital: '',
      # tags: '',
      # stickyNote: '',
      # rateCategory: '',
      # linkedin: ''
    }
  end

  def sellsy_contact_params
    {
      name: @user.full_name,
      # forename: '',
      email: @user.email,
      # tel: '',
      # fax: '',
      # mobile: '',
      # web: '',
      # position: '',
      # civil: '',
      # birthdate: '',
      # stickyNote: ''
    }
  end

  def sellsy_address_params
    if @user.address.present?
      {
        name: contact_name,
        part1: @user.address.line_1,
        part2: @user.address.line_2,
        part3: '',
        part4: '',
        zip: @user.address.zipcode,
        town: @user.address.city,
        countrycode: @user.address.country
      }
    end
  end
end
