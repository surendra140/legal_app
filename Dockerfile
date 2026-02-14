# Use a slim version of Ruby for speed and security
FROM ruby:3.2.2-slim
# Install system dependencies (PostgreSQL client and build tools)
RUN apt-get update -qq && apt-get install -y build-essential libpq-dev nodejs
# Set the working directory inside the container
WORKDIR /rails_legal_app
# Copy the Gemfile and install gems
COPY Gemfile Gemfile.lock ./
RUN bundle install
# Copy the rest of the application code
COPY Docker .
# Expose port 3000 to the network
EXPOSE 3000
# Start the Rails server
CMD ["rails", "server", "-b", "0.0.0.0"]
