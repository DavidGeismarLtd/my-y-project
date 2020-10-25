class Checkout
  # This model has no database on its own
  # It declaratively orchestrate the checkout step by step
  # It ensures conditions are fulfilled at each step
  attr_reader :current_step, :steps
  attr_accessor :customer, :billing_address, :basket

  STEPS = %i(
    sign_up
    billing_address
    checkout_summary
  )

  def steps_conditions
    {
      sign_up: :initial_step,
      billing_address: customer.present?,
      checkout_summary: billing_address.present?
    }
  end

  def initialize customer:, billing_address:, basket:
    @customer = customer
    @billing_address = billing_address
    @basket = basket
  end

  def current_step
    passing_steps = steps_conditions.select do |k, v|
      v == :initial_step || v == true
    end.keys
    STEPS[(STEPS.find_index { |step| !passing_steps.include?(step) } || 0) - 1].to_sym
  end
end
