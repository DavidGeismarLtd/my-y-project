class ApplicationFeeCalculator
  BASE_MONTH_REVENUE_LIMIT = 1000 * 100
  HIGH_MONTH_REVENU_LIMIT = 10_000 * 100
  FIXED_FEE = 0.75 * 100
  COMMISSION_RATES = {
    first_tier: 10,
    second_tier: 7.5,
    third_tier: 5
  }.freeze

  def self.call(current_month_revenue, transaction_amount)
    new(current_month_revenue, transaction_amount).perform
  end

  def initialize(current_month_revenue, transaction_amount)
    @expected_month_revenue = current_month_revenue + transaction_amount
    @transaction_amount = transaction_amount
  end

  def perform
    find_commission_rate
    fee = (@commission_rate * @transaction_amount) / 100 + FIXED_FEE
    fee.to_i
  end

  private

  def find_commission_rate
    fees.each do |commission_tier, condition|
      if condition
        @commission_rate = COMMISSION_RATES[commission_tier]
        break
      end
    end
  end

  def fees
    {
      first_tier: @expected_month_revenue < BASE_MONTH_REVENUE_LIMIT,
      second_tier: BASE_MONTH_REVENUE_LIMIT < @expected_month_revenue && @expected_month_revenue < HIGH_MONTH_REVENU_LIMIT,
      third_tier: HIGH_MONTH_REVENU_LIMIT < @expected_month_revenue
    }
  end
end
