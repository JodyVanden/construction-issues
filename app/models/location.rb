class Location < ApplicationRecord
  # Associations
  belongs_to :project, counter_cache: true
  has_many :issues, dependent: :restrict_with_exception

  # Normalizes
  normalizes :name, with: ->(n) { n.strip }
  normalizes :code, with: ->(c) { c.strip.upcase }

  # Validations
  validates :name, :code, presence: true
  validates :code, uniqueness: {scope: :project_id}

  # Scopes
  scope :ordered, -> { order(:name) }
end
