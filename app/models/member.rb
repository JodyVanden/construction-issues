class Member < ApplicationRecord
  has_secure_password

  # Associations
  has_many :sessions,         dependent: :destroy
  has_many :created_projects, class_name: "Project", foreign_key: :created_by_id, dependent: :destroy
  has_many :reported_issues,  class_name: "Issue",   foreign_key: :reported_by_id, dependent: :destroy
  has_many :assigned_issues,  class_name: "Issue",   foreign_key: :assigned_to_id, dependent: :nullify
  has_many :events,           dependent: :destroy
  has_many :comments,         dependent: :destroy

  # Enums
  enum :role, %w[owner manager contractor].index_by(&:itself)

  # Normalizes
  normalizes :email_address, with: ->(e) { e.strip.downcase }

  # Validations
  validates :name, :email_address, :role, presence: true
  validates :email_address, uniqueness: {case_sensitive: false}
  validates :uid, uniqueness: {scope: :provider}, allow_nil: true

  # Password reset token (Rails built-in auth)
  generates_token_for :password_reset, expires_in: 15.minutes do
    password_salt.last(10)
  end
end
