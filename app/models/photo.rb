class Photo < ApplicationRecord
  # Associations
  belongs_to :issue, counter_cache: true
  has_one_attached :file
  has_one_attached :thumbnail

  # Validations
  validate :file_attached

  private

  def file_attached
    errors.add(:file, "must be attached") unless file.attached?
  end

  # Scopes
  scope :ordered, -> { order(created_at: :asc) }

  # Callbacks
  after_create_commit :enqueue_processing

  private

  def enqueue_processing
    Photo::ProcessingJob.perform_later(self)
  end
end
