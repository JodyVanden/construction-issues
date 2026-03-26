class Event < ApplicationRecord
  # Associations
  belongs_to :issue,  counter_cache: true
  belongs_to :member

  # Enums
  enum :action, %w[created status_changed severity_changed assigned photo_added comment_added].index_by(&:itself)

  # Validations
  validates :action, presence: true
end
