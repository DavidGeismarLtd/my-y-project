#
# class LearningService
#   include HTTParty
#   base_uri 'app.360learning.com/api/v1'
#   attr_accessor :user_data
#
#   def initialize(user_data=nil)
#     self.user_data = {
#       mail: 'davidgeismar@hotmail.fr',
#       firstName: 'david',
#       lastName: 'geismar',
#     }
#   end
#
#   def create_account
#     response = self.class.post('/users', {
#       body: URI.encode_www_form(user_data),
#       query: {'apiKey' => ENV['360_LEARNING_API_KEY'], 'company' => ENV['360_LEARNING_COMPANY_ID']},
#       headers: {
#         "Content-Type" => "application/x-www-form-urlencoded"
#       },
#     })
#   end
# end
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
