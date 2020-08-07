class Lead
  include ActiveModel::Validations
  attr_reader :first_name, :last_name, :email, :message

  def initialize params
    @first_name = params[:first_name]
    @last_name = params[:last_name]
    @email = params[:email]
    @message = params[:message]
  end
end
