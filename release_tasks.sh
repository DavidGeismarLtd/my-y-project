# Debugging environment variables
echo "DEBUG: GITHUB_TOKEN=$GITHUB_TOKEN"

bundle install --deployment --without development test

bundle exec rake db:migrate
# bundle exec rake editables:migrations:add_fields_or_pages
