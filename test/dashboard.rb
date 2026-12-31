# frozen_string_literal: true

DASHBOARD_PATH = '/ticket_dashboard'
# Run only through test/run.sh in a disposable official Redmine image.
unless ActiveRecord::Base.connection_db_config.database == 'sqlite/dashboard-test.db' && Project.none?
  abort 'Expected a fresh dashboard test database'
end

def check(condition, message)
  raise message unless condition
end

def visit(session, path, status = 200)
  session.get(path)
  check(session.response.status == status, "#{path} returned #{session.response.status}, expected #{status}")
  Nokogiri::HTML(session.response.body)
end

def login(user, password)
  session = ActionDispatch::Integration::Session.new(Rails.application)
  token = visit(session, '/login').at_css('#login-form input[name=authenticity_token]')['value']
  session.post('/login', params: { username: user.login, password: password, authenticity_token: token })
  check(session.response.redirect?, "Login failed for #{user.login}")
  session
end

def check_menu(session, expected)
  item = visit(session, '/').at_css("#top-menu a[href='#{DASHBOARD_PATH}']")
  check(item&.text&.strip == expected, "Expected menu #{expected.inspect}, got #{item&.text.inspect}")
end

Rails.logger.level = Logger::WARN
Setting.login_required = '0'
Setting.default_language = 'en'
password = SecureRandom.hex(16)
admin = User.find_by_login('admin')
admin.must_change_passwd = false
admin.password = admin.password_confirmation = password
admin.save!
User.current = admin
viewer = User.new(firstname: 'Test', lastname: 'Viewer', mail: 'viewer@example.org', language: 'en')
viewer.login = 'viewer'
viewer.password = viewer.password_confirmation = password
viewer.save!
role = Role.create!(name: 'Dashboard viewer', permissions: [:view_issues], users_visibility: 'members_of_visible_projects')
project = Project.create!(name: 'Visible', identifier: 'visible', is_public: false, trackers: [Tracker.first])
project.enabled_module_names = ['issue_tracking']
Member.create!(project: project, user: viewer, role_ids: [role.id])

other = Project.create!(name: 'Second', identifier: 'second', is_public: false)
other_role = Role.create!(name: 'Other role', permissions: [:view_issues], users_visibility: 'members_of_visible_projects')
Member.create!(project: other, user: viewer, role_ids: [other_role.id])

guest = ActionDispatch::Integration::Session.new(Rails.application)
check_menu(guest, nil)
visit(guest, DASHBOARD_PATH, 302)
session = login(viewer, password)
check_menu(session, nil)
visit(session, DASHBOARD_PATH, 403)
User.current = admin
hidden = Project.create!(name: 'Hidden', identifier: 'hidden', is_public: false, trackers: [Tracker.first])
hidden.enabled_module_names = ['issue_tracking']
work = IssueStatus.named('In Progress').first!
closed = IssueStatus.find_by!(is_closed: true)
[[project, work], [project, closed], [hidden, work]].each do |target, status|
  Issue.create!(project: target, author: admin, tracker: Tracker.first, subject: 'Demo', status: status)
end
role.add_permission!(:view_ticket_dashboard)
check_menu(session, 'Ticket Dashboard')
page = visit(session, DASHBOARD_PATH)
check(page.css('.ticket-dashboard-number').map { |n| n.text.to_i } == [2, 1, 1, 1], 'Hidden issue counted')
page.css('a.ticket-dashboard-card').each do |link|
  count = link.at_css('.ticket-dashboard-number').text.to_i
  check(visit(session, link['href']).css('tr.issue').size == count, "Wrong filter: #{link['href']}")
end
manager = login(admin, password)
check_menu(manager, 'Ticket Dashboard')
check(visit(manager, DASHBOARD_PATH).at_css('.ticket-dashboard-total strong').text.to_i == 3, 'Incorrect admin total')
visit(manager, '/settings/plugin/ticket_dashboard')
Setting.plugin_ticket_dashboard = { 'progress_status_id' => work.id.to_s }
work.update!(name: 'Working')
check(visit(session, DASHBOARD_PATH).at_css('.ticket-dashboard-progress')['href'].include?("status_id=#{work.id}"),
      'Renaming the selected status broke its filter')
Setting.plugin_ticket_dashboard = { 'progress_status_id' => closed.id.to_s }
check(!visit(session, DASHBOARD_PATH).at_css('.ticket-dashboard-progress'), 'Closed status used for progress')
role.remove_permission!(:view_ticket_dashboard)
check_menu(session, nil)
visit(session, DASHBOARD_PATH, 403)
puts "Ticket Dashboard passed on Redmine #{Redmine::VERSION}"
