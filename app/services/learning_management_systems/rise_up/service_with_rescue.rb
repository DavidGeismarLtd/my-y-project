module LearningManagementSystems
  module RiseUp
    module ServiceWithRescue
      def handle_expired_token_error
        account.global_config.update(rise_up_access_token_details: nil)
        LearningManagementSystems::RiseUp::ClientService.call(global_config: account.global_config)
        # call
      end
      # def self.included(base)
      #   base.extend ClassMethods
      # end
      #
      # module ClassMethods
      #   def call(**kwargs)
      #     new(**kwargs).call
      #   rescue ::RiseUp::ExpiredTokenError => e
      #     instance_eval do
      #       handle_expired_token_error
      #     end
      #   end
      # end
    end
  end
end
