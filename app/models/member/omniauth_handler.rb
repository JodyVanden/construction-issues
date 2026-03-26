class Member::OmniauthHandler
  private attr_reader :auth

  def initialize(auth)
    @auth = auth
  end

  def self.call(auth)
    new(auth).call
  end

  def call
    Member.find_or_create_by!(provider: auth.provider, uid: auth.uid) do |member|
      member.name = auth.info.name
      member.email_address = auth.info.email
      member.role = :contractor
      member.password = SecureRandom.hex(24)
    end
  end
end
