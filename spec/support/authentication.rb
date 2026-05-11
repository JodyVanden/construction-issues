module AuthenticationHelper
  def sign_in_as(member)
    post session_path, params: { email_address: member.email_address, password: "password" }
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelper, type: :request
  config.include AuthenticationHelper, type: :system
end
