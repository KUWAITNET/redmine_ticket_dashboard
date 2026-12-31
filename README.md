# Ticket Dashboard for Redmine

**Ticket Dashboard** shows total, open, in-progress and closed ticket counts. Select a count to open the corresponding issue list. Reload the page for updated counts.

## Access

In **Administration → Roles and permissions**, edit a role, select **View ticket dashboard** under **Project**, and save. This permission controls both the top menu and `/ticket_dashboard`. Administrators retain access.

- Redmine checks `view_ticket_dashboard` globally. A grant through any applicable role unlocks the dashboard. Granting it to the Non member role can enable it for all signed-in users.
- Counts cover all issues the viewer can see across projects. The permission does not grant access to additional issues.
- On upgrade, review existing grants of `view_ticket_dashboard`. Signed-in users without the permission lose dashboard access.

## In-progress status

Open **Administration → Plugins → Ticket Dashboard → Configure** to select an open status. The plugin stores its ID, so renaming it preserves the selection. With automatic selection, the dashboard looks for the default In Progress name in the Redmine installation's default language. If no matching open status exists, the dashboard omits that link and displays a configuration notice.

In-progress tickets also count toward the open total. The all-tickets link explicitly includes closed tickets.

## Installation and upgrades

Version 1.1 targets Redmine 6.1 and 7.0. From the Redmine application directory, clone the plugin for a new installation or update the existing checkout.

```sh
git clone https://github.com/KUWAITNET/redmine_ticket_dashboard.git plugins/ticket_dashboard
```

Restart Redmine. This plugin has no database migrations.

## Tests

Run `test/run.sh 6.1` and `test/run.sh 7.0` with Kiri. Each run creates a disposable Redmine instance with a fresh SQLite database.
