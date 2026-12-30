class TicketDashboardController < ApplicationController

  before_action :require_login

  def index

    @ticket_total = Issue.count

    @ticket_open =
      Issue
        .joins(:status)
        .where(
          :issue_statuses => {
            :is_closed => false
          }
        )
        .count

    @ticket_closed =
      Issue
        .joins(:status)
        .where(
          :issue_statuses => {
            :is_closed => true
          }
        )
        .count

    @ticket_in_progress =
      Issue
        .joins(:status)
        .where(
          :issue_statuses => {
            :name => 'In Progress',
            :is_closed => false
          }
        )
        .count

    @ticket_open_percentage =
      if @ticket_total > 0
        (
          @ticket_open.to_f /
          @ticket_total.to_f *
          100
        ).round(1)
      else
        0
      end

    @ticket_closed_percentage =
      if @ticket_total > 0
        (
          @ticket_closed.to_f /
          @ticket_total.to_f *
          100
        ).round(1)
      else
        0
      end

  end

end
