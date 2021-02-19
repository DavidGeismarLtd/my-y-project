class Checkout
  # This model has no database on its own
  # It declaratively orchestrate the checkout step by step
  # It ensures conditions are fulfilled at each step
  attr_reader :current_step, :steps
  attr_accessor :customer, :cart

  STEPS = %i[
    sign_up
    ready_to_checkout
  ].freeze

  def steps_conditions
    {
      ready_to_checkout: customer.present?
    }
  end

  def initialize(customer:, cart:)
    @customer = customer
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
      [true].include?(v)
    end.keys
  end

  def first_failing_step_index
    STEPS.find_index { |step| failing_step?(step) }
  end
end
