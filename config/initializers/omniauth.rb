Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
    AuthConfig.google_client_id,
    AuthConfig.google_client_secret
end

OmniAuth.config.on_failure = proc { |env|
  OmniAuth::FailureEndpoint.new(env).redirect_to_failure
}
