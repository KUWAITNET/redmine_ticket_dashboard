# frozen_string_literal: true

Redmine::Plugin.register :ticket_dashboard do

  name 'Ticket Dashboard'

  author 'KUWAITNET'
  author_url 'https://kuwaitnet.com'
  url 'https://github.com/KUWAITNET/redmine_ticket_dashboard'

  description 'Ticket statistics dashboard for Redmine'

  version '1.0.0'

  requires_redmine :version_or_higher => '6.0.0'


  permission :view_ticket_dashboard,
             {
               :ticket_dashboard => [:index]
             },
             :require => :loggedin


  menu :top_menu,
       :ticket_dashboard,
       {
         :controller => 'ticket_dashboard',
         :action => 'index'
       },
       :caption => :label_ticket_dashboard,
       :after => :administration


  menu :admin_menu,
       :ticket_dashboard_admin,
       {
         :controller => 'ticket_dashboard',
         :action => 'index'
       },
       :caption => :label_ticket_dashboard

end
