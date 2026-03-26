class Project < ApplicationRecord
  # Associations
  belongs_to :created_by, class_name: "Member", counter_cache: :projects_count
  has_many :locations, dependent: :destroy
  has_many :issues, dependent: :destroy

  # Enums
  enum :status, %w[active completed archived].index_by(&:itself)

  # Normalizes
  normalizes :name, with: ->(n) { n.strip }

  # Validations
  validates :name, :status, presence: true
  validates :created_by, presence: true

  # Scopes
  scope :recent, -> { order(created_at: :desc) }
end
