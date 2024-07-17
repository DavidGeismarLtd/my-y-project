module BillableItemSupport
  extend ActiveSupport::Concern

  included do
    belongs_to :billable, polymorphic: true
    has_one_attached :pdf_record, dependent: :detach
    belongs_to :user

    enum billable_kind: { individual: 'individual', company: 'company' }, _prefix: true
    # money rails
    monetize :total_without_tax_cents, :total_with_tax_cents, :total_tax_cents, :total_discount_cents,
             :total_with_tax_and_discount_cents

    after_create :update_billing_detail

    validates :to_country, :to_line_1, :to_city, :to_postal_code, presence: true

    with_options if: -> { billable_kind_individual? } do
      validates :to_first_name, :to_last_name, :to_email, :to_phone, presence: true
    end

    with_options if: -> { billable_kind_company? } do
      validates :to_company_name, :to_contact_email, :to_contact_first_name, :to_contact_last_name, :to_contact_phone,
                presence: true
    end
  end

  def to_deliverable_full_name
    if billable_kind_individual?
      "#{to_first_name} #{to_last_name}"
    else
      "#{to_contact_first_name} #{to_contact_last_name}"
    end
  end

  def to_deliverable_email
    if billable_kind_individual?
      to_email
    else
      to_contact_email
    end
  end

  def update_billing_detail
    billable.billing_detail.update!(
      billable_kind:,
      city: to_city,
      company_name: to_company_name,
      company_number: to_company_number,
      contact_email: to_contact_email,
      contact_first_name: to_contact_first_name,
      contact_last_name: to_contact_last_name,
      contact_phone: to_contact_phone,
      country: to_country,
      email: to_email,
      first_name: to_first_name,
      last_name: to_last_name,
      line_1: to_line_1,
      line_2: to_line_2,
      company_name: to_company_name,
      phone: to_phone,
      postal_code: to_postal_code,
      tax_number: to_tax_number
    )
  end
end
