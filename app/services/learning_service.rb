
class LearningService
  # sign_up_strategy depends on weather we talking dpc or other

  def client
    @client ||= Learning360::Client.new ENV["LEARNING_API_KEY"], ENV["LEARNING_COMPANY_ID"]
  end

  def sync_zedental_360(data = {})
    # add_user_to_session(session_id, user_id)
    # @client.create_or_invite_user(data)
    # @client.get_groups
    # @client.add_user_to_group(data[:group_id], data[:email])
  end

  def sync_360_zedental
    lms_programs = client.get_templates
    lms_programs.each do |lms_program|
      create_or_update_zedental_program(lms_program)
    end
  end

  private

  def create_or_update_zedental_program(lms_program)
    existing_program = zedental_program(lms_program)
    if existing_program
      existing_program.update(lms_data: lms_program)
    else
      program = Program.new(
        lms_data: lms_program,
        category_id: get_category(lms_program['name'])&.id,
        author_id: get_or_create_author(lms_program['author']).id
      )
      program.save(validate: false)
    end
  end

  def get_or_create_author(lms_program_author)
    author = Author.find_by_email(lms_program_author)
    return author if author
    author = Author.new(email: lms_program_author)
    author if author.save(validate: false)
  end

  def get_category(lms_program_name)
    category_name = lms_program_name.split('-').first
    Category.find_by_name(category_name)
  end

  def zedental_program(lms_program)
    Program.where('lms_data @> ?', {_id: lms_program['_id'] }.to_json).first
  end
end
#
# # class LearningService
# #   BASE = 'https://app.360learning.com/api/v1'
# #   attr_accessor :user_data
# #   attr_accessor :api
# #
# #   def initialize(user_data=nil)
# #     connect
# #     self.user_data = {
# #       mail: 'davidgeismar@hotmail.fr',
# #       firstName: 'david',
# #       lastName: 'geismar',
# #     }
# #   end
# #
# #   def connect
# #     @api ||= Faraday.new(url: BASE) do |faraday|
# #       faraday.response :logger
# #       faraday.adapter Faraday.default_adapter
# #       faraday.params['apiKey'] = ENV['360_LEARNING_API_KEY']
# #       faraday.params['company'] = ENV['360_LEARNING_COMPANY_ID']
# #     end
# #   end
# #
# #   def create_account
# #     response = api.post('/users') do |req|
# #       req.headers['Accept'] = '*/*'
# #       req.headers['Content-Type'] = 'application/x-www-form-urlencoded'
# #       req.body = URI.encode_www_form(user_data)
# #     end
# #     binding.pry
# #   end
# # end
# # curl --location --request POST 'https://app.360learning.com/api/v1/users?company=company_id&apiKey=api_key' \
# # --data-urlencode 'mail=dummy_user@360learning.com' \
# # --data-urlencode 'password=Agh56HJ' \
# # --data-urlencode 'firstName=Paul' \
# # --data-urlencode 'lastName=Durand' \
# # --data-urlencode 'phone=0123456789' \
# # --data-urlencode 'lang=fr' \
# # --data-urlencode 'job=Testeur' \
# # --data-urlencode 'roles[0]=learner' \
# # --data-urlencode 'organization=Org.' \
# # --data-urlencode 'custom=AZE12345' \
# # --data-urlencode 'labels[0]=LabelCreatedWithTheAPI 0' \
# # --data-urlencode 'labels[1]=LabelCreatedWithTheAPI 1' \
# # --data-urlencode 'groups[0]=5694ea540fa69fdd0ec0004f' \
# # --data-urlencode 'groups[1]=5ae6f128331332775cfb14be' \
# # --data-urlencode 'sendCredentials=true'
