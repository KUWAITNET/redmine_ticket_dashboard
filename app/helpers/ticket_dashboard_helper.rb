# frozen_string_literal: true

module TicketDashboardHelper

  def ticket_dashboard_status_class(status)
    case status.to_s

    when 'open'
      'ticket-dashboard-open'

    when 'progress'
      'ticket-dashboard-progress'

    when 'closed'
      'ticket-dashboard-closed'

    else
      'ticket-dashboard-total'

    end
  end

end
