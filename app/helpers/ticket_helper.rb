module TicketHelper
  def learners_count_select_values
    Ticket.learners_counts.keys.map do |key|
      [I18n.t("activerecord.attributes.ticket.learners_counts.#{key}"), key]
    end
  end
end
