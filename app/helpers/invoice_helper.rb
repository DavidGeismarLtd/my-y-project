module InvoiceHelper
  def invoice_individual_checked?(invoice, billing_detail)
    if invoice.new_record?
      billing_detail.billable_kind_individual?
    else
      invoice.billable_kind_individual?
    end
  end

  def invoice_company_checked?(invoice, billing_detail)
    if invoice.new_record?
      billing_detail.billable_kind_company?
    else
      invoice.billable_kind_company?
    end
  end
end
