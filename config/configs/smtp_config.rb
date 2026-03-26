class SmtpConfig < ApplicationConfig
  attr_config :address, :port, :username, :password, :domain
end
