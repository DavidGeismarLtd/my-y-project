namespace :jwt do
  desc 'Remove old JWT tokens'
  task remove_duplicates: :environment do
    JwtTracker.where('used_at < ?', 1.day.ago).destroy_all
  end

  desc "Generate a JWT token for a specific user by email"
  task :generate_for_user, %i[email] => [:environment] do |t, args|
    require 'jwt'

    # Get the email argument from the command line
    email = args[:email]

    unless email
      puts "Please provide the user's email as an argument: rake jwt:generate_for_user[email=user@example.com] or EMAIL=user@example.com rake jwt:generate_for_user"
      exit 1
    end

    # Find the user by email
    user = User.find_by(email: email)
    unless user
      puts "User not found with email: #{email}"
      exit 1
    end

    # Generate the JWT token
    payload = {
      email: user.email,
      exp: Time.now.to_i + 3600,  # Expiration time (1 hour from now)
      jti: SecureRandom.uuid       # Unique token ID (prevents replay attacks)
    }

    # Shared secret (make sure this matches the secret used in your SSO setup)
    secret = ENV['YUNOO_SSO_SECRET']

    # Encode the token
    token = JWT.encode(payload, secret, 'HS256')

    # Output the generated token
    puts "Generated JWT for user #{user.email}:"
    puts token
  end

end
