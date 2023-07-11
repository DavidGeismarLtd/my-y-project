module PublishableSupport
  extend ActiveSupport::Concern

  PUBLICATION_STATUS_ORDER = %i[published draft]
  included do
    # json
    enum publication_status: { published: 'published', draft: 'draft' },
         _prefix: :publication_status
    # TO uncomment after migration
    validates :price_recurring_interval, presence: true, if: -> { acquisition_mode == 'subscription' }
    # TODO: is this validation working ? as publication status is translated !???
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
end
