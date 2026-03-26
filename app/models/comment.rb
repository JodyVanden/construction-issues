class Comment < ApplicationRecord
  # Associations
  belongs_to :issue,  counter_cache: true
  belongs_to :member

  # Normalizes
  normalizes :body, with: ->(b) { b.strip }

  # Validations
  validates :body, presence: true

  # Scopes
  scope :chronological, -> { order(created_at: :asc) }
end
