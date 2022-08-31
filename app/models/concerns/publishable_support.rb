module PublishableSupport
  extend ActiveSupport::Concern

  PUBLICATION_STATUS_ORDER = %i[published draft]
  included do
    enum publication_status: { published: 'published', draft: 'draft' },
         _prefix: :publication_status
    # TO uncomment after migration
    validate :price_presence, if: -> { %w[payment subscription].include?(stripe_checkout_mode) }
    validates :price_recurring_interval, presence: true, if: -> { stripe_checkout_mode == 'subscription' }
    validates :publication_status, inclusion: { in: publication_statuses.keys }
    translates :publication_status, type: :string
    # temporary TOREMOVE
    # translates :pub_status, type: :string
    scope :visible, -> { where(publication_status: %w[published]) }
    scope :order_by_publication_status, lambda {
      order(Arel.sql(PUBLICATION_STATUS_ORDER.map do |publication_status|
                       "publication_status='#{publication_status}' DESC"
                     end.join(', ')))
    }
  end

  def price_presence
    unless price_cents&.positive? || price_without_tax_cents&.positive?
      errors.add(
        :base,
        'Price must be filled in payment or subscription mode'
      )
    end
  end

  class_methods do
    def present_publication_status_select
      publication_statuses.map do |k, _v|
        Translator.new(k) do |k|
          I18n.t "activerecord.attributes.product.publication_statuses.#{k}"
        end
      end
    end
  end
end
