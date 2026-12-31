# frozen_string_literal: true

Redmine::Plugin.register :ticket_dashboard do
  name 'Ticket Dashboard'
  author 'KUWAITNET'
  author_url 'https://kuwaitnet.com'
  url 'https://github.com/KUWAITNET/redmine_ticket_dashboard'
  description 'Ticket statistics dashboard for Redmine'
  version '1.1.0'
  requires_redmine version_or_higher: '6.1.0'

  settings default: { 'progress_status_id' => '' }, partial: 'settings/ticket_dashboard'
  permission :view_ticket_dashboard, { ticket_dashboard: [:index] }, require: :loggedin, read: true

  menu :top_menu, :ticket_dashboard, { controller: 'ticket_dashboard', action: 'index' },
       caption: :label_ticket_dashboard, after: :projects,
       if: proc { User.current.logged? && User.current.allowed_to?(:view_ticket_dashboard, nil, global: true) }
end
