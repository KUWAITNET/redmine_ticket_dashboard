# frozen_string_literal: true

class TicketDashboardController < ApplicationController
  before_action :require_login
  before_action :authorize_global

  def index
    counts = Issue.visible(User.current).group(:status_id).count
    open_statuses = IssueStatus.where(is_closed: false)
    @ticket_total = counts.values.sum
    @ticket_open = counts.slice(*open_statuses.ids).values.sum
    @ticket_closed = @ticket_total - @ticket_open

    status_id = Setting.plugin_ticket_dashboard['progress_status_id']
    @progress_status = if status_id.present?
                         open_statuses.find_by(id: status_id)
                       else
                         name = I18n.t(:default_issue_status_in_progress, locale: Setting.default_language)
                         open_statuses.named(name).first
                       end
    @ticket_in_progress = counts.fetch(@progress_status.id, 0) if @progress_status
  end
end
