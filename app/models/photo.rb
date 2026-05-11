class Photo < ApplicationRecord
  # Associations
  belongs_to :issue, counter_cache: true
  has_one_attached :file
  has_one_attached :thumbnail

  # Validations
  validate :file_attached

  # Scopes
  scope :ordered, -> { order(created_at: :asc) }

  private

  def file_attached
    errors.add(:file, "must be attached") unless file.attached?
  end
end

