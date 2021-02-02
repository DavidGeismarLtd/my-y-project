class Checkout
  # This model has no database on its own
  # It declaratively orchestrate the checkout step by step
  # It ensures conditions are fulfilled at each step
  attr_reader :current_step, :steps
  attr_accessor :customer, :billing_address, :cart

  STEPS = %i[
    sign_up
    billing_address
    ready_to_checkout
  ]

  def steps_conditions
    {
      sign_up: :initial_step,
      billing_address: customer.present?,
      ready_to_checkout: billing_address.present?
    }
  end

  def initialize(customer:, billing_address:, cart:)
    @customer = customer
    @billing_address = billing_address
    @cart = cart
  end

  def current_step
    STEPS[(first_failing_step_index || 0) - 1].to_sym
  end

  def failing_step?(step)
    !passing_steps.include?(step)
  end

  def passing_steps
    steps_conditions.select do |_k, v|
      [:initial_step, true].include?(v)
    end.keys
  end

  def first_failing_step_index
    STEPS.find_index { |step| failing_step?(step) }
  end
end
