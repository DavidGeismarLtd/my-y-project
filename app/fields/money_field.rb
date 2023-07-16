# frozen_string_literal: true

class MoneyField < Administrate::Field::Base
  def to_s
    data
  end

  def money
    @money ||= ::Money.new(data, code)
  end

  def code
    options.fetch(:code, ActsAsTenant.current_tenant.default_currency_code)
  end

  def format_money
    Money.from_cents(data, code).format
  end

  def symbol
    Money::Currency.new(code).symbol
  end
end
