#!/bin/sh
set -eu
version=${1:-7.0}
cd "$(dirname "$0")/.."
"${CONTAINER_CLI:-kiri}" run --rm -v "$PWD:/plugin:ro" \
  -e REDMINE_DB_DATABASE=sqlite/dashboard-test.db "redmine:$version" sh -ec '
    mkdir plugins/ticket_dashboard
    cp -R /plugin/app /plugin/assets /plugin/config /plugin/init.rb plugins/ticket_dashboard/
    for dir in db lib; do
      if [ -d "/plugin/$dir" ]; then cp -R "/plugin/$dir" plugins/ticket_dashboard/; fi
    done
    /docker-entrypoint.sh bundle exec rake redmine:load_default_data REDMINE_LANG=en >/tmp/setup.log ||
      { tail -40 /tmp/setup.log; exit 1; }
    bundle exec rake redmine:plugins:migrate
    bundle exec rails runner /plugin/test/dashboard.rb
  '
