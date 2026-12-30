# Ticket Dashboard for Redmine

The dashboard shows total, open, in-progress and closed ticket counts, with percentages for open and closed tickets. Select a count to open the corresponding Redmine issue list.

## Installation

The plugin declares Redmine 6.0 or later. From the Redmine application directory, run the following command.

```sh
git clone https://github.com/KUWAITNET/redmine_ticket_dashboard.git plugins/ticket_dashboard
```

Restart Redmine and open **Ticket Dashboard** in the top menu or visit `/ticket_dashboard`. This plugin has no database migrations.

## How counts work

- Any signed-in user can see instance-wide counts, including tickets in projects they cannot access. The linked issue lists still apply Redmine permissions, so their totals can differ.
- The in-progress count includes open tickets whose status is named exactly `In Progress`. These tickets also count toward the open total.
- Reload the page to update the counts.
