# frozen_string_literal: true

module TicketDashboardHelper
  def ticket_dashboard_percentage(count)
    @ticket_total.zero? ? 0 : (100.0 * count / @ticket_total).round(1)
  end
end
