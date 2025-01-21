# Debugging environment variables
# Export GITHUB_TOKEN if it's not set
export GITHUB_TOKEN=${GITHUB_TOKEN:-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}

# Debugging: Confirm if GITHUB_TOKEN is set (but don't print the full token)
if [ -z "$GITHUB_TOKEN" ]; then
  echo "DEBUG: GITHUB_TOKEN is not set or empty."
else
  echo "DEBUG: GITHUB_TOKEN is set."
fi

bundle install --deployment --without development test

bundle exec rake db:migrate
# bundle exec rake editables:migrations:add_fields_or_pages
