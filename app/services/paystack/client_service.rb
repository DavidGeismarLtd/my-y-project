module Paystack
  class ClientService < ApplicationService
    attr_accessor :global_config, :mode

    def initialize(account, mode)
      self.global_config = account.global_config
      self.mode = mode
      super()
    end

    def call
      ::Paystack::Client.new(
        public_key: paystack_public_key,
        private_key: paystack_private_key
      ).init!
    end

    private

    def paystack_public_key
      global_config.send("#{mode}_paystack_public_key")
    end

    def paystack_private_key
      global_config.send("#{mode}_paystack_private_key")
    end
  end
end
