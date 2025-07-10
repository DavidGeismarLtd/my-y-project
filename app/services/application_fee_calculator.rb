class ApplicationFeeCalculator
  def self.call(shop, transaction_amount)
    new(shop, transaction_amount).perform
  end

  def initialize(shop, transaction_amount)
    @shop = shop
    @expected_month_revenue = @shop.current_month_revenue + transaction_amount
    @transaction_amount = transaction_amount
  end

  def perform
    find_commission_rate
    fee = (@commission_rate.to_f * @transaction_amount) / 100 + @shop.payment_config['fixed_fee'].to_f
    fee.to_i
  end

  private

  def find_commission_rate
    fees.each do |commission_tier, condition|
      if condition
        @commission_rate = @shop.payment_config[commission_tier.to_s]
        break
      end
    end
  end

  def fees
    {
      first_tier_percentage: @expected_month_revenue < @shop.payment_config['low_monthly_revenue_limit'],
      second_tier_percentage: @shop.payment_config['low_monthly_revenue_limit'] < @expected_month_revenue && @expected_month_revenue < @shop.payment_config['high_monthly_revenue_limit'],
      third_tier_percentage: @shop.payment_config['high_monthly_revenue_limit'] < @expected_month_revenue
    }
  end
end
