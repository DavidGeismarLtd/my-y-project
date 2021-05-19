class ApplicationFeeCalculator
  BASE_MONTH_REVENUE_LIMIT = 1000 * 100
  HIGH_MONTH_REVENU_LIMIT = 10_000 * 100

  def self.call(current_month_revenue, transaction_amount)
    new(current_month_revenue, transaction_amount).perform
  end

  def initialize(account, transaction_amount)
    @account = account
    @expected_month_revenue = @account.current_month_revenue + transaction_amount
    @transaction_amount = transaction_amount
  end

  def perform
    find_commission_rate
    fee = (@commission_rate.to_f * @transaction_amount) / 100 + @account.payment_config['fixed_fee'].to_f
    fee.to_i
  end

  private

  def find_commission_rate
    fees.each do |commission_tier, condition|
      if condition
        @commission_rate = @account.payment_config[commission_tier.to_s]
        break
      end
    end
  end

  def fees
    {
      first_tier_percentage: @expected_month_revenue < BASE_MONTH_REVENUE_LIMIT,
      second_tier_percentage: BASE_MONTH_REVENUE_LIMIT < @expected_month_revenue && @expected_month_revenue < HIGH_MONTH_REVENU_LIMIT,
      third_tier_percentage: HIGH_MONTH_REVENU_LIMIT < @expected_month_revenue
    }
  end
end
